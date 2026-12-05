extends AudioStreamPlayer
## Audio generado por código (port del WebAudio del prototipo). Todo delicado.
## Ambiente: dos senos graves filtrados con LFO lento. Shimmer cian del espejo
## que sube al acercarse al cuarto de los papás. One-shots: pasos, whoosh, puff,
## flash, corazón.

const RATE := 22050.0
const MASTER := 0.5

var _pb: AudioStreamGeneratorPlayback
var _t := 0.0
var _ph1 := 0.0
var _ph2 := 0.0
var _phs1 := 0.0
var _phs2 := 0.0
var _lp := 0.0
var _amb_level := 0.014
var _amb_target := 0.014
var _shim_level := 0.0
var _shim_target := 0.0
var _voices: Array[Dictionary] = []


func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.1
	stream = gen
	play()
	_pb = get_stream_playback()
	Game.sfx = self


func _exit_tree() -> void:
	_pb = null  # suelta la referencia al playback (evita leak al cerrar)
	stop()
	if Game.sfx == self:
		Game.sfx = null


## p = 0 lejos del espejo, 1 pegado a él.
func set_mirror_proximity(p: float) -> void:
	_shim_target = p * 0.022
	_amb_target = 0.014 * (1.0 - 0.55 * p)


func step() -> void:
	_noise(0.05, "bandpass", 450.0 + randf() * 300.0, 380.0, 0.022)

func whoosh() -> void:
	_noise(0.22, "bandpass", 1400.0, 320.0, 0.09)

func puff() -> void:
	_noise(0.10, "lowpass", 850.0, 500.0, 0.05)
	_tone(300.0, 150.0, 0.08, 0.035, "sine")

func flash() -> void:
	_tone(880.0, 880.0, 0.7, 0.035, "sine")
	_tone(1320.0, 1320.0, 0.9, 0.02, "sine")

func heart() -> void:
	_tone(660.0, 660.0, 0.12, 0.03, "triangle")
	_tone(990.0, 990.0, 0.16, 0.025, "triangle", 0.11)

# --- run ---
func hit() -> void:  # el teddy conecta
	_noise(0.07, "bandpass", 900.0, 400.0, 0.08)
	_tone(220.0, 110.0, 0.09, 0.05, "triangle")

func enemy_die() -> void:  # el enemigo se deshace en hilos
	_noise(0.25, "bandpass", 2400.0, 600.0, 0.05)
	_tone(523.0, 1046.0, 0.25, 0.025, "sine")

func telegraph() -> void:  # el rombo avisa antes de embestir
	_tone(330.0, 660.0, 0.45, 0.02, "triangle")

func spawn_cue() -> void:
	_tone(392.0, 392.0, 0.3, 0.015, "sine")
	_tone(587.0, 587.0, 0.35, 0.012, "sine", 0.08)

func hurt() -> void:
	_noise(0.12, "lowpass", 500.0, 200.0, 0.09)
	_tone(300.0, 180.0, 0.18, 0.05, "triangle")

func die() -> void:
	_tone(440.0, 110.0, 1.2, 0.05, "sine")
	_tone(660.0, 165.0, 1.2, 0.03, "sine", 0.1)

func portal() -> void:
	_tone(523.0, 523.0, 0.6, 0.03, "sine")
	_tone(659.0, 659.0, 0.6, 0.025, "sine", 0.12)
	_tone(784.0, 784.0, 0.9, 0.025, "sine", 0.24)

func charge(kind: String) -> void:  # carga del heavy / special
	if kind == "special":
		_tone(392.0, 784.0, 0.14, 0.03, "triangle")
	else:
		_tone(180.0, 360.0, 0.3, 0.035, "triangle")

func heavy() -> void:
	_noise(0.18, "lowpass", 700.0, 250.0, 0.1)
	_tone(160.0, 70.0, 0.2, 0.06, "triangle")

func special() -> void:
	_noise(0.35, "bandpass", 1800.0, 400.0, 0.06)
	_tone(523.0, 262.0, 0.4, 0.04, "sine")
	_tone(784.0, 392.0, 0.4, 0.025, "sine", 0.05)

func doors() -> void:  # aparecen las dos puertas
	_tone(440.0, 440.0, 0.5, 0.025, "sine")
	_tone(554.0, 554.0, 0.6, 0.02, "sine", 0.15)

