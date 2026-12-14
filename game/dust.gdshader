shader_type spatial;
varying vec3 p;
varying float up;
float hash(vec2 v){vec3 a=fract(vec3(v.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 v){vec2 i=floor(v);vec2 t=fract(v);t=t*t*(3.-2.*t);return mix(mix(hash(i),hash(i+vec2(1,0)),t.x),mix(hash(i+vec2(0,1)),hash(i+1.),t.x),t.y);}
void vertex(){p=VERTEX;up=NORMAL.y;}
void fragment(){
 vec2 q=p.xz+vec2(.4,.8)*p.y;
 float drift=n(q*.029);
 float detail=n(q*.32);
 float f=drift*.43+n(q*.16)*.22+detail*.16+n(q*2.7)*.11+n(q*23.)*.08;
 float cap=smoothstep(.57,.98,up);
 float bedding=p.y+.33*detail+.83*drift;
 float layer=.80+.22*n(vec2(bedding*1.76,p.x*.09))+.10*n(vec2(bedding*7.0,p.z*.18));
 vec3 rock=mix(vec3(.185,.049,.028),vec3(.41,.102,.049),detail)*layer;
 vec3 dune=mix(vec3(.294,.059,.028),vec3(.61,.195,.079),f);
 float seam=abs(n(q*.1+drift*.34)-.5);
 float vein=(1.-smoothstep(.0,.012+fwidth(seam),seam))*smoothstep(.49,.76,drift);
 float wind=n(q*vec2(.21,1.3)+detail*1.2);
 ALBEDO=mix(rock,dune,cap)*(.79+.4*f+.065*wind-.16*vein);
 ROUGHNESS=.89+.09*f;
}
