shader_type canvas_item;

uniform float outline_size = 1.0;
uniform vec4 outline_color = vec4(0,0,0,1);
uniform float alpha_threshold = 0.5; // change this to adjust sensitivity

void fragment() {
    float a = texture(TEXTURE, UV).a;
    float base_alpha = a > alpha_threshold ? a : 0.0;

    vec2 px = outline_size * TEXTURE_PIXEL_SIZE;

    float o =
        (texture(TEXTURE, UV + vec2(px.x, 0)).a > alpha_threshold ? 1.0 : 0.0) +
        (texture(TEXTURE, UV - vec2(px.x, 0)).a > alpha_threshold ? 1.0 : 0.0) +
        (texture(TEXTURE, UV + vec2(0, px.y)).a > alpha_threshold ? 1.0 : 0.0) +
        (texture(TEXTURE, UV - vec2(0, px.y)).a > alpha_threshold ? 1.0 : 0.0);

    if (base_alpha > 0.0) {
        COLOR = texture(TEXTURE, UV);
    } else if (o > 0.0) {
        COLOR = outline_color;
    } else {
        COLOR = vec4(0.0);
    }
}
