shader_type canvas_item;

uniform vec4 flash_color : source_color;
uniform float flash_value : hint_range(0.0, 1.0, 0.1);
uniform bool texture_only = true;

void fragment() {
	vec4 texture_color = texture(TEXTURE, UV);
	if (!texture_only) {
		texture_color = texture_color * COLOR;
	}
	COLOR = mix(texture_color, flash_color, flash_value);
	COLOR.a = texture_color.a;
}