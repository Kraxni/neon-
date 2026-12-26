// The light and the distance of whatever hour it is, shared by what has no
// clay of its own.
global uniform vec4 story_haze : source_color;
global uniform vec4 story_sky : source_color;
global uniform vec4 story_ground : source_color;
float far_haze(float away) { return pow(smoothstep(17.,104.,away),.86)*.82; }
