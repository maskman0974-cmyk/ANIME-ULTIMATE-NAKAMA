shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 deep_color : source_color = vec4(0.015, 0.16, 0.28, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.08, 0.48, 0.60, 1.0);
uniform float wave_speed : hint_range(0.0, 3.0) = 0.55;
uniform float wave_scale : hint_range(0.1, 8.0) = 1.8;
uniform float wave_height : hint_range(0.0, 0.3) = 0.055;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.28;

varying vec2 world_uv;

void vertex() {
    world_uv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz * 0.035;
    float t = TIME * wave_speed;
    float a = sin((VERTEX.x + t) * wave_scale) * 0.55;
    float b = cos((VERTEX.z * 0.8 - t * 0.7) * wave_scale) * 0.45;
    VERTEX.y += (a + b) * wave_height;
}

void fragment() {
    float t = TIME * wave_speed;
    float wave_a = sin((world_uv.x * 19.0 + t) * 1.3);
    float wave_b = cos((world_uv.y * 23.0 - t * 0.8) * 1.2);
    float pattern = (wave_a + wave_b) * 0.25 + 0.5;
    vec3 water = mix(deep_color.rgb, shallow_color.rgb, pattern);
    float foam = smoothstep(0.78, 0.98, pattern) * foam_strength;
    ALBEDO = mix(water, vec3(0.72, 0.91, 0.94), foam);
    ROUGHNESS = 0.24;
    METALLIC = 0.05;
    SPECULAR = 0.72;
    ALPHA = 0.92;
}
