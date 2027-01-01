// Makes the bright parts of a picture bleed: what is brighter than u_step.z, blurred along u_step.xy, times u_step.w.
varying vec2 v_uv;
uniform vec4 u_step;
void main()
{
    vec3 sum = vec3(0.0);
    for (int i = -4; i <= 4; i++)
    {
        float k = float(i);
        vec3 c = texture2D(gm_BaseTexture, clamp(v_uv + u_step.xy * k, vec2(0.002), vec2(0.998))).rgb;
        sum += max(c - u_step.z, 0.0) * exp(-k * k * 0.13);
    }
    gl_FragColor = vec4(sum * 0.205 * u_step.w / (1.0 - u_step.z), 1.0);
}
