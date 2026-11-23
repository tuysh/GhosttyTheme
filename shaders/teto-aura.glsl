// 重音テト — aura ambiental
// Un resplandor carmesí muy tenue que "respira" desde una esquina, otro
// rosa más débil en la opuesta, y una viñeta suave. Solo tiñe las zonas
// oscuras (el fondo), así el texto no pierde nitidez.

const float GLOW_STRENGTH = 0.11;  // intensidad del resplandor (0 = apagado)
const float VIGNETTE      = 0.16;  // oscurecimiento de los bordes (0 = apagado)
const float BREATH_SPEED  = 0.55;  // velocidad de la respiración

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    float aspect = iResolution.x / iResolution.y;
    vec2 p = vec2(uv.x * aspect, uv.y);

    float breath = 0.82 + 0.18 * sin(iTime * BREATH_SPEED);

    // Esquinas opuestas.
    float gA = exp(-length(p - vec2(aspect, 0.0)) * 2.1);
    float gB = exp(-length(p - vec2(0.0, 1.0)) * 3.0);

    vec3 crimson = iPalette[1];
    vec3 pink    = iPalette[13];
    vec3 glow = (crimson * gA + pink * gB * 0.45) * GLOW_STRENGTH * breath;

    // Solo sobre píxeles oscuros: el texto queda intacto.
    float lum = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
    float mask = 1.0 - smoothstep(0.05, 0.45, lum);

    vec2 c = uv - 0.5;
    float vig = 1.0 - VIGNETTE * smoothstep(0.35, 0.95, length(c) * 1.35);

    vec3 rgb = base.rgb * vig + glow * mask;
    fragColor = vec4(rgb, base.a);
}
