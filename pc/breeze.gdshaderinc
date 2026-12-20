// One clock for all foliage and cloth, frozen while the simulation is paused.
uniform vec2 wind = vec2(0.0, 0.0);
float gust(vec3 p) {
	float wave = dot(p.xz, vec2(.24, .09)) - wind.x * 1.67;
	return (.55 + .32 * sin(wave) + .13 * sin(wave * 2.31 + p.y)) * (.46 + .85 * wind.y);
}
