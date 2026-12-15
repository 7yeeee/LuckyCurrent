extern number strength;
extern number rows;
vec4 effect(vec4 tint, Image frame, vec2 uv, vec2 screen) {
    vec3 col = Texel(frame,uv).rgb;
    vec2 a = uv*(1.-uv)*4.;
    float vignette = 1. - a.x*a.y;
    float scan = 0.5 + 0.5*sin(uv.y*rows*6.2831853);
    col *= 1.+strength*(0.043-0.074*scan-0.105*vignette*vignette);
    return vec4(col,1.)*tint;
}
