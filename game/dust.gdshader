shader_type spatial;
varying vec3 p;
varying float up;
float hash(vec2 v){vec3 a=fract(vec3(v.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 v){vec2 i=floor(v);vec2 t=fract(v);t=t*t*(3.-2.*t);return mix(mix(hash(i),hash(i+vec2(1,0)),t.x),mix(hash(i+vec2(0,1)),hash(i+1.),t.x),t.y);}
void vertex(){p=VERTEX;up=NORMAL.y;}
void fragment(){
 vec2 q=p.xz+vec2(.4,.8)*p.y;
 float f=n(q*.035)*.42+n(q*.19)*.23+n(q*.67)*.14+n(q*3.)*.09+n(q*25.)*.12;
 float s=smoothstep(.57,.98,up);
 vec3 rock=vec3(.231,.063,.032)*(.8+.24*n(vec2(p.y*2.,p.x*.1)));
 vec3 dune=mix(vec3(.34,.079,.036),vec3(.69,.235,.093),f);
 ALBEDO=mix(rock,dune,s)*(.73+.52*f);
 ROUGHNESS=.94;
}
