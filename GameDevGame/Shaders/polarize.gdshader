shader_type canvas_item;

void fragment() {
    vec4 c = texture(TEXTURE, UV);

    // Default output
    vec4 out_color = c;

    // Fully transparent stays transparent
    if (c.a < 0.001) {
        out_color = vec4(0.0);
    } else {
        // Change visible black to white
        if (c.r < 0.01 && c.g < 0.01 && c.b < 0.01) {
            out_color.rgb = vec3(1.0);
        }
    }

    COLOR = out_color;
}
