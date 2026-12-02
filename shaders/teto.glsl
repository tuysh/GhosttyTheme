// 重音テト — aura ambiental + estela de cursor, en una sola pasada.
// (Dos shaders separados = dos pasadas a pantalla completa por fotograma.)
// Los colores salen del tema: iCursorColor, iPalette[1] e iPalette[13].

// ── Aura ────────────────────────────────────────
const float GLOW_STRENGTH = 0.11;  // intensidad del resplandor (0 = apagado)
const float VIGNETTE      = 0.16;  // oscurecimiento de los bordes (0 = apagado)
const float BREATH_SPEED  = 0.55;  // velocidad de la respiración

// ── Estela ──────────────────────────────────────
const float DURATION = 0.30;   // segundos que dura la estela
const float STRENGTH = 0.85;   // opacidad máxima de la estela
const float GLOW     = 0.22;   // halo alrededor de la estela

// Devuelve (distancia, posición 0..1) respecto a una cápsula cuyo radio
// va de ra (en a) a rb (en b).
vec2 sdTaper(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
    return vec2(length(pa - ba * h) - mix(ra, rb, h), h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // ── Aura: solo tiñe píxeles oscuros, el texto queda intacto ──
    float aspect = iResolution.x / iResolution.y;
    vec2 p = vec2(uv.x * aspect, uv.y);
    float breath = 0.82 + 0.18 * sin(iTime * BREATH_SPEED);
    float gA = exp(-length(p - vec2(aspect, 0.0)) * 2.1);
    float gB = exp(-length(p - vec2(0.0, 1.0)) * 3.0);
    vec3 glow = (iPalette[1] * gA + iPalette[13] * gB * 0.45) * GLOW_STRENGTH * breath;

    float lum = dot(base.rgb, vec3(0.2126, 0.7152, 0.0722));
    float mask = 1.0 - smoothstep(0.05, 0.45, lum);
    float vig = 1.0 - VIGNETTE * smoothstep(0.35, 0.95, length(uv - 0.5) * 1.35);

    vec3 rgb = base.rgb * vig + glow * mask;
    float alpha = base.a;

    // ── Estela: .xy es la esquina superior izquierda del cursor; .zw el tamaño ──
    vec2 curSize  = iCurrentCursor.zw;
    vec2 prevSize = iPreviousCursor.zw;
    vec2 cur  = iCurrentCursor.xy  + vec2(curSize.x  * 0.5, -curSize.y  * 0.5);
    vec2 prev = iPreviousCursor.xy + vec2(prevSize.x * 0.5, -prevSize.y * 0.5);

    float t = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    if (t < 1.0 && length(cur - prev) >= 1.0) {
        float ease = 1.0 - pow(1.0 - t, 3.0);
        vec2 tail = mix(prev, cur, ease);
        float fade = 1.0 - t;

        vec2 hit = sdTaper(fragCoord, tail, cur, 0.5, max(curSize.y * 0.20, 1.5));
        vec3 col = mix(iPalette[13], iCursorColor, hit.y);

        float body = (1.0 - smoothstep(-1.0, 1.0, hit.x)) * STRENGTH * fade;
        float halo = exp(-max(hit.x, 0.0) / max(curSize.y * 0.55, 1.0)) * GLOW * fade;

        rgb = mix(rgb, col, body) + iCursorColor * halo;
        alpha = max(alpha, body);
    }

    fragColor = vec4(rgb, alpha);
}
