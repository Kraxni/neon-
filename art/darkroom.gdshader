shader_type canvas_item;
// The paper a picture is printed on. See game/darkroom.gd for their names.
uniform sampler2D shot : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform int paper = 0;
uniform bool border = false;

float grain(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

vec3 soft(vec2 uv, float r) {
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float a = float(i) * 2.39996;
		sum += textureLod(shot, uv + vec2(cos(a), sin(a) * 1.78) * r * sqrt(float(i + 1) / 12.0), 1.0).rgb;
	}
	return sum / 12.0;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 c = textureLod(shot, uv, 0.0).rgb;
	float g = dot(c, vec3(0.299, 0.587, 0.114));
	vec2 q = uv - 0.5;
	float edge = dot(q, q);
	vec2 dots = FRAGCOORD.xy;
	if (paper == 1) {
		c = mix(vec3(g), c, 0.92) * vec3(1.08, 1.0, 0.88) + vec3(0.05, 0.025, 0.0);
		c = mix(c, soft(uv, 0.006), 0.35);
		c *= 1.04 - edge * 0.7;
	} else if (paper == 2) {
		c = mix(vec3(g), c, 0.55) * vec3(0.66, 0.84, 1.22);
		c = mix(vec3(0.05, 0.06, 0.18), c, 0.94);
		c *= 1.08 - edge * 1.25;
	} else if (paper == 3) {
		c = mix(vec3(0.17, 0.10, 0.08), vec3(1.0, 0.90, 0.70), smoothstep(0.02, 0.96, g));
		c += (grain(dots) - 0.5) * 0.055;
		c *= 1.06 - edge * 1.0;
	} else if (paper == 4) {
		vec2 px = SCREEN_PIXEL_SIZE * 1.4;
		float gx = dot(textureLod(shot, uv + vec2(px.x, 0.0), 0.0).rgb - textureLod(shot, uv - vec2(px.x, 0.0), 0.0).rgb, vec3(0.333));
		float gy = dot(textureLod(shot, uv + vec2(0.0, px.y), 0.0).rgb - textureLod(shot, uv - vec2(0.0, px.y), 0.0).rgb, vec3(0.333));
		float ink = smoothstep(0.05, 0.20, length(vec2(gx, gy)));
		float hatch = smoothstep(0.35, 0.65, 0.5 + 0.5 * sin((dots.x + dots.y) * 0.9));
		float tone = smoothstep(0.10, 0.34, g + (hatch - 0.5) * 0.22);
		c = mix(vec3(0.10, 0.08, 0.24), vec3(0.98, 0.95, 0.88), tone * (1.0 - ink));
	} else if (paper == 5) {
		mat2 turn = mat2(vec2(0.866, 0.5), vec2(-0.5, 0.866));
		vec2 cell = fract(turn * dots / 6.0) - 0.5;
		float r = sqrt(clamp(1.0 - g, 0.0, 1.0)) * 0.62;
		vec3 flat_ = floor(c * 5.0 + 0.5) / 5.0;
		c = mix(flat_ * 1.12, flat_ * vec3(0.62, 0.55, 0.78), smoothstep(r + 0.07, r - 0.07, length(cell)));
	} else if (paper == 6) {
		vec3 haze = soft(uv, 0.016);
		c = max(c, 1.0 - (1.0 - c) * (1.0 - haze * 0.55));
		c = mix(c, c * vec3(1.06, 0.93, 1.10), 0.8);
		c += vec3(0.10, 0.05, 0.12) * edge * 2.0;
	}
	if (border) {
		vec2 px = min(uv, 1.0 - uv) / SCREEN_PIXEL_SIZE;
		float side = min(px.x, px.y);
		float high = 1.0 / SCREEN_PIXEL_SIZE.y;
		float wide = high * 0.035;
		float foot = high * 0.115;
		float bottom = (1.0 - uv.y) * high;
		vec3 card = vec3(0.985, 0.965, 0.92) - grain(floor(dots * 0.5)) * 0.018;
		if (side < wide || bottom < foot) c = card;
		else if (side < wide + 2.0 || bottom < foot + 2.0) c = card * 0.72;
	}
	COLOR = vec4(c, 1.0);
}
