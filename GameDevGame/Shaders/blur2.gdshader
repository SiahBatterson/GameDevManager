shader_type canvas_item;

uniform float vignette_size : hint_range(0.0, 1.0) = 0.55;
uniform float pulse_speed : hint_range(0.1, 10.0) = 1.5;
uniform float max_alpha : hint_range(0.0, 1.0) = 0.5;

void fragment() {
    vec2 uv = UV;
    float dist = distance(uv, vec2(0.5));

    float pulse = sin(TIME * pulse_speed) * 0.5 + 0.5;
    float edge_factor = smoothstep(vignette_size, 1.0, dist);

    float alpha = edge_factor * pulse * max_alpha;

    COLOR = vec4(0.0, 0.0, 0.0, alpha); // black vignette overlay
}
