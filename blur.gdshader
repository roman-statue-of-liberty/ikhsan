shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 5.0) = 2.5;
uniform float distortion_strength : hint_range(0.0, 0.1) = 0.004; 
uniform float chromatic_offset : hint_range(0.0, 0.05) = 0.01;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 1.0; 

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

float noise(vec2 uv) {
    return fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
    vec2 distorted_uv = SCREEN_UV;
    
    // Легкое покачивание (зависит от силы блюра)
    distorted_uv.x += sin(TIME * 0.5 + SCREEN_UV.y * 2.0) * distortion_strength * (blur_amount / 2.5);
    distorted_uv.y += cos(TIME * 0.5 + SCREEN_UV.x * 2.0) * distortion_strength * (blur_amount / 2.5);
    
    // Чтение цветов экрана
    float r = textureLod(screen_texture, distorted_uv + vec2(chromatic_offset, 0.0), blur_amount).r;
    float g = textureLod(screen_texture, distorted_uv, blur_amount).g;
    float b = textureLod(screen_texture, distorted_uv - vec2(chromatic_offset, 0.0), blur_amount).b;
    
    vec3 color = vec3(r, g, b);
    
    // ВИНЬЕТКА
    float vignette = distance(SCREEN_UV, vec2(0.5));
    float v_softness = smoothstep(0.8, 0.35, vignette * 1.1);
    // Плавно накладываем затемнение в зависимости от vignette_intensity
    color = mix(color, color * v_softness, vignette_intensity);
    
    // ЗЕРНИСТОСТЬ (Шум)
    color += (noise(SCREEN_UV + TIME) - 0.5) * 0.03 * (blur_amount / 2.5);

    // ГЛАВНАЯ СТРОКА (которой не хватало)
    COLOR = vec4(color, 1.0);
}