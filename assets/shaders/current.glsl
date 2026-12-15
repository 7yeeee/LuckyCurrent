// Layered tidal currents. Quantised colour bands keep the background quiet.
extern float time;
vec4 effect(vec4 tint, Image tex, vec2 uv, vec2 screen) {
    vec2 pos = (uv - 0.5) * vec2(1.78, 1.0);
    vec2 p = pos * 3.2;
    float t = time * 0.12;
    float a = 0.65*sin(length(p)*1.6-t*0.32) + 0.38*cos(p.x+0.4*p.y+t);
    p = mat2(cos(a),-sin(a),sin(a),cos(a))*p;
    p += 0.53*vec2(sin(p.y*2.13+p.x*0.84-t),cos(p.x*1.85-p.y+t*0.84));
    p += 0.23*vec2(sin(p.y*3.7+t*0.7),cos(p.x*3.3-t*0.72));
    float v = sin(3.8*p.y+p.x*1.5+1.64*sin(1.5*p.x-t*0.45)+t*0.62);
    v += 0.25*cos(p.x*5.3+p.y*5.0-t*0.65);
    float k = clamp(floor(v*3.0+3.5)*0.165,0.,1.);
    vec3 col = mix(vec3(0.034,0.105,0.177),vec3(0.045,0.405,0.423),k);
    col += vec3(0.044,0.069,0.045)*step(0.96,v);
    col = mix(col,vec3(0.065,0.171,0.237),step(v,-0.81)*0.85);
    col = mix(col,vec3(0.155,0.46,0.45),step(abs(v-0.49),0.03)*0.58);
    float lit = 1.0 - smoothstep(0.33,1.04,length(pos))*0.52;
    float noise = fract(52.982*fract(dot(floor(screen),vec2(0.0671,0.00584))));
    col = col*lit+(noise-0.5)*0.019;
    return vec4(col,1.0)*tint;
}
