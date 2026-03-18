shader_type canvas_item;

// Uniforms to control the scanline look
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.2; // How dark the lines are (0.0=none, 1.0=black)
uniform float scanline_width : hint_range(1.0, 4.0) = 1.0; // The spacing of the lines (1.0 = every other pixel)

void fragment() {
    // 1. Calculate the Y-coordinate of the current fragment (pixel)
    // FRAGCOORD.y gives the absolute vertical screen position.
    float y = FRAGCOORD.y;
    
    // 2. Determine the scanline pattern
    // The modulus operator (mod) creates a repeating pattern based on scanline_width.
    // mod(y, 2.0) checks if y is odd or even (creating a line every 2 pixels).
    float pattern = mod(y, scanline_width + 1.0);
    
    // 3. Create the darkening mask
    float mask = 0.0;
    
    // If the pattern calculation results in a low value (indicating we are on a scanline)
    if (pattern < 1.0) {
        mask = scanline_intensity;
    }
    
    // 4. Apply the mask to the existing screen color
    // We sample the screen texture, which now contains the output of your Retro shader!
    vec4 base_color = texture(SCREEN_TEXTURE, SCREEN_UV);
    
    // Darken the color based on the mask
    base_color.rgb -= mask * base_color.rgb;
    
    // 5. Final Output
    COLOR = base_color;
}