shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(0.0, 0.85, 1.0, 1.0);
uniform float thickness_px = 3.0;

uniform bool enable_snake = false;
uniform float snake_speed = 1.5;
uniform float snake_length = 0.15;

void fragment() {
    vec4 base = COLOR;

    // Convert pixel thickness to UV
    vec2 pixel = SCREEN_PIXEL_SIZE;
    vec2 uv_px = pixel * thickness_px;

    float left   = UV.x;
    float right  = 1.0 - UV.x;
    float top    = UV.y;
    float bottom = 1.0 - UV.y;

    float border =
        step(left, uv_px.x) +
        step(right, uv_px.x) +
        step(top, uv_px.y) +
        step(bottom, uv_px.y);

    border = clamp(border, 0.0, 1.0);

    float snake_mask = 1.0;

    if (enable_snake && border > 0.0) {

        // true perimeter mapping
        float w = 1.0;
        float h = 1.0;
        float perimeter = 2.0 * (w + h);

        float pos;

        if (top <= uv_px.y) {
            pos = UV.x * w;
        }
        else if (right <= uv_px.x) {
            pos = w + UV.y * h;
        }
        else if (bottom <= uv_px.y) {
            pos = w + h + (1.0 - UV.x) * w;
        }
        else {
            pos = w + h + w + (1.0 - UV.y) * h;
        }

        float norm_pos = pos / perimeter;

        float head = fract(TIME * snake_speed);
        float d = abs(norm_pos - head);
        d = min(d, 1.0 - d);

        snake_mask = smoothstep(snake_length, 0.0, d);
    }

    float final_outline = border * snake_mask;

    vec3 rgb = mix(base.rgb, outline_color.rgb, final_outline);
    float a = max(base.a, final_outline * outline_color.a);

    COLOR = vec4(rgb, a);
}