#!/usr/bin/env python3
"""
watch_project.py
----------------
Continuously watches a Godot project and writes a single text file containing
project context for a local LLM.

Extras:
- Every 5 minutes, makes a timestamped backup of project_context.txt.
"""

import pathlib
import sys
import time
import os
import threading
import hashlib
import re
import shutil
from datetime import datetime
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler

# --------------------------------------------------------------
# CONFIGURATION
# --------------------------------------------------------------

PROJECT_ROOT = pathlib.Path(__file__).parent.resolve()
# Always output to Desktop/Project_Context
# Always output to Desktop/Project_Context (prefer OneDrive\Desktop if available)
import os
from pathlib import Path

_ONE_DRIVE_ROOT = os.environ.get("OneDrive")
if _ONE_DRIVE_ROOT is not None and _ONE_DRIVE_ROOT.strip() != "":
    _DESKTOP_BASE = Path(_ONE_DRIVE_ROOT) / "Desktop"
else:
    _DESKTOP_BASE = Path.home() / "Desktop"

DESKTOP_DIR = _DESKTOP_BASE / "Project_Context"
OUTPUT_FILE = DESKTOP_DIR / "project_context.txt"
BACKUP_DIR = DESKTOP_DIR / "backups"

MODE = os.environ.get("WATCH_MODE", "full").strip().lower()
EXTENSIONS = {
    ".gd", ".tscn", ".tres", ".shader", ".txt", ".md",
    ".json", ".cfg", ".csv", ".yaml", ".yml"
}
MAX_TOKENS = int(os.environ.get("WATCH_MAX_TOKENS", "12000"))
MAX_CHARS = MAX_TOKENS * 4
PER_FILE_CHAR_CAP = int(os.environ.get("WATCH_PER_FILE_CAP", "20000"))
DEBOUNCE_SECONDS = float(os.environ.get("WATCH_DEBOUNCE", "1.0"))
BACKUP_INTERVAL = 300.0  # 5 minutes in seconds
SKIP_DIR_NAMES = {".git", ".godot", ".import", ".ollama_edits_backups", "__pycache__"}

# --------------------------------------------------------------
# Lite mode extractors for .gd
# --------------------------------------------------------------

GD_SIG_RE = re.compile(r'^\s*func\s+([A-Za-z0-9_]+)\s*\((.*?)\)\s*(?:->\s*[^:]+)?\s*:', re.MULTILINE)
GD_CLASS_RE = re.compile(r'^\s*class_name\s+([A-Za-z0-9_]+)', re.MULTILINE)
GD_EXTENDS_RE = re.compile(r'^\s*extends\s+([A-Za-z0-9_.]+)', re.MULTILINE)
GD_SIGNAL_RE = re.compile(r'^\s*signal\s+([A-Za-z0-9_]+)\s*(?:\((.*?)\))?', re.MULTILINE)
GD_EXPORT_RE = re.compile(r'^\s*(?:@export|export)\s+(?:var\s+)?([A-Za-z0-9_]+)(?::\s*[^=\n]+)?', re.MULTILINE)
GD_TYPED_VAR_RE = re.compile(r'^\s*var\s+([A-Za-z0-9_]+)\s*:\s*([A-Za-z0-9_.\[\]]+)', re.MULTILINE)

def _gd_lite_summary(text: str) -> str:
    out = []
    m = GD_CLASS_RE.search(text)
    if m:
        out.append(f"class_name {m.group(1)}")
    m = GD_EXTENDS_RE.search(text)
    if m:
        out.append(f"extends {m.group(1)}")
    sigs = GD_SIG_RE.findall(text)
    if sigs:
        out.append("methods:")
        for name, params in sigs:
            out.append(f"  - {name}({params.strip()})")
    signals = GD_SIGNAL_RE.findall(text)
    if signals:
        out.append("signals:")
        for name, params in signals:
            p = params.strip() if params else ""
            out.append(f"  - {name}({p})")
    exports = GD_EXPORT_RE.findall(text)
    if exports:
        out.append("exports:")
        for v in exports:
            out.append(f"  - {v}")
    typed = GD_TYPED_VAR_RE.findall(text)
    if typed:
        out.append("typed_vars:")
        for v, t in typed:
            out.append(f"  - {v}: {t}")
    return "\n".join(out) if out else "(no headers found)"

def _sha12(path: pathlib.Path) -> str:
    h = hashlib.sha1()
    try:
        with path.open("rb") as f:
            for chunk in iter(lambda: f.read(65536), b""):
                h.update(chunk)
        return h.hexdigest()[:12]
    except Exception:
        return "unreadable"

# --------------------------------------------------------------
# Builder
# --------------------------------------------------------------

