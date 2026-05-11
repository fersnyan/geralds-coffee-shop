shader_type canvas_item;

uniform float outline_width : hint_range(0, 10) = 1.0;
uniform vec4 outline_color : source_color = vec4(1, 1, 1, 1);

void fragment() {
    vec4 color = texture(TEXTURE, UV);
    float alpha = color.a;
    
    vec2 size = outline_width / vec2(textureSize(TEXTURE, 0));
    
    float outline = texture(TEXTURE, UV + vec2(size.x, 0)).a;
    outline += texture(TEXTURE, UV - vec2(size.x, 0)).a;
    outline += texture(TEXTURE, UV + vec2(0, size.y)).a;
    outline += texture(TEXTURE, UV - vec2(0, size.y)).a;
    outline = min(outline, 1.0);
    
    COLOR = mix(color, outline_color, outline - alpha);
}