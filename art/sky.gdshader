shader_type sky;
void sky(){
 vec3 d=EYEDIR;
 vec3 base=mix(vec3(.92,.41,.51),vec3(.27,.16,.49),smoothstep(-.38,.09,d.y));
 base=mix(base,vec3(.043,.065,.24),smoothstep(.03,.52,d.y));
 vec3 cell=d*128.;
 float seed=fract(sin(dot(floor(cell),vec3(7.32,39.5,15.91)))*43758.545);
 float spark=1.-smoothstep(.03,.21,length(fract(cell)-.5));
 COLOR=base+spark*step(.89,seed)*.85;
}