func reward() -> void:  # Dawn cruza una puerta
	_tone(659.0, 659.0, 0.25, 0.03, "triangle")
	_tone(880.0, 880.0, 0.25, 0.025, "triangle", 0.1)
	_tone(1175.0, 1175.0, 0.5, 0.02, "triangle", 0.2)


func _noise(dur: float, ftype: String, f0: float, f1: float, vol: float) -> void:
	_voices.append({"kind": "noise", "t": 0.0, "dur": dur, "f0": f0, "f1": f1, "vol": vol,
		"ftype": ftype, "x1": 0.0, "x2": 0.0, "y1": 0.0, "y2": 0.0, "co": [], "n": 0})

func _tone(f0: float, f1: float, dur: float, vol: float, wave: String, delay := 0.0) -> void:
	_voices.append({"kind": "tone", "t": -delay, "dur": dur, "f0": f0, "f1": f1, "vol": vol,
		"wave": wave, "ph": 0.0})


## Coeficientes biquad RBJ (Q = 1.1, como en el prototipo).
func _biquad(ftype: String, f: float) -> Array:
	var w0 := TAU * f / RATE
	var al := sin(w0) / (2.0 * 1.1)
	var cw := cos(w0)
	var a0 := 1.0 + al
	if ftype == "lowpass":
		return [(1.0 - cw) / 2.0 / a0, (1.0 - cw) / a0, (1.0 - cw) / 2.0 / a0, -2.0 * cw / a0, (1.0 - al) / a0]
	return [al / a0, 0.0, -al / a0, -2.0 * cw / a0, (1.0 - al) / a0]  # bandpass


func _process(dt: float) -> void:
	if _pb == null:
		return
	var n := _pb.get_frames_available()
	if n <= 0:
		return
	var buf := PackedVector2Array()
	buf.resize(n)
	var inv := 1.0 / RATE
	var lp_k := 1.0 - exp(-TAU * 420.0 * inv)
	var smooth := 1.0 - exp(-inv / 0.25)
	for i in n:
		_t += inv
		_amb_level += (_amb_target - _amb_level) * smooth
		_shim_level += (_shim_target - _shim_level) * smooth
		# ambiente
		_ph1 = fmod(_ph1 + 96.0 * inv, 1.0)
		_ph2 = fmod(_ph2 + 144.3 * inv, 1.0)
		var amb := sin(TAU * _ph1) + 0.5 * sin(TAU * _ph2)
		_lp += (amb - _lp) * lp_k
		var amb_gain := _amb_level + 0.005 * sin(TAU * 0.07 * _t)
		var s := _lp * amb_gain
		# shimmer del espejo
		if _shim_level > 0.00001:
			_phs1 = fmod(_phs1 + 1174.7 * inv, 1.0)
			_phs2 = fmod(_phs2 + 1179.0 * inv, 1.0)
			s += (sin(TAU * _phs1) + 0.5 * sin(TAU * _phs2)) * _shim_level
		# one-shots
		for v in _voices:
			v.t += inv
			if v.t < 0.0 or v.t > v.dur:
				continue
			var k: float = v.t / v.dur
			var f: float = v.f0 * pow(v.f1 / v.f0, k)
			var g: float = v.vol * pow(0.0001 / v.vol, k)
			if v.kind == "tone":
				v.ph = fmod(v.ph + f * inv, 1.0)
				var w: float
				if v.wave == "triangle":
					w = 1.0 - 4.0 * absf(v.ph - 0.5)
				else:
					w = sin(TAU * v.ph)
				s += w * g
			else:
				if v.n % 32 == 0:
					v.co = _biquad(v.ftype, f)
				v.n += 1
				var co: Array = v.co
				var x := randf() * 2.0 - 1.0
				var y: float = co[0] * x + co[1] * v.x1 + co[2] * v.x2 - co[3] * v.y1 - co[4] * v.y2
				v.x2 = v.x1
				v.x1 = x
				v.y2 = v.y1
				v.y1 = y
				s += y * g
		s *= MASTER
		buf[i] = Vector2(s, s)
	_pb.push_buffer(buf)
	_voices = _voices.filter(func(v): return v.t <= v.dur + 0.02)