class ProjectBuilder:
    def __init__(self):
        self._timer = None

    def _should_skip_dir(self, dir_name: str) -> bool:
        if dir_name in SKIP_DIR_NAMES:
            return True
        if "[EXCLUDE]" in dir_name:
            return True
        if dir_name.startswith("."):
            return True
        return False

    def _should_include(self, path: pathlib.Path) -> bool:
        return path.suffix.lower() in EXTENSIONS and path.is_file()

    def _read_text(self, path: pathlib.Path) -> str:
        try:
            return path.read_text(encoding="utf-8")
        except Exception as e:
            print(f"[WARN] cannot read {path}: {e}", file=sys.stderr)
            return ""

    def _summarize_file(self, path: pathlib.Path) -> str:
        rel = path.relative_to(PROJECT_ROOT).as_posix()
        sha = _sha12(path)
        header = f"\n=== {rel} (sha1:{sha}) ===\n"

        if MODE == "lite":
            if path.suffix.lower() == ".gd":
                body = _gd_lite_summary(self._read_text(path))
                return header + body + "\n"
            elif path.suffix.lower() == ".tscn":
                return header + "(scene)\n"
            else:
                text = self._read_text(path)
                max_snippet = 800
                snippet = text[:max_snippet]
                if len(text) > max_snippet:
                    snippet += "\n... [truncated]"
                return header + snippet + "\n"

        text = self._read_text(path)
        if PER_FILE_CHAR_CAP and len(text) > PER_FILE_CHAR_CAP:
            text = text[:PER_FILE_CHAR_CAP] + "\n... [file truncated]"
        return header + text + "\n"

    def _iter_files(self):
        for root, dirs, files in os.walk(PROJECT_ROOT):
            dirs[:] = [d for d in sorted(dirs) if not self._should_skip_dir(d)]
            for name in sorted(files):
                p = pathlib.Path(root, name)
                if self._should_include(p):
                    yield p

    def _build_once(self):
        parts = []
        total_len = 0
        parts.append(f"[context=godot-{MODE}]\n")
        parts.append(f"root={PROJECT_ROOT}\n")
        parts.append(f"budget={MAX_CHARS} chars (~{MAX_TOKENS} tokens)\n\n")
        total_len = sum(len(x) for x in parts)

        for p in self._iter_files():
            chunk = self._summarize_file(p)
            if not chunk:
                continue
            if total_len + len(chunk) > MAX_CHARS:
                parts.append("\n[cutoff] budget reached; additional files omitted\n")
                break
            parts.append(chunk)
            total_len += len(chunk)

        final_text = "".join(parts)
        OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
        OUTPUT_FILE.write_text(final_text, encoding="utf-8")
        print(f"[INFO] Context written ({total_len} chars ~= {total_len//4} tokens, mode={MODE}) -> {OUTPUT_FILE}")

    def build(self):
        self._build_once()

    def schedule(self):
        if self._timer:
            self._timer.cancel()
        self._timer = threading.Timer(DEBOUNCE_SECONDS, self.build)
        self._timer.daemon = True
        self._timer.start()

# --------------------------------------------------------------
# Backup Thread
# --------------------------------------------------------------

class BackupThread(threading.Thread):
    def __init__(self):
        super().__init__(daemon=True)

    def run(self):
        while True:
            time.sleep(BACKUP_INTERVAL)
            if OUTPUT_FILE.exists():
                BACKUP_DIR.mkdir(parents=True, exist_ok=True)
                ts = datetime.now().strftime("%Y%m%d_%H%M%S")
                backup_file = BACKUP_DIR / f"project_context_{ts}.txt"
                try:
                    shutil.copy2(OUTPUT_FILE, backup_file)
                    print(f"[INFO] Backup created -> {backup_file}")
                except Exception as e:
                    print(f"[WARN] Backup failed: {e}", file=sys.stderr)

# --------------------------------------------------------------
# Watchdog handler
# --------------------------------------------------------------

class FSHandler(FileSystemEventHandler):
    def __init__(self, builder: ProjectBuilder):
        super().__init__()
        self.builder = builder

    def on_any_event(self, event):
        try:
            if event.is_directory:
                return
            path = pathlib.Path(event.src_path)
            if path.suffix.lower() in EXTENSIONS:
                self.builder.schedule()
        except Exception:
            self.builder.schedule()

# --------------------------------------------------------------
# Main
# --------------------------------------------------------------

def main():
    builder = ProjectBuilder()
    builder.build()

    backup_thread = BackupThread()
    backup_thread.start()

    event_handler = FSHandler(builder)
    observer = Observer()
    observer.schedule(event_handler, str(PROJECT_ROOT), recursive=True)
    observer.start()
    print(f"[INFO] Watching {PROJECT_ROOT} (mode={MODE}), backups every {BACKUP_INTERVAL/60:.0f} min. Ctrl-C to stop")

    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n[INFO] Stopping watcher ...")
        observer.stop()
    observer.join()

if __name__ == "__main__":
    main()