// 重音テト — estela de cursor
// Al moverse el cursor deja una estela afilada que va de rosa (cola)
// a carmesí (cabeza) y se desvanece. Los colores salen del tema:
// iCursorColor y el magenta brillante de la paleta (índice 13).

const float DURATION = 0.30;   // segundos que dura la estela
const float STRENGTH = 0.85;   // opacidad máxima de la estela
const float GLOW     = 0.22;   // halo alrededor de la estela

// Distancia a una cápsula cuyo radio va de ra (en a) a rb (en b).
// Devuelve (distancia, posición 0..1 a lo largo de la cápsula).
vec2 sdTaper(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
    return vec2(length(pa - ba * h) - mix(ra, rb, h), h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);
    fragColor = base;

    // .xy es la esquina superior izquierda; .zw el tamaño.
    vec2 curSize  = iCurrentCursor.zw;
    vec2 prevSize = iPreviousCursor.zw;
    vec2 cur  = iCurrentCursor.xy  + vec2(curSize.x  * 0.5, -curSize.y  * 0.5);
    vec2 prev = iPreviousCursor.xy + vec2(prevSize.x * 0.5, -prevSize.y * 0.5);

    float travel = length(cur - prev);
    float t = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    if (travel < 1.0 || t >= 1.0) {
        return;
    }

    // La cola persigue a la cabeza con salida suave.
    float ease = 1.0 - pow(1.0 - t, 3.0);
    vec2 tail = mix(prev, cur, ease);
    float fade = 1.0 - t;

    float rHead = max(curSize.y * 0.20, 1.5);
    vec2 hit = sdTaper(fragCoord, tail, cur, 0.5, rHead);
    float d = hit.x;
    float h = hit.y;

    vec3 head = iCursorColor;
    vec3 tailColor = iPalette[13];
    vec3 col = mix(tailColor, head, h);

    float body = (1.0 - smoothstep(-1.0, 1.0, d)) * STRENGTH * fade;
    float halo = exp(-max(d, 0.0) / max(curSize.y * 0.55, 1.0)) * GLOW * fade;

    vec3 rgb = mix(base.rgb, col, body) + head * halo;
    fragColor = vec4(rgb, max(base.a, body));
}
