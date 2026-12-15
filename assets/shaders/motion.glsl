// The samples stay inside the cached strip, even at the seam between spins.
extern float travel;
vec4 effect(vec4 tint, Image strip, vec2 uv, vec2 screen) {
    vec4 col=vec4(0.0);
    for(int i=-5;i<=5;i++) {
        col+=Texel(strip,uv+vec2(0.,float(i)*travel));
    }
    return (col/11.0)*tint;
}
