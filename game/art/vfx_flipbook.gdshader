shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

// True 4x4 Animated VFX Flipbook Shader (Fire/Smoke, Forked Lightning, Slash Arcs, Dust Rings).
// Produces rich dark-to-incandescent anime color ramps with ZERO milky whiteout bloom!

uniform sampler2D sheet_tex : filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform float progress = 0.0;      // 0..1 animation lifetime
uniform int grid_cols = 4;         // 4 for 4x4 flipbook, 1 for static single-frame arc/ring
uniform bool billboard = true;
uniform vec3 core_col = vec3(1.55, 1.32, 0.85);
uniform vec3 mid_col = vec3(1.18, 0.26, 0.06);
uniform vec3 smoke_col = vec3(0.05, 0.04, 0.07);
uniform float opacity = 0.92;
uniform float spin_rad = 0.0;
uniform float soft_depth_fade = 0.65;
uniform float alpha_erosion = 0.0;

void vertex() {
	if (billboard) {
		mat4 mv = mat4(
			vec4(INV_VIEW_MATRIX[0].xyz * length(MODEL_MATRIX[0].xyz), 0.0),
			vec4(INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz), 0.0),
			vec4(INV_VIEW_MATRIX[2].xyz * length(MODEL_MATRIX[2].xyz), 0.0),
			MODEL_MATRIX[3]
		);
		MODELVIEW_MATRIX = VIEW_MATRIX * mv;
	}
}

vec4 sample_cell(vec2 uv, int cell_idx, int cols) {
	float fcols = float(max(1, cols));
	int cx = cell_idx % cols;
	int cy = cell_idx / cols;
	vec2 sub = (vec2(float(cx), float(cy)) + clamp(uv, vec2(0.002), vec2(0.998))) / fcols;
	return texture(sheet_tex, sub);
}

void fragment() {
	vec2 uv = UV;
	if (abs(spin_rad) > 0.001) {
		vec2 p = uv - 0.5;
		float c = cos(spin_rad);
		float s = sin(spin_rad);
		uv = vec2(p.x * c - p.y * s, p.x * s + p.y * c) + 0.5;
	}
	vec4 tex;
	if (grid_cols > 1) {
		int total = grid_cols * grid_cols;
		float fpos = clamp(progress, 0.0, 0.999) * float(total - 1);
		int f0 = int(floor(fpos));
		int f1 = min(total - 1, f0 + 1);
		tex = mix(sample_cell(uv, f0, grid_cols), sample_cell(uv, f1, grid_cols), fract(fpos));
	} else {
		tex = texture(sheet_tex, uv);
	}
	float fade = smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.76, 1.0, progress));
	float raw_a = tex.a;
	// Wave-11C: Natural tail erosion for dissolving volumetric smoke & flames
	if (alpha_erosion > 0.01) {
		float thresh = smoothstep(0.42, 0.98, progress) * alpha_erosion * 0.72;
		raw_a = smoothstep(thresh, thresh + 0.24, raw_a);
	}
	float depth_fade = 1.0;
	if (soft_depth_fade > 0.01) {
		float raw_d = texture(depth_tex, SCREEN_UV).r;
		vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_d);
		vec4 view_scene = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
		view_scene.xyz /= max(0.0001, view_scene.w);
		float scene_z = -view_scene.z;
		float frag_z = -VERTEX.z;
		depth_fade = smoothstep(0.0, soft_depth_fade, scene_z - frag_z);
	}
	float alpha = clamp(raw_a * fade * opacity * depth_fade, 0.0, 0.94);
	if (alpha < 0.015) discard;

	// Rich 3-band anime ramp: dark charcoal smoke/ink -> vivid saturated element -> crisp incandescent core
	vec3 col = mix(smoke_col, mid_col, smoothstep(0.06, 0.56, max(tex.g, tex.r * 0.8)));
	col = mix(col, core_col, smoothstep(0.24, 0.82, tex.r));
	ALBEDO = col;
	ALPHA = alpha;
}
