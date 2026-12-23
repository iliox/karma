shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;

void fragment() {
	vec2 wobble = vec2(sin(TIME * 9.0 + SCREEN_UV.y * 18.0), cos(TIME * 7.0 + SCREEN_UV.x * 14.0));
	vec3 c = texture(screen, SCREEN_UV + wobble * 0.006).rgb;
	// Rotate the hue smoothly, so colours keep changing without flashing.
	float angle = TIME * 3.0;
	vec3 axis = vec3(0.57735);
	c = c * cos(angle) + cross(axis, c) * sin(angle) + axis * dot(axis, c) * (1.0 - cos(angle));
	COLOR = vec4(c, 1.0);
}
