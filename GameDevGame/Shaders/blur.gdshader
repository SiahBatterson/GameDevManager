shader_type canvas_item;
render_mode unshaded;

uniform int num_divisions = 32;

void fragment() {
    vec2 uv = SCREEN_UV;

    // Quantize UVs
    vec2 st = (floor(uv * float(num_divisions)) + 0.5) / float(num_divisions);

    // Sample the screen
    COLOR = textureLod(SCREEN_TEXTURE, st, 0.0);
}
