// 重音テト — aura fija (modo batería)
// Misma aura que teto.glsl pero sin respiración ni estela de cursor: no
// necesita animación, así que solo se ejecuta cuando la terminal se redibuja.

const float GLOW_STRENGTH = 0.11;  // intensidad del resplandor (0 = apagado)
const float VIGNETTE      = 0.16;  // oscurecimiento de los bordes (0 = apagado)

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    float aspect = iResolution.x / iResolution.y;
    vec2 p = vec2(uv.x * aspect, uv.y);
    float gA = exp(-length(p - vec2(aspect, 0.0)) * 2.1);
    float gB = exp(-length(p - vec2(0.0, 1.0)) * 3.0);
    vec3 glow = (iPalette[1] * gA + iPalette[13] * gB * 0.45) * GLOW_STRENGTH;

    float lum = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
    float mask = 1.0 - smoothstep(0.05, 0.45, lum);
    float vig = 1.0 - VIGNETTE * smoothstep(0.35, 0.95, length(uv - 0.5) * 1.35);

    fragColor = vec4(base.rgb * vig + glow * mask, base.a);
}
