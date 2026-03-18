shader_type canvas_item;

// ---------- shimmer ----------
uniform float shimmer_speed = 2.0;
uniform float shimmer_strength = 0.35;
uniform float shimmer_width = 0.15;

// ---------- snake ----------
uniform float border_width = 0.02;
uniform float snake_speed = 0.25;
uniform float snake_length = 0.08;

uniform vec4 outline_color : source_color = vec4(0.2,1.0,0.6,1.0);
uniform vec4 shimmer_color : source_color = vec4(1.0,1.0,1.0,1.0);

void fragment() {

	vec4 base = COLOR;

	// ---------- shimmer ----------
	float t = TIME * shimmer_speed;

	float band = fract(UV.x + UV.y + t);

	float shimmer_mask =
		smoothstep(0.5 - shimmer_width,0.5,band) *
		(1.0 - smoothstep(0.5,0.5 + shimmer_width,band));

	vec3 shimmer = shimmer_color.rgb * shimmer_mask * shimmer_strength;


// ---------- border band (pixel correct) ----------
vec2 px = SCREEN_PIXEL_SIZE;

float dx = min(UV.x, 1.0 - UV.x) / px.x;
float dy = min(UV.y, 1.0 - UV.y) / px.y;

float dist_edge = min(dx, dy);

float border = step(dist_edge, border_width);


	// ---------- perimeter mapping ----------
	float p = 0.0;

	if (UV.y < border_width)                     // bottom
		p = UV.x;

	else if (UV.x > 1.0 - border_width)          // right
		p = 1.0 + UV.y;

	else if (UV.y > 1.0 - border_width)          // top
		p = 2.0 + (1.0 - UV.x);

	else                                         // left
		p = 3.0 + (1.0 - UV.y);

	p /= 4.0;


	// ---------- moving snake ----------
	float head = fract(TIME * snake_speed);

	float d = abs(p - head);
	d = min(d,1.0 - d);

	float snake = smoothstep(snake_length,0.0,d);

	vec3 outline = outline_color.rgb * snake * border;


	// ---------- final ----------
	vec3 final_rgb = base.rgb + shimmer + outline;

	COLOR = vec4(final_rgb, base.a);
}