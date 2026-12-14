shader_type spatial;
uniform vec3 tint:source_color;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
void fragment(){
 float grain=fract(sin(dot(floor(p*220.),vec2(23.14,86.43)))*14372.);
 ALBEDO=tint*(.82+.075*mod(floor(p.x)+floor(p.y),2.)+.09*grain);
 ROUGHNESS=.91;
 SPECULAR=.11;
}
