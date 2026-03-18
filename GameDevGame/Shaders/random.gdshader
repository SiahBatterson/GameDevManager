shader_type canvas_item;

// **FIX:** Declare the screen texture uniform explicitly for Godot 4.x
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Uniforms to control the retro look
uniform float pixel_size : hint_range(1.0, 10.0) = 4.0; // Controls the size of the 'pixels' (4.0 is a good start)
uniform float color_steps : hint_range(2.0, 16.0) = 8.0; // Controls the number of colors per channel (e.g., 8 steps for a 512-color palette)

void fragment() {
    // 1. Pixelation (Low Resolution) Effect
    
    // Get the original screen resolution from the texture size
    vec2 screen_res = vec2(textureSize(screen_texture, 0));
    
    // Calculate the scaled UV coordinates
    // We quantize the UV to make pixels blocky
    vec2 retro_uv = floor(SCREEN_UV * screen_res / pixel_size) * pixel_size / screen_res;
    
    // Sample the screen texture at the retro, blocky UV coordinates
    vec4 base_color = texture(screen_texture, retro_uv);
    
    // 2. Color Reduction (Dithering/Quantization) Effect
    
    // Quantize the color components (R, G, B) into discrete steps
    // floor(value * steps) / steps maps the 0-1 range to N discrete colors
    
    vec3 quantized_color = floor(base_color.rgb * color_steps) / color_steps;
    
    // 3. Simple Dithering (Ordered Dithering)
    // Dithering adds noise to hide the banding caused by color reduction
    
    // Get a position value (based on the screen pixel, not the retro pixel)
    vec2 pos = floor(FRAGCOORD.xy);
    
    // Simple 2x2 Bayer Matrix (or a pattern based on position)
    // This adds a small amount of brightness/darkness based on the pixel's position
    float dither_pattern = mod(pos.x, 2.0) / 4.0;
    dither_pattern += mod(pos.y, 2.0) / 4.0;
    
    // Scale the dither pattern to match the difference between color steps
    float dither_intensity = dither_pattern * (1.0 / color_steps);
    
    // Apply the dither noise to the quantized color
    vec3 final_color = quantized_color + dither_intensity;
    
    // 4. Final Output
    COLOR = vec4(final_color, base_color.a);
}