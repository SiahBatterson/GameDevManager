shader_type canvas_item;

uniform vec4 shimmer_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float shimmer_speed = 2.0;
uniform float shimmer_width = 0.15;
uniform float shimmer_strength = 1.5;
uniform float angle_degrees = 25.0;

void fragment() {
    vec4 base = COLOR;

    // Diagonal movement in SCREEN space
    float ang = radians(angle_degrees);
    vec2 dir = vec2(cos(ang), sin(ang));

    float sweep = dot(SCREEN_UV, dir);
    float head = fract(sweep - TIME * shimmer_speed);

    float band =
        smoothstep(0.5 - shimmer_width, 0.5, head) *
        (1.0 - smoothstep(0.5, 0.5 + shimmer_width, head));

    float shimmer = band * shimmer_strength * base.a;

    vec3 rgb = mix(base.rgb, base.rgb + shimmer_color.rgb, shimmer);

    COLOR = vec4(rgb, base.a);
}