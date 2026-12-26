class_name Level
extends Node3D
## Земля для одной вылазки. Всё строится из зерна, поэтому у всех игроков она одинаковая.

var N := 193              ## вершин по стороне
var STEP := 1.0           ## шаг сетки рельефа, м
var HALF := 96.0
const CELL := 2.0         ## клетка сетки путей
var GN := 96

const LOOK := {
	"swamp": {"top": "070b20", "mid": "163a5c", "hor": "2f8a88", "ground": "0a1a20", "ca": "0d2436", "cb": "4a93a0", "clouds": 0.55, "stars": 0.8, "aurora": 0.0, "moon": 1.0, "mdir": Vector3(0.45, 0.42, -0.7), "mcol": "d9f4ff",
		"sun": "cfe2f6", "sun_e": 1.7, "amb": "6d8ea6", "amb_e": 1.2, "fog": "1c4c5c", "fog_d": 0.0072, "vfog": 0.012, "valb": "84b6c0", "rim": "4fd0d8", "exp": 1.05, "sat": 1.15,
		"base": ["12291f", "3c6a3a"], "path": ["2a211c", "6b5742"], "rock": ["232e36", "5b6c70"], "sec": ["0e2a2a", "2c6258"], "bch": 1, "pch": 0, "sch": 1, "wet": 0.7,
		"g_low": "0b2a22", "g_high": "3f8f63", "g_alt": "9fc04a", "g_n": 1.0, "g_h": 1.0, "top_c": "3f7a4a", "top_a": 0.55, "fire_c": "9dffcf", "wind": 0.7, "fl": "7affe0", "fx": ["p_soft", "8dffb0", 260, 0.09, Vector3(0.3, 0.15, 0.2), 0.8, 3.2]},
	"mines": {"top": "0c1030", "mid": "3a2a5e", "hor": "c8704a", "ground": "191428", "ca": "2a1f44", "cb": "d08a6a", "clouds": 0.5, "stars": 0.7, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(-0.6, 0.2, -0.7), "mcol": "ffb98a",
		"sun": "ffd0a4", "sun_e": 2.0, "amb": "7c7ab0", "amb_e": 1.15, "fog": "54406a", "fog_d": 0.0065, "vfog": 0.009, "valb": "b08aa8", "rim": "5fe0b0", "exp": 1.05, "sat": 1.15,
		"base": ["5c4a4c", "a8806a"], "path": ["6a5244", "c29a70"], "rock": ["2f3f48", "6f8f86"], "sec": ["0c4a3a", "2fae82"], "bch": 0, "pch": 5, "sch": 2, "wet": 0.0,
		"g_low": "2a2a2e", "g_high": "7a7a4a", "g_alt": "c08a4a", "g_n": 0.28, "g_h": 0.7, "top_c": "9a7a62", "top_a": 0.35, "fire_c": "ffd49a", "wind": 0.5, "fl": "3dffb0", "fx": ["p_soft", "ffd9a0", 200, 0.045, Vector3(0.4, -0.05, 0.1), 0.4, 1.2]},
	"burnt": {"top": "1c0a1c", "mid": "8a2a1c", "hor": "ff9440", "ground": "2a100c", "ca": "3a1218", "cb": "ff7a3a", "clouds": 0.62, "stars": 0.0, "aurora": 0.0, "moon": 1.3, "mdir": Vector3(0.35, 0.16, -0.9), "mcol": "ffd08a",
		"sun": "ffbc84", "sun_e": 2.2, "amb": "7a6c9c", "amb_e": 1.1, "fog": "6e4a5a", "fog_d": 0.0058, "vfog": 0.008, "valb": "e8a890", "rim": "ff9a5a", "exp": 1.02, "sat": 0.94,
		"base": ["332b2e", "6e605c"], "path": ["40322e", "94705a"], "rock": ["3a2c30", "7e584a"], "sec": ["140c0c", "33221f"], "bch": 0, "pch": 0, "sch": 2, "wet": 0.0, "crack": "ff4a10",
		"g_low": "1a0f0e", "g_high": "6a3a24", "g_alt": "d8742a", "g_n": 0.45, "g_h": 0.8, "top_c": "6a5a58", "top_a": 0.5, "fire_c": "ff8a3a", "wind": 1.3, "fl": "ff7a2a", "fx": ["p_soft", "ff8a30", 420, 0.07, Vector3(1.3, 1.4, 0.4), 1.2, 4.0]},
	"koschei": {"top": "04050f", "mid": "15153f", "hor": "4a3a86", "ground": "0a0a1c", "ca": "12122e", "cb": "4a4488", "clouds": 0.35, "stars": 1.2, "aurora": 1.0, "moon": 0.8, "mdir": Vector3(-0.5, 0.5, -0.65), "mcol": "dfe6ff",
		"sun": "dce6ff", "sun_e": 1.45, "amb": "6a78a4", "amb_e": 0.85, "fog": "3c4a78", "fog_d": 0.0085, "vfog": 0.013, "valb": "a0b0dc", "rim": "8fb4ff", "exp": 1.05, "sat": 1.02,
		"base": ["7f90b8", "dfeaff"], "path": ["4a5272", "98a4c4"], "rock": ["181a2c", "474b6a"], "sec": ["2f5f8a", "9fdcf4"], "bch": 4, "pch": 0, "sch": 2, "wet": 0.0, "srough": 0.12, "sparkle": 1.0,
		"g_low": "3a4468", "g_high": "9fb0dc", "g_alt": "c8d8ff", "g_n": 0.12, "g_h": 0.8, "top_c": "dfe9ff", "top_a": 0.95, "fire_c": "c79aff", "wind": 1.7, "fl": "a8d8ff", "fx": ["p_snow", "eaf2ff", 1100, 0.075, Vector3(2.4, -2.4, 0.9), 0.8, 1.1]},
	"steppe": {"top": "1f5aa8", "mid": "6fa8dc", "hor": "ffe0a0", "ground": "4a4020", "ca": "b8c4d8", "cb": "fff4dc", "clouds": 0.5, "stars": 0.0, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(0.6, 0.5, -0.6), "mcol": "fff0c0",
		"sun": "ffdca0", "sun_e": 1.9, "amb": "7f98cc", "amb_e": 0.95, "fog": "b0b4a8", "fog_d": 0.0021, "vfog": 0.0016, "valb": "ffe8c0", "rim": "ffd27a", "exp": 0.86, "sat": 1.12,
		"base": ["4a4a1e", "9a8636"], "path": ["5a4030", "a07c54"], "rock": ["5a4a3c", "b09878"], "sec": ["3a5a22", "7f9a3e"], "bch": 1, "pch": 0, "sch": 1, "wet": 0.0,
		"g_low": "4a4a1c", "g_high": "b89a40", "g_alt": "e0cc88", "g_n": 1.25, "g_h": 1.35, "top_c": "c8b050", "top_a": 0.35, "fire_c": "ffb060", "wind": 1.6, "fl": "ff5a4a", "fx": ["p_soft", "fff0b0", 220, 0.05, Vector3(1.4, 0.2, 0.5), 0.9, 1.0]},
	"rifei": {"top": "123a86", "mid": "5a92d8", "hor": "d8ecff", "ground": "2a3448", "ca": "8ea6c8", "cb": "ffffff", "clouds": 0.6, "stars": 0.0, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(-0.55, 0.45, -0.7), "mcol": "ffffff",
		"sun": "fff0d8", "sun_e": 1.75, "amb": "7c98cc", "amb_e": 0.8, "fog": "86a4cc", "fog_d": 0.0024, "vfog": 0.0018, "valb": "b8d0f0", "rim": "a8d8ff", "exp": 0.9, "sat": 1.08,
		"base": ["3c4a34", "7d8a58"], "path": ["544a44", "9a8c7c"], "rock": ["39404e", "8791a2"], "sec": ["a8bcdc", "f2f7ff"], "bch": 1, "pch": 0, "sch": 4, "wet": 0.0, "srough": 0.7, "sparkle": 0.7,
		"g_low": "2e4028", "g_high": "8a9a52", "g_alt": "c8d0a0", "g_n": 0.55, "g_h": 0.75, "top_c": "f0f6ff", "top_a": 0.75, "fire_c": "ffc070", "wind": 1.5, "fl": "a8c8ff", "fx": ["p_snow", "ffffff", 420, 0.06, Vector3(1.6, -1.3, 0.6), 0.8, 1.0]},
	"luko": {"top": "0f4a7a", "mid": "3fa8b8", "hor": "ffd0a8", "ground": "1c3a40", "ca": "b88a9a", "cb": "ffe0c8", "clouds": 0.58, "stars": 0.0, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(-0.7, 0.32, 0.55), "mcol": "ffe0b0",
		"sun": "ffd8a8", "sun_e": 2.3, "amb": "7ab0c0", "amb_e": 1.05, "fog": "86b8c0", "fog_d": 0.0024, "vfog": 0.0026, "valb": "d0f0f0", "rim": "7ff0e0", "exp": 0.92, "sat": 1.16,
		"base": ["2c5230", "76a048"], "path": ["8a6e4c", "d8bc88"], "rock": ["5c5a58", "b4aa98"], "sec": ["b0905c", "f0d8a0"], "bch": 1, "pch": 0, "sch": 0, "wet": 0.25,
		"g_low": "1c4a2c", "g_high": "74b048", "g_alt": "c8dc70", "g_n": 0.95, "g_h": 0.95, "top_c": "86b050", "top_a": 0.4, "fire_c": "ffc878", "wind": 1.2, "fl": "ffffff", "fx": ["p_soft", "e8fff8", 200, 0.05, Vector3(0.9, 0.2, 0.6), 0.7, 1.2]},
	"nav": {"top": "07040f", "mid": "24123a", "hor": "4a8a5a", "ground": "0c0a14", "ca": "1a1030", "cb": "4f6a5a", "clouds": 0.5, "stars": 0.5, "aurora": 0.6, "moon": 1.5, "mdir": Vector3(0.2, 0.34, -0.9), "mcol": "c8ffb0",
		"sun": "c4f0c0", "sun_e": 1.6, "amb": "76689c", "amb_e": 1.0, "fog": "2e3f48", "fog_d": 0.0090, "vfog": 0.014, "valb": "8ac8a0", "rim": "9dff8a", "exp": 1.06, "sat": 1.05,
		"base": ["221c2c", "56496a"], "path": ["3a3440", "8a8092"], "rock": ["17131f", "4c4460"], "sec": ["1c3a2c", "4f9a68"], "bch": 0, "pch": 5, "sch": 2, "wet": 0.5,
		"g_low": "161224", "g_high": "4a7a5a", "g_alt": "a8e08a", "g_n": 0.5, "g_h": 0.9, "top_c": "6a5a8a", "top_a": 0.35, "fire_c": "9dff8a", "wind": 0.5, "fl": "9dff8a", "fx": ["p_soft", "a8ff9a", 320, 0.08, Vector3(0.1, 0.6, 0.1), 0.9, 3.0]},
	"dno": {"top": "04283c", "mid": "0a6a80", "hor": "3fa8b8", "ground": "04202c", "ca": "0c5468", "cb": "8ff0e0", "clouds": 0.66, "stars": 0.0, "aurora": 0.55, "moon": 1.1, "mdir": Vector3(0.25, 0.75, -0.6), "mcol": "d8fff4",
		"sun": "fff0d0", "sun_e": 2.1, "amb": "6f86b8", "amb_e": 1.0, "fog": "12506a", "fog_d": 0.0075, "vfog": 0.006, "valb": "5fa0b8", "rim": "8ff0ff", "exp": 1.0, "sat": 1.22, "caust": 0.4,
		"base": ["8a7450", "dcc48c"], "path": ["6a5a48", "b8a078"], "rock": ["243a48", "5f8490"], "sec": ["3a2448", "8a5a90"], "bch": 0, "pch": 0, "sch": 1, "wet": 0.35,
		"g_low": "0a3a3a", "g_high": "2fa088", "g_alt": "ff8a7a", "g_n": 0.5, "g_h": 1.25, "top_c": "3f9a86", "top_a": 0.45, "fire_c": "7ff4ff", "wind": 0.45, "fl": "ff9ac0", "fx": ["p_soft", "c8fff8", 520, 0.07, Vector3(0.15, 1.1, 0.1), 0.9, 2.2]},
	"iriy": {"top": "2a4a9c", "mid": "c88ac0", "hor": "ffe0a0", "ground": "4a3a30", "ca": "d08ab0", "cb": "fff0d0", "clouds": 0.6, "stars": 0.0, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(-0.5, 0.36, -0.7), "mcol": "fff0b8",
		"sun": "ffd48a", "sun_e": 1.95, "amb": "8a86ba", "amb_e": 0.95, "fog": "b480a4", "fog_d": 0.0022, "vfog": 0.0026, "valb": "ffd0b0", "rim": "ffe08a", "exp": 0.82, "sat": 1.22,
		"base": ["2a5a2c", "8ab048"], "path": ["8c6e56", "d8bc92"], "rock": ["64586c", "bea8a6"], "sec": ["7a5a9a", "d8a0d0"], "bch": 1, "pch": 5, "sch": 1, "wet": 0.0,
		"g_low": "1f5a2c", "g_high": "8cc04c", "g_alt": "ffd76a", "g_n": 1.25, "g_h": 0.9, "top_c": "a8c85a", "top_a": 0.45, "fire_c": "ffd070", "wind": 1.0, "fl": "fff0ff", "fx": ["p_leaf", "ffd76a", 170, 0.1, Vector3(0.9, -0.5, 0.4), 1.0, 1.8]},
	"kapishche": {"top": "0a060e", "mid": "3a0f1e", "hor": "b0503a", "ground": "120a0c", "ca": "1a0e1c", "cb": "8a3a3c", "clouds": 0.66, "stars": 0.25, "aurora": 0.0, "moon": 1.7, "mdir": Vector3(-0.3, 0.3, -0.9), "mcol": "ff5a3a",
		"sun": "ffdcc0", "sun_e": 1.9, "amb": "6c74a8", "amb_e": 1.05, "fog": "3a2636", "fog_d": 0.0068, "vfog": 0.008, "valb": "b098a8", "rim": "ff7a4a", "exp": 1.05, "sat": 1.04,
		"base": ["2a2426", "645a58"], "path": ["4a3a34", "9a8070"], "rock": ["241e26", "5e525c"], "sec": ["2c1014", "6a2624"], "bch": 0, "pch": 5, "sch": 2, "wet": 0.45,
		"g_low": "1c1a16", "g_high": "6a5c3a", "g_alt": "b8603a", "g_n": 0.4, "g_h": 0.8, "top_c": "5a4a48", "top_a": 0.4, "fire_c": "ff6a30", "wind": 0.9, "fl": "ff4a3a", "fx": ["p_soft", "ff6a40", 340, 0.07, Vector3(0.6, 1.0, 0.3), 1.1, 3.6]},
	"baikal": {"top": "0c3f9a", "mid": "4a9ae0", "hor": "ffe4b8", "ground": "1c3448", "ca": "a8b4cc", "cb": "ffffff", "clouds": 0.5, "stars": 0.0, "aurora": 0.0, "moon": 0.0, "mdir": Vector3(0.62, 0.4, 0.62), "mcol": "fff0cc",
		"sun": "ffe2b0", "sun_e": 2.0, "amb": "7ca0d8", "amb_e": 0.9, "fog": "8cb8dc", "fog_d": 0.0022, "vfog": 0.0018, "valb": "c8e0f8", "rim": "7fd8ff", "exp": 0.88, "sat": 1.18, "water": ["1a8fd0", "04285c", "d8f2ff"],
		"base": ["4a4a20", "a89a3e"], "path": ["6a5a48", "b8a488"], "rock": ["4a4a54", "a4a2a4"], "sec": ["8c8a84", "e0dcd0"], "bch": 1, "pch": 0, "sch": 0, "wet": 0.15,
		"g_low": "4a4a1c", "g_high": "b89c3a", "g_alt": "e8c060", "g_n": 0.8, "g_h": 0.68, "top_c": "c8a040", "top_a": 0.3, "fire_c": "7fd0ff", "wind": 1.3, "fl": "b8a0ff", "fx": ["p_leaf", "ffc040", 210, 0.075, Vector3(1.2, -0.7, 0.5), 0.9, 1.1]},
	"hub": {"top": "141c48", "mid": "6a4680", "hor": "ff9a5e", "ground": "2a2030", "ca": "4a3468", "cb": "ffa87a", "clouds": 0.55, "stars": 0.5, "aurora": 0.0, "moon": 0.9, "mdir": Vector3(-0.35, 0.3, -0.85), "mcol": "ffe8c8",
		"sun": "ffb070", "sun_e": 1.7, "amb": "6a6098", "amb_e": 0.85, "fog": "80587a", "fog_d": 0.0042, "vfog": 0.0065, "valb": "ffc09a", "rim": "ffa870", "exp": 1.05, "sat": 1.12,
		"base": ["2a3a24", "6f8a3e"], "path": ["4a3828", "9a7a54"], "rock": ["3a3a46", "7a7880"], "sec": ["5a4028", "a87838"], "bch": 1, "pch": 5, "sch": 0, "wet": 0.0,
		"g_low": "26361c", "g_high": "7a9a44", "g_alt": "e0a83a", "g_n": 0.8, "g_h": 0.75, "top_c": "7a9a4a", "top_a": 0.35, "fire_c": "ffb060", "wind": 0.8, "fl": "ffd23f", "fx": ["p_leaf", "ff9a3a", 90, 0.13, Vector3(1.1, -0.7, 0.4), 0.9, 1.0]},
}
# модель, сколько, отступ, масштаб от и до, радиус препятствия, вид столкновения (c цилиндр, h оболочка, t сетка, - нет), место (o где угодно, e край, w вода)
const PROPS := {
	"swamp": [["p_rock_a", 40, 5.0, 0.6, 1.6, 0.0, "h", "s"], ["p_tree_swamp_a", 26, 9.0, 0.8, 1.35, 0.8, "c", "o"], ["p_tree_swamp_b", 30, 8.0, 0.8, 1.3, 0.8, "c", "o"], ["p_tree_swamp_a", 40, 7.0, 1.2, 1.8, 1.0, "c", "e"], ["p_mush_big", 26, 6.0, 0.6, 1.7, 0.45, "c", "o"], ["p_rock_a", 26, 6.0, 0.6, 1.4, 1.5, "h", "o"], ["p_rock_b", 60, 3.0, 0.5, 1.3, 0.0, "-", "o"], ["p_mush_s", 90, 2.0, 0.8, 2.0, 0.0, "-", "o"], ["p_reed", 120, 1.6, 0.8, 1.3, 0.0, "-", "w"], ["p_fern_t", 170, 1.8, 0.8, 1.7, 0.0, "-", "o"], ["p_log", 14, 7.0, 0.8, 1.4, 0.0, "t", "o"], ["p_ruin", 3, 22.0, 0.9, 1.1, 4.0, "t", "o"], ["p_bush_t", 60, 3.0, 0.8, 1.7, 0.0, "-", "o"], ["p_bones", 12, 8.0, 0.9, 1.6, 0.0, "-", "o"], ["p_lily", 46, 2.4, 0.8, 1.7, 0.0, "-", "f"], ["p_stump_t", 26, 6.0, 0.8, 1.4, 0.55, "c", "o"], ["p_snag_t", 26, 6.0, 0.9, 1.6, 0.0, "t", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.2, 0.0, "-", "p"], ["p_fence", 20, 7.0, 0.9, 1.2, 0.0, "-", "p"], ["p_totem_t", 9, 16.0, 0.9, 1.5, 0.45, "c", "p"]],
	"mines": [["p_rock_g", 56, 4.5, 0.6, 1.5, 0.0, "h", "s"], ["p_cliff", 15, 15.0, 0.55, 0.95, 4.6, "h", "o"], ["p_cliff", 34, 9.0, 1.0, 1.9, 6.0, "h", "e"], ["p_crystal_a", 22, 8.0, 0.6, 1.5, 0.9, "h", "o"], ["p_crystal_b", 70, 3.5, 0.6, 1.7, 0.0, "-", "o"], ["p_rock_g", 30, 6.0, 0.5, 1.2, 1.8, "h", "o"], ["p_rock_b", 70, 3.0, 0.5, 1.5, 0.0, "-", "o"], ["p_frame", 9, 14.0, 0.9, 1.15, 0.0, "t", "o"], ["p_cart", 9, 10.0, 0.9, 1.1, 1.1, "h", "o"], ["p_rails", 26, 5.0, 1.0, 1.0, 0.0, "-", "o"], ["p_rock_c", 200, 1.6, 0.6, 1.8, 0.0, "-", "o"], ["p_barrel", 20, 5.0, 0.9, 1.1, 0.0, "-", "o"], ["p_gemrock", 40, 5.0, 0.6, 1.5, 0.7, "h", "o"], ["p_tools", 18, 8.0, 0.9, 1.1, 0.0, "t", "p"], ["p_fence", 12, 9.0, 0.9, 1.2, 0.0, "-", "p"], ["p_stump_g", 16, 7.0, 0.8, 1.2, 0.55, "c", "o"]],
	"burnt": [["p_rock_o", 60, 4.5, 0.7, 1.9, 0.0, "h", "s"], ["p_tree_burnt_a", 46, 6.5, 0.8, 1.4, 0.55, "c", "o"], ["p_tree_burnt_b", 50, 5.5, 0.8, 1.4, 0.5, "c", "o"], ["p_tree_burnt_a", 50, 5.0, 1.2, 1.8, 0.6, "c", "e"], ["p_cliff_o", 26, 11.0, 0.9, 1.6, 6.0, "h", "e"], ["p_rock_o", 34, 6.0, 0.5, 1.5, 1.5, "h", "o"], ["p_log_c", 26, 6.0, 0.8, 1.4, 0.0, "t", "o"], ["p_ruin_c", 5, 20.0, 0.9, 1.1, 4.0, "t", "o"], ["p_fern_c", 130, 1.8, 0.7, 1.4, 0.0, "-", "o"], ["p_rock_c", 150, 1.8, 0.6, 1.8, 0.0, "-", "o"], ["p_bones", 16, 7.0, 0.9, 1.8, 0.0, "-", "o"], ["p_lavarock", 40, 5.0, 0.6, 1.7, 0.6, "h", "o"], ["p_stump_c", 34, 5.0, 0.8, 1.4, 0.55, "c", "o"], ["p_snag_c", 34, 5.5, 0.9, 1.7, 0.0, "t", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.25, 0.0, "-", "p"], ["p_fence", 14, 8.0, 0.9, 1.2, 0.0, "-", "p"], ["p_totem_c", 9, 16.0, 0.9, 1.5, 0.45, "c", "p"]],
	"koschei": [["p_rock_d", 56, 4.5, 0.7, 2.0, 0.0, "h", "s"], ["p_spire_a", 14, 14.0, 0.6, 1.1, 1.5, "h", "o"], ["p_spire_b", 24, 9.0, 0.7, 1.4, 1.5, "h", "o"], ["p_spire_a", 36, 8.0, 1.2, 2.3, 2.4, "h", "e"], ["p_ice_a", 22, 8.0, 0.6, 1.6, 0.7, "h", "o"], ["p_ice_b", 70, 3.0, 0.7, 1.8, 0.0, "-", "o"], ["p_ribs", 6, 18.0, 0.9, 1.7, 0.0, "t", "o"], ["p_wall", 12, 11.0, 0.9, 1.2, 0.0, "t", "o"], ["p_pine_b", 34, 6.0, 0.8, 1.5, 0.45, "c", "o"], ["p_rock_d", 26, 6.0, 0.5, 1.3, 1.5, "h", "o"], ["p_bones", 24, 6.0, 0.9, 1.9, 0.0, "-", "o"], ["p_pillar", 9, 13.0, 0.9, 1.2, 0.9, "h", "o"], ["p_rock_c", 90, 1.8, 0.6, 1.8, 0.0, "-", "o"], ["p_swords", 26, 7.0, 0.8, 1.3, 0.0, "-", "o"], ["p_icetree", 34, 6.0, 0.8, 1.6, 0.35, "c", "o"], ["p_skullpole", 13, 12.0, 0.9, 1.3, 0.0, "-", "p"], ["p_totem_k", 10, 16.0, 1.0, 1.7, 0.45, "c", "p"]],
	"steppe": [["p_birch_a", 34, 7.0, 0.85, 1.35, 0.45, "c", "o"], ["p_birch_b", 34, 6.0, 0.8, 1.3, 0.4, "c", "o"], ["p_birch_a", 40, 6.0, 1.1, 1.7, 0.5, "c", "e"], ["p_hay", 16, 12.0, 0.8, 1.25, 1.3, "h", "o"], ["p_baba", 9, 20.0, 1.0, 1.6, 0.55, "c", "o"], ["p_sunflower", 40, 4.0, 0.85, 1.25, 0.0, "-", "o"], ["p_kovyl", 260, 1.5, 0.8, 1.4, 0.0, "-", "o"], ["p_fern_y", 60, 2.2, 0.6, 1.1, 0.0, "-", "o"], ["p_bush_y", 46, 3.5, 0.8, 1.7, 0.0, "-", "o"], ["p_rock_l", 20, 7.0, 0.5, 1.2, 1.6, "h", "o"], ["p_rock_l", 34, 5.0, 0.7, 1.8, 0.0, "h", "s"], ["p_cliff_l", 26, 11.0, 0.9, 1.6, 6.0, "h", "e"], ["p_fence", 16, 8.0, 0.9, 1.2, 0.0, "-", "p"], ["p_skullpole", 6, 16.0, 0.9, 1.2, 0.0, "-", "p"], ["p_log", 10, 8.0, 0.8, 1.2, 0.0, "t", "o"]],
	"rifei": [["p_pine_n", 50, 6.0, 0.8, 1.4, 0.45, "c", "o"], ["p_pine_m", 46, 5.0, 0.8, 1.4, 0.4, "c", "o"], ["p_pine_n", 50, 5.0, 1.1, 1.7, 0.5, "c", "e"], ["p_rock_s", 34, 6.0, 0.6, 1.5, 1.6, "h", "o"], ["p_rock_s", 60, 4.5, 0.8, 2.2, 0.0, "h", "s"], ["p_cliff_n", 12, 15.0, 0.5, 0.95, 4.6, "h", "o"], ["p_cliff_n", 30, 10.0, 1.0, 1.9, 6.0, "h", "e"], ["p_cairn", 10, 16.0, 1.0, 1.6, 0.5, "c", "p"], ["p_rock_c", 170, 1.7, 0.6, 1.8, 0.0, "-", "o"], ["p_fern_g", 70, 2.4, 0.6, 1.1, 0.0, "-", "o"], ["p_log", 12, 8.0, 0.8, 1.4, 0.0, "t", "o"], ["p_stump_g", 16, 7.0, 0.8, 1.2, 0.55, "c", "o"], ["p_ice_b", 24, 5.0, 0.6, 1.3, 0.0, "-", "o"], ["p_bones", 10, 9.0, 0.9, 1.6, 0.0, "-", "o"], ["p_totem_k", 7, 18.0, 0.9, 1.5, 0.45, "c", "p"]],
	"luko": [["p_tree_l", 26, 9.0, 0.85, 1.35, 0.7, "c", "o"], ["p_tree_m", 24, 7.5, 0.8, 1.3, 0.6, "c", "o"], ["p_tree_l", 22, 9.0, 1.2, 1.7, 0.9, "c", "e"], ["p_pine_a", 20, 6.0, 0.9, 1.4, 0.4, "c", "o"], ["p_bush_g", 60, 3.0, 0.8, 1.7, 0.0, "-", "o"], ["p_fern_g", 130, 1.9, 0.7, 1.4, 0.0, "-", "o"], ["p_rock_l", 26, 6.0, 0.5, 1.4, 1.6, "h", "o"], ["p_rock_l", 44, 4.5, 0.8, 2.0, 0.0, "h", "s"], ["p_cliff_l", 30, 10.0, 1.0, 1.9, 6.0, "h", "e"], ["p_shells", 60, 2.2, 0.9, 2.0, 0.0, "-", "w"], ["p_reed", 60, 1.8, 0.7, 1.2, 0.0, "-", "w"], ["p_lily", 14, 3.0, 0.8, 1.5, 0.0, "-", "f"], ["p_boat", 7, 18.0, 0.9, 1.15, 1.3, "h", "b"], ["p_log", 12, 8.0, 0.8, 1.4, 0.0, "t", "o"], ["p_fence", 12, 9.0, 0.9, 1.2, 0.0, "-", "p"], ["p_oak", 3, 34.0, 0.75, 1.0, 1.9, "c", "o"]],
	"dno": [["p_coral_a", 34, 6.0, 0.8, 1.6, 0.5, "c", "o"], ["p_coral_b", 40, 4.5, 0.8, 1.7, 0.45, "c", "o"], ["p_brain", 30, 4.5, 0.6, 1.5, 0.8, "h", "o"], ["p_kelp", 90, 2.4, 0.8, 1.8, 0.0, "-", "o"], ["p_kelp", 60, 2.6, 1.4, 2.4, 0.0, "-", "e"], ["p_coral_a", 40, 5.5, 1.5, 2.4, 0.6, "c", "e"], ["p_cliff_l", 26, 11.0, 0.9, 1.7, 6.0, "h", "e"], ["p_rock_l", 30, 6.0, 0.5, 1.5, 1.6, "h", "o"], ["p_rock_l", 46, 4.5, 0.8, 2.0, 0.0, "h", "s"], ["p_shells", 90, 2.2, 0.9, 2.2, 0.0, "-", "o"], ["p_anchor", 9, 18.0, 0.8, 1.3, 0.7, "h", "o"], ["p_wreck", 4, 40.0, 0.9, 1.15, 5.0, "t", "o"], ["p_ribs", 5, 24.0, 1.0, 1.8, 0.0, "t", "o"], ["p_jelly", 40, 6.0, 0.8, 1.6, 0.0, "-", "o"], ["p_boat", 6, 22.0, 0.9, 1.1, 1.3, "h", "o"], ["p_bones", 14, 8.0, 0.9, 1.6, 0.0, "-", "o"], ["p_urn", 16, 8.0, 0.9, 1.3, 0.0, "-", "p"]],
	"iriy": [["p_apple", 34, 8.0, 0.85, 1.35, 0.6, "c", "o"], ["p_apple", 30, 7.0, 1.2, 1.7, 0.7, "c", "e"], ["p_birch_a", 22, 6.5, 0.9, 1.4, 0.4, "c", "o"], ["p_tree_l", 14, 11.0, 0.9, 1.4, 0.7, "c", "o"], ["p_bush_y", 60, 3.0, 0.8, 1.6, 0.0, "-", "o"], ["p_iris", 130, 2.0, 0.8, 1.6, 0.0, "-", "o"], ["p_iris", 60, 2.6, 0.8, 1.3, 0.0, "-", "p"], ["p_fern_g", 70, 2.0, 0.7, 1.3, 0.0, "-", "o"], ["p_fount", 5, 34.0, 0.9, 1.1, 1.9, "h", "o"], ["p_arch", 8, 22.0, 0.9, 1.2, 0.0, "t", "p"], ["p_pillar", 18, 10.0, 0.6, 1.1, 0.7, "h", "o"], ["p_rock_s", 24, 6.0, 0.5, 1.3, 1.5, "h", "o"], ["p_rock_s", 44, 4.5, 0.8, 1.9, 0.0, "h", "s"], ["p_cliff_n", 26, 11.0, 0.9, 1.7, 6.0, "h", "e"], ["p_oak", 3, 40.0, 0.8, 1.05, 1.9, "c", "o"]],
	"kapishche": [["p_idol_a", 16, 13.0, 0.7, 1.4, 1.0, "h", "o"], ["p_idol_b", 18, 11.0, 0.7, 1.4, 0.8, "h", "o"], ["p_idol_a", 16, 13.0, 1.6, 2.6, 1.6, "h", "e"], ["p_pyre", 14, 13.0, 0.8, 1.2, 1.0, "h", "o"], ["p_bloodstone", 26, 7.0, 0.7, 1.5, 0.8, "h", "o"], ["p_chains", 12, 14.0, 0.9, 1.4, 0.5, "h", "o"], ["p_rock_o", 54, 4.5, 0.7, 1.9, 0.0, "h", "s"], ["p_rock_o", 26, 6.0, 0.5, 1.4, 1.5, "h", "o"], ["p_cliff_o", 26, 11.0, 0.9, 1.6, 6.0, "h", "e"], ["p_tree_burnt_a", 26, 7.0, 0.9, 1.5, 0.55, "c", "o"], ["p_tree_burnt_b", 30, 5.5, 1.1, 1.8, 0.5, "c", "e"], ["p_skullpole", 30, 8.0, 0.9, 1.4, 0.0, "-", "p"], ["p_candles", 40, 4.0, 0.9, 1.5, 0.0, "-", "o"], ["p_bones", 36, 5.0, 0.9, 1.9, 0.0, "-", "o"], ["p_fern_c", 70, 2.0, 0.7, 1.4, 0.0, "-", "o"], ["p_rock_c", 90, 1.8, 0.6, 1.6, 0.0, "-", "o"], ["p_ribs", 4, 26.0, 1.0, 1.7, 0.0, "t", "o"], ["p_grave_b", 16, 6.0, 0.8, 1.3, 0.5, "h", "o"]],
	"nav": [["p_bonetree_a", 44, 6.5, 0.8, 1.5, 0.45, "c", "o"], ["p_bonetree_b", 44, 5.0, 0.8, 1.4, 0.35, "c", "o"], ["p_bonetree_a", 46, 5.5, 1.2, 1.9, 0.6, "c", "e"], ["p_spire_b", 12, 12.0, 0.6, 1.2, 1.5, "h", "o"], ["p_spire_a", 34, 8.0, 1.2, 2.2, 2.4, "h", "e"], ["p_hand", 10, 15.0, 0.8, 1.7, 0.6, "h", "o"], ["p_candles", 60, 4.0, 0.9, 1.7, 0.0, "-", "o"], ["p_candles", 26, 6.0, 0.9, 1.4, 0.0, "-", "p"], ["p_grave_b", 34, 5.0, 0.8, 1.3, 0.5, "h", "o"], ["p_ribs", 6, 18.0, 0.9, 1.6, 0.0, "t", "o"], ["p_rock_d", 26, 6.0, 0.5, 1.4, 1.5, "h", "o"], ["p_rock_d", 50, 4.5, 0.8, 2.0, 0.0, "h", "s"], ["p_mush_s", 80, 2.2, 0.8, 2.0, 0.0, "-", "o"], ["p_bones", 26, 6.0, 0.9, 1.8, 0.0, "-", "o"], ["p_skullpole", 14, 11.0, 0.9, 1.3, 0.0, "-", "p"], ["p_menhir", 14, 9.0, 0.8, 1.4, 0.8, "h", "o"]],
	"baikal": [["p_larch", 46, 7.0, 0.8, 1.35, 0.45, "c", "o"], ["p_larch", 30, 6.0, 1.1, 1.6, 0.5, "c", "e"], ["p_pine_a", 34, 6.0, 0.9, 1.4, 0.4, "c", "o"], ["p_serge", 12, 15.0, 0.9, 1.15, 0.9, "c", "p"], ["p_ytotem", 14, 13.0, 0.9, 1.25, 0.35, "c", "p"], ["p_nest", 12, 13.0, 0.8, 1.2, 1.2, "h", "o"], ["p_rock_l", 24, 6.0, 0.5, 1.3, 1.6, "h", "o"], ["p_rock_l", 46, 4.5, 0.8, 2.0, 0.0, "h", "s"], ["p_cliff_n", 26, 10.0, 1.0, 1.8, 6.0, "h", "e"], ["p_boat", 9, 16.0, 0.9, 1.15, 1.3, "h", "b"], ["p_rock_c", 120, 1.8, 0.6, 1.7, 0.0, "-", "o"], ["p_rock_c", 90, 1.5, 0.8, 2.0, 0.0, "-", "w"], ["p_reed", 40, 1.8, 0.7, 1.1, 0.0, "-", "w"], ["p_bush_y", 60, 3.2, 0.7, 1.4, 0.0, "-", "o"], ["p_fern_y", 90, 2.2, 0.6, 1.1, 0.0, "-", "o"], ["p_log", 12, 8.0, 0.8, 1.4, 0.0, "t", "o"], ["p_bones", 18, 7.0, 0.9, 1.6, 0.0, "-", "o"], ["p_stump_g", 14, 7.0, 0.8, 1.2, 0.55, "c", "o"]],
	"hub": [["p_pine_a", 90, 4.2, 0.9, 1.5, 0.4, "c", "e"], ["p_pine_b", 60, 3.5, 0.8, 1.4, 0.35, "c", "e"], ["p_rock_a", 14, 8.0, 0.5, 1.2, 1.5, "h", "e"], ["p_rock_c", 60, 2.0, 0.6, 1.5, 0.0, "-", "o"], ["p_fern_g", 60, 2.0, 0.7, 1.2, 0.0, "-", "e"], ["p_bush_g", 26, 3.0, 0.7, 1.3, 0.0, "-", "e"]],
}

var desc: Dictionary
var biome := "swamp"
var kind := "stage"
var R := 78.0
var hs: PackedFloat32Array
var masks: PackedColorArray
var rng := RandomNumberGenerator.new()
var pois := {}
var flats: Array = []      ## [Vector2, радиус, мягкость]
var paths: Array = []      ## отрезки троп
var grid := AStarGrid2D.new()
var taken: Array = []      ## занятые места [Vector2, радиус]
var water_y := -100.0
var lava_y := -100.0
var look: Dictionary
var env: Environment
var sun: DirectionalLight3D
var ambient: GPUParticles3D
var n1 := FastNoiseLite.new()
var n2 := FastNoiseLite.new()
var n3 := FastNoiseLite.new()
var n4 := FastNoiseLite.new()   ## крупные формы земли
var n5 := FastNoiseLite.new()   ## гребни и русла
var relief := "hub"            ## склад земли: холмы, горы, ущелья…
var _dir := Vector2(1, 0)

var prop_mat: ShaderMaterial
var _shape_cache := {}

## Склад земли: у каждой местности их несколько, выпадает по зерну.
const RELIEF := {"swamp": ["hollows", "hills"], "steppe": ["hills", "ravines"], "mines": ["terraces", "canyon"], "rifei": ["mountains", "pass"], "burnt": ["canyon", "crater"], "luko": ["coast", "hills"], "nav": ["crater", "spurs"], "dno": ["hollows", "canyon"], "iriy": ["hills", "terraces"], "kapishche": ["spurs", "crater"], "koschei": ["mountains", "terraces"], "baikal": ["coast"], "hub": ["hub"]}
const RELIEF_NAME := {"hollows": "низины и озёра", "hills": "холмы", "ravines": "балки и овраги", "terraces": "уступы", "canyon": "ущелья", "mountains": "горы", "pass": "перевал", "crater": "кольцо гор", "coast": "морской берег", "spurs": "отроги", "hub": ""}
static func relief_of(b: String, sd: int) -> String: var l: Array = RELIEF[b]; return l[posmod(sd / 7, l.size())]
func setup(d: Dictionary) -> void:
	desc = d; biome = d.biome; kind = d.kind; look = LOOK[biome]
	rng.seed = int(d.seed); R = {"stage": 156.0, "boss": 54.0, "hub": 34.0, "rest": 40.0}[kind]; relief = String(d.get("relief", "")) if String(d.get("relief", "")) != "" else relief_of(biome, int(d.seed))
	if kind in ["boss", "rest"]: relief = "arena"
	match kind:
		"stage": STEP = 1.5; N = 257
		"boss", "rest": N = 193
		"hub": N = 161
	HALF = (N - 1) * STEP * 0.5; GN = int(HALF * 2.0 / CELL); _dir = Vector2.from_angle(float(int(d.seed) % 628) * 0.01)
	for i in 5:
		var n: FastNoiseLite = [n1, n2, n3, n4, n5][i]; n.seed = int(d.seed) % 100000 + i * 77; n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = [0.014, 0.045, 0.02, 0.0068, 0.0082][i]; n.fractal_octaves = [3, 3, 2, 2, 2][i]
	if biome in ["swamp", "luko", "dno", "baikal"]: water_y = -0.38
	if biome == "burnt" and kind == "stage": lava_y = -2.35

func build(progress: Callable) -> void:
	_place_pois(); progress.call(0.08); await get_tree().process_frame
	await _heights(); if kind == "stage": await _ramps()
	_reach()
	if kind == "stage": _spots()
	progress.call(0.35); await get_tree().process_frame
	_terrain(); progress.call(0.5); await get_tree().process_frame
	_atmosphere()
	prop_mat = Models.prop_mat("prop_" + biome, {"top_tint": Color(Color(look.top_c), look.top_a)})
	if kind == "hub": _hub()
	if kind == "rest": _rest()
	if kind == "stage": _dress_sites(); progress.call(0.6); await get_tree().process_frame
	_props(); progress.call(0.78); await get_tree().process_frame
	await _grass()
	progress.call(0.9); await get_tree().process_frame
	_grid()
	if kind == "stage": _map()
	progress.call(1.0)
## Разложить тяжёлый расчёт по ядрам. f(i) не должна трогать дерево сцены.
## Землю могут убрать, не достроив: сперва дождаться рабочих, они читают её высоты.
var _task := -1
func _exit_tree() -> void: if _task >= 0: WorkerThreadPool.wait_for_group_task_completion(_task); _task = -1
func _parallel(n: int, f: Callable) -> void:
	var id := WorkerThreadPool.add_group_task(f, n, -1, true); _task = id
	while not WorkerThreadPool.is_group_task_completed(id): await get_tree().process_frame
	_task = -1; WorkerThreadPool.wait_for_group_task_completion(id)

# ---------- Разметка ----------
func _free_spot(rmin: float, rmax: float, gap: float, tries: int = 60) -> Vector2:
	var best := Vector2.ZERO; var bd := -1e9
	for i in tries:
		var a := rng.randf() * TAU; var r := sqrt(rng.randf_range(rmin * rmin, rmax * rmax)); var p := Vector2(cos(a), sin(a)) * r; var d := 1e9
		for f: Array in flats: d = minf(d, p.distance_to(f[0]) - gap)
		if d > 0.0 and not _dry(p): continue
		if d > 0.0: return p
		if d > bd: bd = d; best = p
	return best

func _poi(key: String, p: Vector2, r: float, many: bool = false) -> void:
	flats.append([p, r, 6.0])
	if many: (pois.get_or_add(key, []) as Array).append(p)
	else: pois[key] = p

var nodes: Array = []     ## узлы дорог: [Vector2, радиус ровного места, высота]
func _node(p: Vector2, r: float) -> int: nodes.append([p, r, 0.0]); return nodes.size() - 1
func _dry(p: Vector2) -> bool: return water_y < -50.0 or _raw(p.x, p.y) > water_y + 1.0
func _place_pois() -> void:
	if kind == "hub":
		_poi("spawn", Vector2(0, 9), 30.0); pois["spawn"] = Vector2(-1.2, 17.2); pois["portal"] = Vector2(0, -21); return
	if kind == "boss":
		_poi("center", Vector2.ZERO, 44.0); pois["spawn"] = Vector2(0, 37); pois["portal"] = Vector2(0, -37); return
	if kind == "rest":
		_poi("center", Vector2.ZERO, 29.0); pois["spawn"] = Vector2(0, 21); pois["portal"] = Vector2(0, -22); return
	var a := rng.randf() * TAU
	for i in 30:
		if _dry(Vector2(cos(a), sin(a)) * R * 0.84): break
		a += 0.4
	_poi("spawn", Vector2(cos(a), sin(a)) * R * 0.84, 9.0); _node(pois.spawn, 8.0)
	var b := a + PI + rng.randf_range(-0.6, 0.6)
	for i in 30:
		if _dry(Vector2(cos(b), sin(b)) * R * 0.74): break
		b += 0.31
	_poi("portal", Vector2(cos(b), sin(b)) * R * 0.74, 14.0); _node(pois.portal, 13.0)
	# тихие места: здесь стоит Чур, нечисть сюда не ходит
	pois["haven"] = []
	for i in 2:
		var t := (pois.spawn as Vector2).lerp(pois.portal, [0.36, 0.72][i]) + (pois.portal as Vector2 - pois.spawn as Vector2).orthogonal().normalized() * rng.randf_range(-46.0, 46.0); var p := t; var bd := 1e9
		for k in 60:
			var q := t + Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 34.0; if q.length() > R * 0.82 or not _dry(q) or flats.any(func(f: Array) -> bool: return q.distance_to(f[0]) < 34.0): continue
			if q.distance_to(t) < bd: bd = q.distance_to(t); p = q
		flats.append([p, 9.5, 6.0]); (pois.haven as Array).append(p); _node(p, 9.0)
	# места: крупные поляны, на которых потом случается всё важное
	var kinds := ["camp", "camp", "camp", "village", "graves", "stones", "ruins", "ruins", "work", "graves", "camp", "stones", "ruins", "work", "village", "camp", "graves", "stones", "camp", "ruins", "fort", "stones", "camp", "graves", "fort", "work"]
	pois["site"] = []
	for i in SITES:
		var r: float = 10.5 if kinds[i] in ["village", "camp", "fort"] else 9.0; var p := _free_spot(10.0, R * 0.87, 20.0, 200); flats.append([p, r, 7.0]); (pois.site as Array).append({"p": p, "r": r, "k": kinds[i]}); _node(p, r)
	# дороги: связать все места кратчайшей сетью и добавить пару лишних
	var got := [0]; var left := range(1, nodes.size()); var ed := {}
	while left.size() > 0:
		var bi := -1; var bj := -1; var bd := 1e9
		for i: int in got: for j: int in left: var d: float = (nodes[i][0] as Vector2).distance_to(nodes[j][0]); if d < bd: bd = d; bi = i; bj = j
		got.append(bj); left.erase(bj); _road(bi, bj); ed[Vector2i(mini(bi, bj), maxi(bi, bj))] = true
	var extra := 0
	for i in nodes.size():
		for j in range(i + 1, nodes.size()):
			if extra < 10 and not ed.has(Vector2i(i, j)) and (nodes[i][0] as Vector2).distance_to(nodes[j][0]) < 56.0: extra += 1; _road(i, j)

const SITES := 26
const SLOPE := 0.33        ## круче дороги не бывают
var roads: Array = []      ## [точки, откуда, куда]: по ним режется склон
func _road(i: int, j: int) -> void:
	var p0: Vector2 = nodes[i][0]; var p1: Vector2 = nodes[j][0]; var m := (p0 + p1) * 0.5 + (p1 - p0).orthogonal() * rng.randf_range(-0.2, 0.2); paths.append([p0, m]); paths.append([m, p1]); roads.append([[p0, m, p1], i, j])

# ---------- Рельеф ----------
## Крупная форма земли: холмы, горы, ущелья, уступы. Дороги и поляны потом врезаются в неё.
func _raw(x: float, z: float) -> float:
	var h := 0.0; var a := n1.get_noise_2d(x, z); var b := n2.get_noise_2d(x, z); var c := n4.get_noise_2d(x, z)
	match relief:
		"hub": h = a * 3.0 + b * 0.6
		"arena": h = a * 6.0 + b * 1.3; if biome == "baikal" and kind == "boss": h = lerpf(h, -3.6, smoothstep(44.0, 52.0, sqrt(x * x + z * z) + a * 6.0)) # остров посреди озера
		"hollows": h = a * 5.0 + b * 1.1 + maxf(c, 0.0) * 22.0
		"hills": h = smoothstep(-0.4, 0.5, c) * 19.0 + a * 6.5 + b * 1.0 - 1.5
		"ravines": h = lerpf(8.0 + c * 12.0 + a * 3.0, -0.6 + b * 1.4, smoothstep(0.15, 0.055, absf(n5.get_noise_2d(x * 1.25, z * 1.25))))
		"mountains": var g := maxf(1.0 - absf(n5.get_noise_2d(x, z)) * 2.4, 0.0); h = g * g * 36.0 * smoothstep(-0.45, 0.25, c) + a * 5.0 + b * 1.7
		"pass": var d := absf(x * _dir.x + z * _dir.y + a * 30.0) / R; var g := maxf(1.0 - absf(n5.get_noise_2d(x * 1.3, z * 1.3)) * 2.4, 0.0); h = smoothstep(0.12, 0.6, d) * 27.0 + g * g * 15.0 * smoothstep(0.14, 0.5, d) + a * 3.0 + b * 1.5
		"terraces": var t := ((c * 0.75 + 0.5) * 28.0 + a * 5.0) / 5.5; h = (floorf(t) + smoothstep(0.7, 1.0, t - floorf(t))) * 5.5 + b * 0.9 - 2.0
		"canyon": h = lerpf(15.0 + a * 5.0 + c * 8.0, -0.6 + b * 1.3, smoothstep(0.19, 0.08, absf(n5.get_noise_2d(x, z))))
		"crater": var r := sqrt(x * x + z * z); var q := (r - R * 0.5 - a * 20.0) / 19.0; h = 21.0 * exp(-q * q) * smoothstep(-0.55, 0.1, c + 0.25) + smoothstep(0.55, 1.0, r / R) * 7.0 + a * 4.0 + b * 1.4
		"coast": var d := (x * _dir.x + z * _dir.y) / R + a * 0.22; h = lerpf(-1.9, 1.6, smoothstep(-0.52, -0.26, d)) + smoothstep(-0.22, 0.75, d) * 23.0 + (a * 4.0 + b) * smoothstep(-0.35, 0.1, d)
		"spurs": var r := sqrt(x * x + z * z) / R; var g := 0.5 + 0.5 * sin(atan2(z, x) * 4.0 + c * 5.0 + r * 1.5); h = g * g * 24.0 * smoothstep(0.14, 0.5, r) + a * 4.5 + b * 1.4
	if water_y > -50.0 and h < 0.1: h = maxf(0.1 + (h - 0.1) * 0.55, -1.25)
	match biome:
		"mines": h += 0.35 * sin(h * 2.4)
		"burnt": if kind == "stage": var gap := smoothstep(-0.12, 0.1, n2.get_noise_2d(x * 0.55 + 300.0, z * 0.55)); h = lerpf(h, -3.4, smoothstep(0.075, 0.03, absf(n3.get_noise_2d(x, z))) * gap * smoothstep(9.0, 3.5, h))
		"koschei": h = lerpf(h, -0.6, smoothstep(0.1, 0.22, n3.get_noise_2d(x * 0.7, z * 0.7)) * smoothstep(8.0, 3.0, h))
	return h
## Самое низкое место, где ещё можно поставить поляну или дорогу.
func _floor_y() -> float: return 0.3 if water_y > -50.0 else (-1.0 if lava_y > -50.0 else -100.0)
## Высоты полян сводятся так, чтобы между соседними можно было пройти пешком.
func _level_nodes() -> void:
	for q: Array in nodes:
		var p: Vector2 = q[0]; var h := 0.0
		for o: Vector2 in [Vector2.ZERO, Vector2(6, 0), Vector2(-6, 0), Vector2(0, 6), Vector2(0, -6)]: h += _raw(p.x + o.x, p.y + o.y) * 0.2
		q[2] = maxf(h, _floor_y())
	for it in 40:
		for e: Array in roads:
			var a: Array = nodes[e[1]]; var b: Array = nodes[e[2]]; var P: Array = e[0]; var l := maxf((P[0] as Vector2).distance_to(P[1]) + (P[1] as Vector2).distance_to(P[2]) - float(a[1]) - float(b[1]), 6.0) * SLOPE * 0.9; var d: float = float(a[2]) - float(b[2])
			if absf(d) > l: var k := (absf(d) - l) * 0.5 * signf(d); a[2] -= k; b[2] += k
## Полотно дороги: точки через два шага с высотой. Подъём нигде не круче SLOPE.
func _road_line(e: Array) -> Array:
	var P: Array = e[0]; var A: Array = nodes[e[1]]; var B: Array = nodes[e[2]]; var pts: Array[Vector2] = []
	for k in 2: var n := maxi(int((P[k] as Vector2).distance_to(P[k + 1]) / 2.0), 2); for i in n: pts.append((P[k] as Vector2).lerp(P[k + 1], float(i) / n))
	pts.append(P[2]); var n := pts.size(); var S := PackedFloat32Array(); S.resize(n); var h := PackedFloat32Array(); h.resize(n); var l := 0.0
	for i in n:
		if i > 0: l += pts[i].distance_to(pts[i - 1])
		S[i] = l
	for i in n:
		var v := 0.0; var c := 0
		for k in range(maxi(i - 4, 0), mini(i + 4, n - 1) + 1): v += _raw(pts[k].x, pts[k].y); c += 1
		var da := maxf(S[i] - float(A[1]), 0.0) * SLOPE; var db := maxf(l - S[i] - float(B[1]), 0.0) * SLOPE
		h[i] = clampf(maxf(v / c, _floor_y()), maxf(float(A[2]) - da, float(B[2]) - db), minf(float(A[2]) + da, float(B[2]) + db))
	for i in range(1, n): h[i] = minf(h[i], h[i - 1] + (S[i] - S[i - 1]) * SLOPE)
	for i in range(n - 2, -1, -1): h[i] = minf(h[i], h[i + 1] + (S[i + 1] - S[i]) * SLOPE)
	return [pts, h]

func _heights() -> void:
	hs.resize(N * N); masks.resize(N * N); var stage := kind == "stage"
	var rows := []; rows.resize(N); var mx := Mutex.new(); var ew := {"hub": 9.0, "stage": 30.0, "boss": 26.0, "rest": 18.0}[kind] as float; if kind == "boss" and biome == "baikal": ew = -1.0 # остров: дальше только вода
	if stage: _level_nodes()
	# дороги разложены по строкам сетки: каждая строка потом считается отдельно
	var by := []; by.resize(N); for j in N: by[j] = []
	const W := 13.0
	for e: Array in roads:
		var q := _road_line(e); var pts: Array = q[0]; var h: PackedFloat32Array = q[1]
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]; var b: Vector2 = pts[i + 1]; var seg := [a, b, h[i], h[i + 1], minf(a.x, b.x) - W, maxf(a.x, b.x) + W]
			for j in range(maxi(int((minf(a.y, b.y) - W + HALF) / STEP), 0), mini(int((maxf(a.y, b.y) + W + HALF) / STEP) + 1, N - 1) + 1): (by[j] as Array).append(seg)
	var fl: Array = []
	for i in flats.size():
		var f: Array = flats[i]; var fh := 0.0
		if stage: for q: Array in nodes: if q[0] == f[0]: fh = q[2]; break
		fl.append([f[0], f[1], fh])
	await _parallel(N, func(j: int) -> void:
		var z := j * STEP - HALF; var hr := PackedFloat32Array(); var mr := PackedColorArray(); hr.resize(N); mr.resize(N); var pm := PackedFloat32Array(); pm.resize(N); var sw := PackedFloat32Array(); sw.resize(N); var sh := PackedFloat32Array(); sh.resize(N); var wm := PackedFloat32Array(); wm.resize(N)
		for i in N:
			var x := i * STEP - HALF; var h := _raw(x, z); var r := sqrt(x * x + z * z); var edge := R + 5.0 + n2.get_noise_2d(x * 0.7, z * 0.7) * 5.0
			if r > edge: h += pow(minf((r - edge) / 18.0, 1.7), 1.3) * ew * (0.85 + 1.1 * n1.get_noise_2d(x * 1.3 + 90.0, z * 1.3) + 0.16 * n2.get_noise_2d(x, z))
			hr[i] = h
		for q: Array in by[j]:
			var a: Vector2 = q[0]; var b: Vector2 = q[1]; var ab := b - a; var l2 := maxf(ab.length_squared(), 0.01)
			for i in range(maxi(int((float(q[4]) + HALF) / STEP), 0), mini(int((float(q[5]) + HALF) / STEP) + 1, N - 1) + 1):
				var v := Vector2(i * STEP - HALF, z); var t := clampf((v - a).dot(ab) / l2, 0.0, 1.0); var d := v.distance_to(a + ab * t); if d > W: continue
				var rh := lerpf(q[2], q[3], t); var w := 1.0 - smoothstep(2.4, clampf(5.5 + absf(rh - hr[i]) * 0.75, 6.0, W), d); if w <= 0.0: continue
				var w2 := w * w * w; sw[i] += w2; sh[i] += w2 * rh; wm[i] = maxf(wm[i], w); pm[i] = maxf(pm[i], 1.0 - d / 4.2)
		for i in N:
			var x := i * STEP - HALF; var h := hr[i]; var p := pm[i]; var r := sqrt(x * x + z * z); var sec := 0.0
			if sw[i] > 0.0: h = lerpf(h, sh[i] / sw[i], wm[i])
			for f: Array in fl:
				var d := (f[0] as Vector2).distance_to(Vector2(x, z)); var fr: float = f[1]
				if d < fr + 13.0: var lim := fr + clampf(5.0 + absf(h - float(f[2])) * 0.75, 6.0, 13.0); if d < lim: h = lerpf(f[2], h, smoothstep(fr, lim, d))
			if r < R + 4.0:
				match biome:
					"swamp": sec = smoothstep(0.4, -0.3, h)
					"steppe": sec = smoothstep(3.0, 0.0, h) * 0.9
					"mines": sec = smoothstep(0.12, 0.35, n3.get_noise_2d(x, z))
					"burnt": sec = smoothstep(-0.6, -2.0, h) if stage else smoothstep(0.05, 0.3, n3.get_noise_2d(x * 2.0, z * 2.0))
					"luko", "baikal": sec = smoothstep(2.4, 0.8, h + n2.get_noise_2d(x, z) * 1.2)
					"dno": sec = smoothstep(0.02, 0.25, n3.get_noise_2d(x * 1.4, z * 1.4))
					"iriy": sec = smoothstep(0.16, 0.34, n3.get_noise_2d(x * 1.2, z * 1.2)) * 0.85
					"kapishche": sec = smoothstep(0.1, 0.3, n3.get_noise_2d(x * 1.5, z * 1.5))
					"nav": sec = smoothstep(0.08, 0.3, n3.get_noise_2d(x, z)) * 0.9
					"koschei": sec = smoothstep(0.12, 0.22, n3.get_noise_2d(x * 0.7, z * 0.7)) * (1.0 if stage else 0.4) * smoothstep(8.0, 3.0, h)
					"hub": sec = smoothstep(0.2, 0.45, n3.get_noise_2d(x * 2.0, z * 2.0)) * 0.7
			if biome == "rifei": sec = smoothstep(9.0, 17.0, h + n2.get_noise_2d(x, z) * 6.0)
			if kind == "hub": p = maxf(p, maxf(smoothstep(9.5, 6.0, r), maxf(smoothstep(3.6, 2.0, absf(x)) * smoothstep(26.0, 20.0, absf(z + 4.0)), smoothstep(3.0, 1.6, absf(z - 1.0)) * smoothstep(20.0, 15.0, absf(x)))))
			if kind == "boss": p = maxf(p, smoothstep(0.3, 0.0, absf(r - 30.0) - 1.5) * 0.9 + smoothstep(9.0, 6.0, r) * 0.8)
			if kind == "rest": p = maxf(p, smoothstep(12.0, 8.0, r) * 0.9 + smoothstep(3.4, 2.0, absf(x)) * smoothstep(27.0, 22.0, absf(z)))
			hr[i] = h; mr[i] = Color(clampf(p * 1.4, 0, 1), sec, 0, 1)
		mx.lock(); rows[j] = [hr, mr]; mx.unlock())
	for j in N:
		var hr: PackedFloat32Array = rows[j][0]; var mr: PackedColorArray = rows[j][1]
		for i in N: hs[j * N + i] = hr[i]; masks[j * N + i] = mr[i]
	for q: Dictionary in pois.get("site", []): _stain(q.p, q.r * 0.75)
	for q: Vector2 in pois.get("haven", []): _stain(q, 7.0)
	if stage: _stain(pois.portal, 11.0); _stain(pois.spawn, 6.0)
## Подъёмы из ям. Дно ущелья или котловина без выхода соединяется с остальной землёй пологой тропой.
var ramps := 0
var left := 0
var _ok := PackedByteArray()
var _mk := PackedInt32Array()
func _ramps() -> void:
	var g := RandomNumberGenerator.new(); g.seed = int(desc.seed) + 4242
	for turn in 3:
		var rows := []; rows.resize(GN); var mx := Mutex.new()
		await _parallel(GN, func(y: int) -> void:
			var b := PackedByteArray(); b.resize(GN); var z := -HALF + (y + 0.5) * CELL
			for x in GN: var px := -HALF + (x + 0.5) * CELL; b[x] = 1 if px * px + z * z < (R + 2.0) * (R + 2.0) and height(px, z) > lava_y + 0.35 and not _too_steep(px, z) else 0
			mx.lock(); rows[y] = b; mx.unlock())
		if not is_inside_tree(): return
		_ok = PackedByteArray(); for b: PackedByteArray in rows: _ok.append_array(b)
		_mk.resize(GN * GN); _mk.fill(0); var s := cell(pois.spawn); _fill(s.y * GN + s.x, 1); var pits := []
		for k in GN * GN:
			if _ok[k] == 1 and _mk[k] == 0: var l := _fill(k, 2); if l.size() >= 20: pits.append(l)
		left = pits.reduce(func(acc: int, x: PackedInt32Array) -> int: return acc + x.size(), 0); if Game.dev: print("ЯМА проход %d: %d ям, %d клеток, самая большая %d" % [turn, pits.size(), left, pits.reduce(func(acc: int, x: PackedInt32Array) -> int: return maxi(acc, x.size()), 0)])
		if pits.is_empty(): break
		for l: PackedInt32Array in pits: _ramp(l, g)
	_ok = PackedByteArray(); _mk = PackedInt32Array()
func _fill(k0: int, id: int) -> PackedInt32Array:
	var q := PackedInt32Array([k0]); _mk[k0] = id; var h := 0
	while h < q.size():
		var k := q[h]; h += 1; var x := k % GN
		for n: int in [k + 1 if x < GN - 1 else -1, k - 1 if x > 0 else -1, k + GN, k - GN]:
			if n >= 0 and n < GN * GN and _mk[n] == 0 and _ok[n] == 1: _mk[n] = id; q.append(n)
	return q
## Из многих прямых берётся та, где копать меньше всего. Чужие дороги и поляны не трогаем.
func _ramp(l: PackedInt32Array, g: RandomNumberGenerator) -> void:
	var best := []; var bc := 1e9
	for i in 700:
		var k := l[g.randi() % l.size()]; var a := Vector2(-HALF + (k % GN + 0.5) * CELL, -HALF + (k / GN + 0.5) * CELL); var b := a + Vector2.from_angle(g.randf() * TAU) * g.randf_range(7.0, 56.0); var c := cell(b)
		if c.x < 0 or c.y < 0 or c.x >= GN or c.y >= GN or _mk[c.y * GN + c.x] != 1: continue
		var ha := height(a.x, a.y); var hb := height(b.x, b.y); var ln := a.distance_to(b); if absf(hb - ha) > ln * 0.6: continue
		var cost := ln * 0.8; var n := int(ln / 1.5)
		for j in n + 1:
			var t := float(j) / n; var p := a.lerp(b, t); var dh := absf(lerpf(ha, hb, t) - height(p.x, p.y)); cost += dh * 1.5
			if dh > 0.7 and (mask(p.x, p.y).r > 0.25 or flats.any(func(f: Array) -> bool: return p.distance_to(f[0]) < float(f[1]) + 6.0)): cost = 1e9; break
			if cost > bc: break
		if cost < bc: bc = cost; best = [a, b, ha, hb]
	if best.is_empty(): return
	ramps += 1; var A: Vector2 = best[0]; var B: Vector2 = best[1]; var ab := B - A; const W := 9.0
	for j in range(maxi(int((minf(A.y, B.y) - W + HALF) / STEP), 0), mini(int((maxf(A.y, B.y) + W + HALF) / STEP) + 1, N - 1) + 1):
		for i in range(maxi(int((minf(A.x, B.x) - W + HALF) / STEP), 0), mini(int((maxf(A.x, B.x) + W + HALF) / STEP) + 1, N - 1) + 1):
			var v := Vector2(i * STEP - HALF, j * STEP - HALF); var t := clampf((v - A).dot(ab) / ab.length_squared(), 0.0, 1.0); var d := v.distance_to(A + ab * t); if d > W: continue
			var k := j * N + i; var rh := lerpf(best[2], best[3], t); var w := 1.0 - smoothstep(2.6, clampf(4.5 + absf(rh - hs[k]) * 0.6, 5.5, W), d); if w <= 0.0: continue
			if masks[k].r > 0.25: w *= 0.15
			hs[k] = lerpf(hs[k], rh, w); var m := masks[k]; m.r = maxf(m.r, 0.62 * smoothstep(0.75, 1.0, w)); masks[k] = m
## Куда можно дойти пешком от начала: только туда ставим сундуки и святыни.
var reach := PackedByteArray()
func _slope_ok(x: float, z: float) -> bool: return x * x + z * z < (R + 2.0) * (R + 2.0) and height(x, z) > lava_y + 0.5 and normal(x, z).y > 0.72 and not _too_steep(x, z)
func _reach() -> void:
	reach.resize(GN * GN); reach.fill(0); var s := cell(pois.spawn); var q: Array[Vector2i] = [s]; reach[s.y * GN + s.x] = 1; var h := 0
	while h < q.size():
		var c := q[h]; h += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := c + d; if n.x < 0 or n.y < 0 or n.x >= GN or n.y >= GN or reach[n.y * GN + n.x] == 1: continue
			if _slope_ok(-HALF + (n.x + 0.5) * CELL, -HALF + (n.y + 0.5) * CELL): reach[n.y * GN + n.x] = 1; q.append(n)
func reached(p: Vector2) -> bool: var c := cell(p); return c.x >= 0 and c.y >= 0 and c.x < GN and c.y < GN and reach[c.y * GN + c.x] == 1
## Мелкое место на пологом: r свободного вокруг, gap от прочих отметок.
func _nook(r: float, gap: float, flat: float = 0.93) -> Vector2:
	for i in 220:
		var p := Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * R * 0.92
		if not reached(p) or height(p.x, p.y) < water_y + 0.4 or normal(p.x, p.y).y < flat or not _off_road(p, r + 1.6): continue
		if flats.any(func(f: Array) -> bool: return p.distance_to(f[0]) < float(f[1]) + r + gap): continue
		flats.append([p, r, 0.0]); return p
	return Vector2.INF
func _spots() -> void:
	for q: Array in [["nook", 14, 2.6, 13.0, 0.95], ["chest", 11, 1.2, 4.0, 0.88], ["urn", 40, 0.6, 2.0, 0.82]]:
		pois[q[0]] = []
		for i: int in q[1]: var p := _nook(q[2], q[3], q[4]); if p != Vector2.INF: (pois[q[0]] as Array).append(p)
## Утоптанная земля посреди места.
func _stain(c: Vector2, r: float) -> void:
	for j in range(maxi(int((c.y - r + HALF) / STEP), 0), mini(int((c.y + r + HALF) / STEP) + 1, N - 1) + 1):
		for i in range(maxi(int((c.x - r + HALF) / STEP), 0), mini(int((c.x + r + HALF) / STEP) + 1, N - 1) + 1):
			var x := i * STEP - HALF; var z := j * STEP - HALF; var v := smoothstep(r, r * 0.55, Vector2(x - c.x, z - c.y).length() + n2.get_noise_2d(x * 2.0, z * 2.0) * 2.5) * 0.8; var m := masks[j * N + i]; if v > m.r: m.r = v; m.g *= 1.0 - v; masks[j * N + i] = m
## Схема земли сверху: для карты и круга в углу экрана.
## Рисует карту шейдер прямо по высотам и маскам: мылу взяться неоткуда.
var map_h: ImageTexture        ## высоты
var map_m: ImageTexture        ## тропы и второй слой земли
var map_t: ImageTexture        ## деревья и камни: по одному на клетку
var map_lo := 0.0
var map_hi := 20.0
const MAPC := 3.0
func map_r() -> float: return R + 14.0
func _map() -> void:
	map_h = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, hs.to_byte_array())); var b := PackedByteArray(); b.resize(N * N * 4); var l := []
	for k in N * N: var c := masks[k]; b[k * 4] = int(c.r * 255.0); b[k * 4 + 1] = int(c.g * 255.0); b[k * 4 + 3] = 255
	for k in range(0, N * N, 17): var x := (k % N) * STEP - HALF; var z := (k / N) * STEP - HALF; if x * x + z * z < R * R: l.append(hs[k])
	l.sort(); map_lo = l[int(l.size() * 0.04)]; map_hi = l[int(l.size() * 0.97)]
	map_m = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, b)); var n := ceili(HALF * 2.0 / MAPC); var t := PackedByteArray(); t.resize(n * n * 4)
	for q: Array in glyphs:
		var p: Vector2 = (q[0] + Vector2(HALF, HALF)) / MAPC; var c := Vector2i(p); if c.x < 0 or c.y < 0 or c.x >= n or c.y >= n: continue
		var k := (c.y * n + c.x) * 4; if t[k + 3] == 0: t[k] = int((p.x - c.x) * 255.0); t[k + 1] = int((p.y - c.y) * 255.0); t[k + 2] = int(clampf(float(q[1]), 0.0, 1.0) * 255.0); t[k + 3] = [75, 140, 255][q[2]]
	map_t = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, t))
var glyphs := []               ## [место, размер 0..1, вид: крона, ель, камень]
static func glyph(m: String) -> int:
	for k: String in ["pine", "spire", "idol", "larch"]: if m.contains(k): return 1
	for k: String in ["tree", "birch", "apple", "coral", "mush_big"]: if m.contains(k): return 0
	for k: String in ["rock", "cliff", "crystal", "ice_a", "brain", "stone", "cairn", "baba", "hay"]: if m.contains(k): return 2
	return -1

func height(x: float, z: float) -> float:
	var fx := clampf((x + HALF) / STEP, 0.0, N - 1.001); var fz := clampf((z + HALF) / STEP, 0.0, N - 1.001); var i := int(fx); var j := int(fz); fx -= i; fz -= j; var k := j * N + i
	return lerpf(lerpf(hs[k], hs[k + 1], fx), lerpf(hs[k + N], hs[k + N + 1], fx), fz)

func normal(x: float, z: float) -> Vector3:
	return Vector3(height(x - 0.8, z) - height(x + 0.8, z), 1.6, height(x, z - 0.8) - height(x, z + 0.8)).normalized()

func at(p: Vector2, up: float = 0.0) -> Vector3:
	return Vector3(p.x, height(p.x, p.y) + up, p.y)
## Место подальше от точек и ещё не занятое.
func pick_site(from: Array, near: float, far: float, busy: Dictionary, g: RandomNumberGenerator, kinds: Array = []) -> int:
	var best := -1; var bs := -1e9
	for i in (pois.site as Array).size():
		if busy.has(i): continue
		var p: Vector2 = pois.site[i].p; var d := 1e9
		for q: Vector2 in from: d = minf(d, p.distance_to(q))
		var sc := -absf(d - clampf(d, near, far)) + g.randf() * 14.0 + (18.0 if pois.site[i].k in kinds else 0.0); if sc > bs: bs = sc; best = i
	return best

func mask(x: float, z: float) -> Color:
	return masks[clampi(roundi((z + HALF) / STEP), 0, N - 1) * N + clampi(roundi((x + HALF) / STEP), 0, N - 1)]

func _terrain() -> void:
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var idx := PackedInt32Array(); v.resize(N * N); nn.resize(N * N); idx.resize((N - 1) * (N - 1) * 6); var w := 0
	for j in N:
		for i in N:
			var k := j * N + i; v[k] = Vector3(i * STEP - HALF, hs[k], j * STEP - HALF)
			var l := hs[k - 1] if i > 0 else hs[k]; var r := hs[k + 1] if i < N - 1 else hs[k]; var u := hs[k - N] if j > 0 else hs[k]; var d := hs[k + N] if j < N - 1 else hs[k]
			nn[k] = Vector3(l - r, 2.0 * STEP, u - d).normalized()
			if i < N - 1 and j < N - 1:
				idx[w] = k; idx[w + 1] = k + 1; idx[w + 2] = k + N; idx[w + 3] = k + 1; idx[w + 4] = k + N + 1; idx[w + 5] = k + N; w += 6
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_COLOR] = masks; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/terrain.gdshader"); mat.set_shader_parameter("ga", load("res://assets/textures/ground_a.png")); mat.set_shader_parameter("gb", load("res://assets/textures/ground_b.png"))
	for q: Array in [["base", "base_a", "base_b"], ["path", "path_a", "path_b"], ["rock", "rock_a", "rock_b"], ["sec", "sec_a", "sec_b"]]:
		mat.set_shader_parameter(q[1], Color(look[q[0]][0])); mat.set_shader_parameter(q[2], Color(look[q[0]][1]))
	mat.set_shader_parameter("base_ch", look.bch); mat.set_shader_parameter("path_ch", look.pch); mat.set_shader_parameter("sec_ch", look.sch); mat.set_shader_parameter("wet", look.wet); mat.set_shader_parameter("water_y", water_y)
	if look.has("crack"): mat.set_shader_parameter("crack_glow", Color(look.crack))
	if look.has("srough"): mat.set_shader_parameter("sec_rough", look.srough)
	mat.set_shader_parameter("sparkle", look.get("sparkle", 0.0)); mat.set_shader_parameter("caust", look.get("caust", 0.0))
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat; add_child(mi)
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; b.set_meta("ground", true); var cs := CollisionShape3D.new(); var hm := HeightMapShape3D.new();  hm.map_width = N; hm.map_depth = N; var hd := hs.duplicate(); if STEP != 1.0: for i in hd.size(): hd[i] /= STEP
	hm.map_data = hd; cs.shape = hm; cs.scale = Vector3.ONE * STEP;  b.add_child(cs); add_child(b); ground = b.get_rid()
	for liq: Array in [[water_y, "water"], [lava_y, "lava"]]:
		if liq[0] > -50.0:
			var p := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(HALF * 2.0 - 2.0, HALF * 2.0 - 2.0); pm.subdivide_width = 24; pm.subdivide_depth = 24; p.mesh = pm; p.position.y = liq[0]; var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/%s.gdshader" % liq[1]); lm.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); if liq[1] == "water": _pool = p; if look.has("water"): for q: Array in [["shallow", 0], ["deep", 1], ["foam", 2]]: lm.set_shader_parameter(q[0], Color(look.water[q[1]]))
			if biome == "baikal": pm.size = Vector2(1400, 1400); _range()
			p.material_override = lm; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p)

var _pool: MeshInstance3D
## Вода уходит и возвращается: только на вид, ходить по дну можно и так.
func water_to(y: float, t: float) -> void: if _pool: create_tween().tween_property(_pool, "position:y", y, t).set_trans(Tween.TRANS_SINE)
## Горы того берега: стоят в озере кругом и тают в дымке.
func _range() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 77; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Models.mesh_of("p_cliff_n"); mm.instance_count = 58
	for i in 58: var an := i * TAU / 58.0 + g.randf_range(-0.05, 0.05); var rr := g.randf_range(290.0, 350.0); var s := g.randf_range(7.0, 13.0); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(s, s * g.randf_range(0.75, 1.25), s)), Vector3(cos(an) * rr, -3.0 - s, sin(an) * rr)))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = Models.prop_mat("range_baikal", {"top_tint": Color(0.94, 0.97, 1.0, 0.9)}); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)

# ---------- Воздух, свет, небо ----------
func _atmosphere() -> void:
	var q: int = int(Save.opt("quality"))
	env = Environment.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader")
	for k: Array in [["top", "top"], ["mid", "mid"], ["hor", "hor"], ["ground", "ground"], ["cloud_a", "ca"], ["cloud_b", "cb"], ["moon_col", "mcol"]]: sm.set_shader_parameter(k[0], Color(look[k[1]]))
	for k: String in ["clouds", "stars", "aurora", "moon"]: sm.set_shader_parameter(k, look[k])
	sm.set_shader_parameter("moon_dir", look.mdir); sm.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png"))
	var dome := Sky.new(); dome.sky_material = sm; dome.process_mode = Sky.PROCESS_MODE_QUALITY; dome.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY; env.sky = dome; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(look.amb); env.ambient_light_energy = look.amb_e; env.ambient_light_sky_contribution = 0.35
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = float(look.exp) * float(Save.opt("bright")); env.tonemap_white = 7.0
	env.adjustment_enabled = true; env.adjustment_saturation = look.sat; env.adjustment_contrast = 1.04
	env.fog_enabled = true; env.fog_light_color = Color(look.fog); env.fog_density = look.fog_d; env.fog_light_energy = 1.0; env.fog_sky_affect = 0.12; env.fog_aerial_perspective = 0.25; env.fog_height = -1.0; env.fog_height_density = 0.05
	env.glow_enabled = true; env.glow_intensity = 0.75; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN; env.set_glow_level(1, 0.6); env.set_glow_level(3, 1.0); env.set_glow_level(5, 0.7)
	env.ssao_enabled = q >= 1; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_light_affect = 0.15
	env.ssil_enabled = q >= 3
	env.volumetric_fog_enabled = q >= 1; env.volumetric_fog_density = look.vfog; env.volumetric_fog_albedo = Color(look.valb); env.volumetric_fog_emission = Color(look.fog) * 0.16; env.volumetric_fog_length = 72.0; env.volumetric_fog_anisotropy = 0.45; env.volumetric_fog_ambient_inject = 0.4; env.volumetric_fog_sky_affect = 0.0
	env.sdfgi_enabled = q >= 3; env.sdfgi_use_occlusion = true; env.sdfgi_energy = 0.8
	env.ssr_enabled = q >= 3 and biome in ["swamp", "koschei", "luko", "dno", "baikal"]
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.light_color = Color(look.sun); sun.light_energy = look.sun_e; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 95.0 if q >= 2 else 60.0; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if q >= 1 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.shadow_blur = 1.4; sun.light_volumetric_fog_energy = 1.6; sun.directional_shadow_blend_splits = q >= 2
	var md: Vector3 = (look.mdir as Vector3).normalized(); md.y = maxf(md.y, 0.42); add_child(sun); sun.look_at_from_position(md * 50.0, Vector3.ZERO)
	RenderingServer.global_shader_parameter_set("rim_color", Color(look.rim)); RenderingServer.global_shader_parameter_set("wind", Vector4(0.8, 0.45, float(look.wind), 0))
	_ambient_fx(); sky = Weather.new(self); add_child(sky)
var sky: Weather               ## погода
var tint_dirty := false        ## пора пересчитать свет
## Кровавый месяц: небо, туман и свет краснеют.
var _red := -1.0
func set_moon(v: float) -> void:
	if absf(v - _red) < 0.01: return
	_red = v; tint_dirty = true

func _ambient_fx() -> void:
	var a: Array = look.fx; ambient = GPUParticles3D.new(); ambient.amount = a[2]; ambient.lifetime = 7.0; ambient.preprocess = 7.0; ambient.visibility_aabb = AABB(Vector3(-30, -15, -30), Vector3(60, 30, 60)); ambient.local_coords = false
	var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(24, 9, 24); pm.gravity = Vector3.ZERO; pm.direction = (a[4] as Vector3).normalized(); pm.initial_velocity_min = (a[4] as Vector3).length() * 0.6; pm.initial_velocity_max = (a[4] as Vector3).length() * 1.3; pm.spread = 25.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = a[5]; pm.turbulence_noise_scale = 3.0; pm.scale_min = 0.5; pm.scale_max = 1.5; pm.color = Color(a[1]); pm.angle_max = 360.0; pm.angular_velocity_max = 90.0
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 0)); g.add_point(0.2, Color.WHITE); g.add_point(0.8, Color.WHITE); g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0)); var gt := GradientTexture1D.new(); gt.gradient = g; pm.color_ramp = gt; ambient.process_material = pm
	ambient.draw_pass_1 = Vfx.quad(a[3], a[0], Color.WHITE, a[6], biome not in ["koschei", "hub", "rifei", "steppe"]); add_child(ambient)

func _process(_d: float) -> void:
	var c := get_viewport().get_camera_3d()
	if c and ambient: ambient.global_position = c.global_position

func lamp(p: Vector3, col: Color, e: float, rad: float, shadow: bool = false) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = col; l.light_energy = e; l.omni_range = rad; l.omni_attenuation = 1.3; l.shadow_enabled = shadow and int(Save.opt("quality")) >= 2; l.distance_fade_enabled = true; l.distance_fade_begin = 42.0; l.distance_fade_length = 14.0; l.light_volumetric_fog_energy = 1.5; add_child(l); return l

# ---------- Окружение ----------
func _shape(model: String, how: String) -> Shape3D:
	var k := model + how
	if not _shape_cache.has(k):
		var m := Models.mesh_of(model)
		_shape_cache[k] = m.create_convex_shape(true, true) if how == "h" else m.create_trimesh_shape()
	return _shape_cache[k]

func solid(model: String, how: String, t: Transform3D, r: float = 0.5) -> void:
	var cs := CollisionShape3D.new()
	if how == "c":
		var c := CylinderShape3D.new(); c.radius = r * t.basis.get_scale().x; c.height = 9.0; cs.shape = c; cs.position = t.origin + Vector3(0, 4.0, 0)
	else: cs.shape = _shape(model, how); cs.transform = t
	var k := Vector2i(int((t.origin.x + 300.0) / 40.0), int((t.origin.z + 300.0) / 40.0))  # тела по клеткам: одно тело на сотни форм собирается слишком долго
	if not _bodies.has(k): _bodies[k] = []
	(_bodies[k] as Array).append(cs)
var _bodies := {}
## Собрать накопленные формы в неподвижные тела.
func _flush_bodies() -> void:
	for k: Vector2i in _bodies:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0
		for cs: CollisionShape3D in _bodies[k]: b.add_child(cs)
		add_child(b)
	_bodies.clear()

func place(model: String, p: Vector3, yaw: float, s: float = 1.0, how: String = "h", r: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = Models.mesh_of(model); mi.material_override = prop_mat; mi.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p); add_child(mi)
	if kind == "stage": mi.visibility_range_end = 210.0; mi.visibility_range_end_margin = 14.0
	if how != "-": solid(model, how, mi.transform, 0.5)
	if r > 0.0: taken.append([Vector2(p.x, p.z), r])
	if how == "-" and model != "h_tree" and thick(model): _occupy(soft, Vector2(p.x, p.z), minf(_girth(model) * s * 0.8, 2.4))
	if Game.dev: placed.append([model, mi.transform])
	return mi
var placed: Array = []         ## проверкам: всё, что стоит на земле
func _off_road(p: Vector2, w: float) -> bool:
	for s: Array in paths: if Geometry2D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) < w: return false
	return true
## Расставить по краю места: сколько, модель, доля радиуса, масштаб, столкновение, радиус препятствия. Лицом к середине.
func _around(c: Vector2, rr: float, n: int, model: String, sc: float, how: String, r: float, turn: float = 0.0, clear: float = 2.4) -> Array:
	var out := []; var a0 := rng.randf() * TAU
	if not Models.has(model): return out
	for i in n:
		for k in 5:
			var a := a0 + TAU * (i + k * 0.17 + rng.randf_range(-0.12, 0.12)) / n; var p := c + Vector2(cos(a), sin(a)) * rr * rng.randf_range(0.94, 1.08); var ok := _off_road(p, r + clear)
			for t: Array in taken: if ok and p.distance_to(t[0]) < r + t[1] + 0.3: ok = false; break
			if not ok: continue
			place(model, at(p, -0.06), atan2(c.x - p.x, c.y - p.y) + PI + turn + rng.randf_range(-0.18, 0.18), sc * rng.randf_range(0.93, 1.07), how, r); out.append(p); break
	return out
func _dress_sites() -> void:
	var fire := Color(look.fire_c); var ruin: String = "p_ruin_c" if biome in ["burnt", "kapishche"] else "p_ruin"; var wonder := true
	for s: Dictionary in pois.site:
		var c: Vector2 = s.p; var r: float = s.r
		match String(s.k):
			"camp":
				_around(c, r * 0.98, 3, "p_tent", 1.0, "t", 2.1); _around(c, r * 0.72, 3, "p_barrel" if biome != "baikal" else "p_nest", 1.0 if biome != "baikal" else 0.75, "h", 0.5 if biome != "baikal" else 1.0); _around(c, r * 0.95, 2, "p_banner" if biome != "baikal" else "p_ytotem", 1.0, "c", 0.3)
				var f := _around(c, r * 0.52, 1, "p_campfire", 1.0, "-", 0.9); for p: Vector2 in f: lamp(at(p, 1.0), fire, 4.2, 13.0, true); var fn := Vfx.fire_node(0.7, fire.lerp(Color("ff8a30"), 0.5)); add_child(fn); fn.position = at(p, 0.2)
			"village":
				_around(c, r * 1.12, 2, "h_izba_b", 0.95, "t", 4.2, PI); _around(c, r * 1.12, 1, "h_izba_a", 0.9, "t", 4.6, PI); _around(c, r * 0.8, 2, "p_cart", 1.0, "h", 1.1, 1.2); _around(c, r * 0.7, 3, "p_barrel", 1.0, "h", 0.5)
				for p: Vector2 in _around(c, r * 0.75, 2, "p_lamp", 1.05, "c", 0.3): lamp(at(p, 2.3), fire, 2.8, 11.0)
			"graves":
				_around(c, r * 0.92, 8, "p_grave_a", 1.0, "h", 0.5, 0.0, 1.2); _around(c, r * 0.68, 5, "p_grave_b", 1.0, "h", 0.5, 0.0, 1.2); lamp(at(c, 0.8), Color("6dffb4"), 1.6, 12.0)
			"stones":
				var mm: String = {"steppe": "p_baba", "rifei": "p_cairn", "nav": "p_hand", "kapishche": "p_idol_b", "dno": "p_brain", "iriy": "p_pillar", "baikal": "p_serge"}.get(biome, "p_menhir"); _around(c, r * 0.8, 7, mm, 1.0, "h", 0.8, 0.0, 1.0); lamp(at(c, 1.4), Color(look.rim), 2.4, 12.0)
			"ruins":
				_around(c, r * 1.0, 2, ruin, 1.0, "t", 3.2, 0.0, 1.5); _around(c, r * 0.85, 3, "p_pillar" if biome == "koschei" else "p_menhir", 0.9, "h", 0.8)
				if wonder: wonder = false; _around(c, r * 1.35, 1, "p_giant", 1.0, "t", 4.5, 0.0, 1.0)
			"fort":
				_around(c, r * 1.02, 6, "h_palisade", 0.8, "t", 1.4, PI * 0.5, 2.0); _around(c, r * 0.9, 1, "h_tower", 0.8, "t", 1.9); _around(c, r * 0.6, 2, "p_banner", 1.0, "c", 0.3); _around(c, r * 0.72, 3, "p_barrel", 1.0, "h", 0.5); lamp(at(c, 2.4), fire, 2.6, 13.0)
			"work":
				match biome:
					"mines": _around(c, r * 0.95, 2, "p_frame", 1.0, "t", 1.6, PI * 0.5); _around(c, r * 0.7, 3, "p_cart", 1.0, "h", 1.1); _around(c, r * 1.1, 1, "p_mill", 1.0, "t", 3.4)
					"dno": _around(c, r * 1.1, 1, "p_wreck", 0.75, "t", 4.4, PI * 0.5); _around(c, r * 0.75, 3, "p_barrel", 1.0, "h", 0.5); _around(c, r * 0.85, 2, "p_anchor", 0.9, "h", 0.8); lamp(at(c, 2.0), Color("7ff4ff"), 2.6, 13.0)
					"baikal": _around(c, r * 0.55, 1, "p_pump", 1.0, "h", 1.8); _around(c, r * 0.95, 2, "p_ytotem", 1.0, "c", 0.4); _around(c, r * 0.9, 3, "p_barrel", 1.0, "h", 0.5); lamp(at(c, 3.4), Color("4fc0ff"), 3.4, 15.0)
					"iriy": _around(c, r * 0.55, 1, "p_fount", 1.0, "h", 2.0); _around(c, r * 1.0, 2, "p_arch", 1.0, "t", 1.8, 0.0, 1.5); _around(c, r * 0.95, 3, "p_apple", 0.8, "c", 0.6)
					"kapishche": _around(c, r * 0.6, 1, "p_pyre", 1.1, "h", 1.2); _around(c, r * 0.95, 4, "p_idol_a", 0.8, "h", 0.9); _around(c, r * 0.9, 2, "p_chains", 1.0, "h", 0.6); lamp(at(c, 2.6), Color("ff6a30"), 3.4, 15.0)
					"koschei": _around(c, r * 0.95, 2, "p_wall", 1.0, "t", 2.2); _around(c, r * 0.95, 1, "p_ribs", 1.2, "t", 2.4)
					_: _around(c, r * 1.15, 1, "p_mill", 1.0, "t", 3.6); _around(c, r * 0.75, 3, "p_barrel", 1.0, "h", 0.5); _around(c, r * 0.85, 2, "p_cart", 1.0, "h", 1.1)

## Где встанут вещи: сундуки, кувшины, родники, святыни. Природа и фонари обходят эти круги.
var spots := {}
func _keep() -> void:
	for q: Array in [["chest", 1.5], ["urn", 0.9], ["nook", 3.0], ["haven", 8.0]]: for p: Vector2 in pois.get(q[0], []): _occupy(spots, p, q[1])
	for k: String in ["spawn", "portal"]: if pois.get(k) is Vector2: _occupy(spots, pois[k], 5.0)
func _props() -> void:
	var hash := {}; _keep()
	for t: Array in taken: _occupy(hash, t[0], t[1])
	for row: Array in PROPS[biome]:
		var model: String = row[0]; var cnt: int = row[1]; var gap: float = row[2]; var where: String = row[7]
		if kind == "boss" and biome == "baikal" and where == "e": continue # вокруг острова только озеро
		if kind == "boss":
			if where == "o": cnt = int(cnt * (0.3 if row[5] > 0.0 else 0.45))
		elif kind == "rest":
			if where == "o": cnt = int(cnt * 0.4)
		elif kind == "stage": cnt = int(cnt * (2.7 if where != "e" else 2.0)) if where != "b" and cnt > 6 else cnt
		var xs: Array[Transform3D] = []; var tries := cnt * 9
		while xs.size() < cnt and tries > 0:
			tries -= 1
			var a := rng.randf() * TAU; var rr := sqrt(rng.randf()) * (R + (3.0 if where != "s" else 14.0)) if where != "e" else rng.randf_range(R + 4.0, R + 15.0); var p := Vector2(cos(a), sin(a)) * rr; var sc := rng.randf_range(row[3], row[4]); var rad: float = maxf(row[5] * sc, 0.25)
			var m := mask(p.x, p.y); var h := height(p.x, p.y)
			if where == "o" and (m.r > 0.35 and row[5] > 0.0 or h < water_y + 0.1 or h < lava_y + 0.6): continue
			if where == "s" and (h < 2.0 or m.r > 0.05 or normal(p.x, p.y).y > 0.82): continue # на крутом склоне
			if where == "b" and (h > water_y + 0.9 or h < water_y - 0.2): continue # у кромки воды
			if where == "p" and (m.r < 0.02 or m.r > 0.3 or h < water_y + 0.15 or h < lava_y + 0.6): continue # у самой тропы
			if where == "f" and (h > water_y - 0.25 or h < water_y - 1.6): continue # на воде
			if where == "w" and (h > water_y + 0.35 or h < water_y - 0.55): continue
			if kind == "boss" and where != "e" and rr < (41.0 if row[5] > 0.0 else 9.0): continue
			if kind == "hub" and where != "e" and rr < 11.0 or kind == "rest" and where != "e" and rr < (29.0 if row[5] > 0.0 else 14.0): continue
			var ok := true
			if where != "e":
				for f: Array in flats:
					if kind == "stage" and p.distance_to(f[0]) < float(f[1]) + rad * 0.8 and (row[5] > 0.0 or f[1] > 5.0): ok = false; break
				if ok and where not in ["f", "s"] and normal(p.x, p.y).y < 0.8: ok = false
			if not ok or _blocked(hash, p, gap * 0.5 + rad * 0.5): continue
			if where != "e":
				var bd := _girth(model) * sc
				if _blocked(spots, p, bd * 0.9): continue
				if bd > 0.55 and _blocked(_solid, p, bd * 0.72): continue
				if bd > 0.55: _occupy(_solid, p, bd * 0.72)
			_occupy(hash, p, gap * 0.5)
			var b := Basis(Vector3.UP, rng.randf() * TAU)
			if row[5] == 0.0 or row[6] == "h": var nn := normal(p.x, p.y).lerp(Vector3.UP, 0.4 if where != "s" else 0.15).normalized(); b = Basis(Quaternion(Vector3.UP, nn)) * b
			if where == "f": h = water_y + 0.02 + 0.06 * sc; b = Basis(Vector3.UP, a * 7.0)
			var t := Transform3D(b.scaled(Vector3.ONE * sc), Vector3(p.x, h - (1.3 if where == "e" and row[6] == "h" else (0.06 if where != "s" else 0.5)) * sc, p.y)); xs.append(t)
			if row[6] != "-":
				solid(model, row[6], t, row[5])
			elif thick(model): _occupy(soft, p, _girth(model) * sc * 0.75)
			if (row[5] > 0.0 or where == "s") and where != "e": taken.append([p, rad])
			if row[5] > 0.0 or where == "s": var gl := glyph(model); if gl >= 0: glyphs.append([p, clampf((sc - 0.5) * (0.42 if not model.contains("cliff") else 1.0), 0.05, 1.0), gl])
			if model == "p_crystal_a" and xs.size() <= 9: lamp(t.origin + Vector3(0, 2.0 * sc, 0), Color("3dffb0"), 1.6, 9.0 * sc)
			if model == "p_mush_big" and xs.size() <= 12: lamp(t.origin + Vector3(0, 2.6 * sc, 0), Color("3fd6c8"), 1.5, 7.0 * sc)
			if model == "p_lavarock" and xs.size() <= 12: lamp(t.origin + Vector3(0, 0.9 * sc, 0), Color("ff7a26"), 1.3, 6.5 * sc)
			if model.begins_with("p_totem"): lamp(t.origin + Vector3(0, 1.9 * sc, 0), Color(look.fire_c), 1.1, 6.0 * sc)
			if model == "p_ice_a" and xs.size() <= 7: lamp(t.origin + Vector3(0, 1.8 * sc, 0), Color("6fb8ff"), 1.3, 8.0 * sc)
			if model == "p_pillar": lamp(t.origin + Vector3(0, 5.0 * sc, 0), Color("b26bff"), 2.2, 11.0)
		_multi(model, xs, prop_mat, row[5] == 0.0)
		if Game.dev: for t0 in xs: placed.append([model, t0])
	if kind == "stage":
		var li := 0
		for s: Array in paths: # фонари вдоль тропы
			li += 1; if li % 2 == 0: continue
			var p: Vector2 = (s[0] as Vector2).lerp(s[1], 0.5) + ((s[1] as Vector2) - (s[0] as Vector2)).orthogonal().normalized() * 3.4
			if height(p.x, p.y) > maxf(water_y, lava_y) + 0.2:
				var yaw := rng.randf() * TAU; var o := (s[1] as Vector2) - (s[0] as Vector2); o = o.normalized(); var ok := false
				for k: float in [0.0, 2.0, -2.0, 4.0, -4.0, 6.0]: # подвинуть вдоль тропы, если место занято
					var p2 := p + o * k; if not _blocked(_solid, p2, 1.1) and not _blocked(spots, p2, 0.8) and not taken.any(func(t: Array) -> bool: return p2.distance_to(t[0]) < float(t[1]) + 1.0): p = p2; ok = true; break
				if not ok: continue
				_occupy(_solid, p, 0.8); place("p_lamp", at(p, -0.05), yaw, 1.05, "c"); lamp(at(p) + Basis(Vector3.UP, yaw) * Vector3(0.68, 2.15, 0), Color(look.fire_c), 2.4, 10.0)
	_flush_bodies()

var _solid := {}               ## настоящие следы того, что уже выросло
var soft := {}                 ## кусты, костры, свечи: тела у них нет, но звери их обходят
var ground: RID                ## тело земли
const THIN := ["p_fern", "p_kovyl", "p_iris", "p_reed", "p_lily", "p_shells", "p_rock_c", "p_bones", "p_rails"]
static func thick(m: String) -> bool: return not THIN.any(func(x: String) -> bool: return m.begins_with(x))
static var _gir := {}
## Полуширина модели у земли, до трёх метров высоты: по ней видно, врастёт ли она в соседа.
static func _girth(m: String) -> float:
	if _gir.has(m): return _gir[m]
	var me := Models.mesh_of(m); var a := 0.0; var n := 0
	for s in me.get_surface_count(): for v: Vector3 in me.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: if v.y > 0.1 and v.y < 3.0: a = maxf(a, Vector2(v.x, v.z).length()); n += 1
	_gir[m] = a if n > 0 else 0.3; return _gir[m]
func _blocked(h: Dictionary, p: Vector2, r: float) -> bool:
	var c := Vector2i((p / 6.0).floor())
	for y in range(-1, 2):
		for x in range(-1, 2):
			for q: Array in h.get(c + Vector2i(x, y), []):
				if p.distance_to(q[0]) < r + q[1]: return true
	return false
func _occupy(h: Dictionary, p: Vector2, r: float) -> void:
	(h.get_or_add(Vector2i((p / 6.0).floor()), []) as Array).append([p, r])

func _multi(model: String, xs: Array[Transform3D], mat: Material, small: bool) -> void:
	var cells := {}; var q: int = int(Save.opt("quality")); var cs := 48.0 if small else 64.0
	for t in xs: (cells.get_or_add(Vector2i(int((t.origin.x + 300.0) / cs), int((t.origin.z + 300.0) / cs)), []) as Array).append(t)
	for c: Vector2i in cells:
		var a: Array = cells[c]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Models.mesh_of(model); mm.instance_count = a.size()
		for i in a.size(): mm.set_instance_transform(i, a[i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat
		if small: mi.visibility_range_end = [55.0, 70.0, 85.0, 105.0][q]; mi.visibility_range_end_margin = 8.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif kind == "stage": mi.visibility_range_end = [150.0, 190.0, 240.0, 320.0][q]; mi.visibility_range_end_margin = 14.0
		add_child(mi)

# ---------- Трава ----------
func _tuft(flower: bool) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = 5; var v := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var nn := PackedVector3Array()
	for b in 9:
		var a := b * 2.4 + r.randf() * 0.5; var o := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.02, 0.24); var h := r.randf_range(0.28, 0.62); var w := r.randf_range(0.022, 0.036); var s := Vector3(-sin(a), 0, cos(a)) * w; var l := Vector3(cos(a), 0, sin(a)) * h * r.randf_range(0.2, 0.55)
		var p := [o - s, o + s, o + l * 0.4 + Vector3(0, h * 0.55, 0) - s * 0.75, o + l * 0.4 + Vector3(0, h * 0.55, 0) + s * 0.75, o + l + Vector3(0, h, 0)]
		for k: int in [0, 1, 2, 1, 3, 2, 2, 3, 4]: v.append(p[k]); u.append(Vector2(0, [0.0, 0.0, 0.55, 0.55, 1.0][k])); c.append(Color.WHITE); nn.append(Vector3(0, 1, 0))
	if flower:
		var col := Color(look.fl)
		for f in 3:
			var o2 := Vector3(r.randf_range(-0.22, 0.22), r.randf_range(0.42, 0.66), r.randf_range(-0.22, 0.22))
			for k in 5: var a2 := k * TAU / 5.0; var d := Vector3(cos(a2), 0.25, sin(a2)) * 0.075; var e := Vector3(-sin(a2), 0, cos(a2)) * 0.032; for q: Vector3 in [o2, o2 + d - e, o2 + d + e]: v.append(q); u.append(Vector2(2, 0.8)); c.append(col); nn.append(Vector3(0, 1, 0))
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nn; arr[Mesh.ARRAY_TEX_UV] = u; arr[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

func _grass() -> void:
	var q: int = int(Save.opt("quality")); var dens: float = look.g_n * [0.3, 0.6, 0.9, 1.3][q]
	var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/grass.gdshader"); mat.set_shader_parameter("noise_tex", load("res://assets/textures/fx_noise.png")); mat.set_shader_parameter("col_low", Color(look.g_low)); mat.set_shader_parameter("col_high", Color(look.g_high)); mat.set_shader_parameter("col_alt", Color(look.g_alt)); mat.set_shader_parameter("fade_end", [36.0, 46.0, 58.0, 78.0][q])
	var ms := [_tuft(false), _tuft(true)]; var step := 16; var lim := int(R + 14.0); var cells: Array[Vector2i] = []
	for cz in range(-lim, lim, step): for cx in range(-lim, lim, step): if Vector2(cx + 8, cz + 8).length() <= lim + 6: cells.append(Vector2i(cx, cz))
	var out := []; out.resize(cells.size()); var mx := Mutex.new(); var sd := int(desc.seed) + 9
	await _parallel(cells.size(), func(ci: int) -> void:
		var g := RandomNumberGenerator.new(); g.seed = sd + ci * 131; var cx := cells[ci].x; var cz := cells[ci].y; var b0 := PackedFloat32Array(); var b1 := PackedFloat32Array(); var cnt := int(step * step * 1.9 * dens)
		for i in cnt:
			var x := cx + g.randf() * step; var z := cz + g.randf() * step; var r1 := g.randf(); var yw := g.randf() * TAU; var fl := g.randf(); var m := mask(x, z); var h := height(x, z)
			if m.r > 0.3 + r1 * 0.35 or h < maxf(water_y - 0.05, lava_y + 0.9): continue
			if biome in ["mines", "koschei"] and m.g > 0.4: continue
			if n2.get_noise_2d(x * 1.4, z * 1.4) < -0.12 + (r1 - 0.5) * 0.3: continue
			var s: float = (0.75 + r1 * 0.75) * look.g_h * 1.25 * (0.62 if desc.kind == "boss" else 1.0); var co := cos(yw) * s; var si := sin(yw) * s; var row := PackedFloat32Array([co, 0, si, x, 0, s, 0, h - 0.03, -si, 0, co, z])
			if fl < 0.09: b1.append_array(row)
			else: b0.append_array(row)
		mx.lock(); out[ci] = [b0, b1]; mx.unlock())
	for bufs: Array in out:
		for k in 2:
			var buf: PackedFloat32Array = bufs[k]
			if buf.is_empty(): continue
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = ms[k]; mm.instance_count = buf.size() / 12; mm.buffer = buf
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = [44.0, 54.0, 68.0, 88.0][q]; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(mi)

# ---------- Сетка путей ----------
## Крутизна самой грани земли под точкой, а не сглаженной: по ней ходит физика.
func _facet(x: float, z: float) -> float:
	var i := clampi(int((x + HALF) / STEP), 0, N - 2); var j := clampi(int((z + HALF) / STEP), 0, N - 2); var k := j * N + i; var a := hs[k]; var b := hs[k + 1]; var c := hs[k + N]; var d := hs[k + N + 1]
	return Vector2(maxf(absf(b - a), absf(d - c)), maxf(absf(c - a), absf(d - b))).length() / STEP
func _too_steep(x: float, z: float) -> bool:
	for o: Vector2 in [Vector2.ZERO, Vector2(0.6, 0.6), Vector2(-0.6, 0.6), Vector2(0.6, -0.6), Vector2(-0.6, -0.6)]: if _facet(x + o.x, z + o.y) > 1.25: return true
	return false
func _grid() -> void:
	grid.region = Rect2i(0, 0, GN, GN); grid.cell_size = Vector2(CELL, CELL); grid.offset = Vector2(-HALF + CELL * 0.5, -HALF + CELL * 0.5); grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grid.update()
	for j in GN:
		for i in GN:
			var x := -HALF + (i + 0.5) * CELL; var z := -HALF + (j + 0.5) * CELL
			if x * x + z * z > (R + 5.0) * (R + 5.0) or height(x, z) < lava_y + 0.35 or _too_steep(x, z): grid.set_point_solid(Vector2i(i, j))
	for t: Array in taken:
		var p: Vector2 = t[0]; var r: float = t[1] + 0.35; var c0 := cell(p - Vector2(r, r)); var c1 := cell(p + Vector2(r, r))
		for j in range(c0.y, c1.y + 1):
			for i in range(c0.x, c1.x + 1):
				if grid.is_in_bounds(i, j) and grid.get_point_position(Vector2i(i, j)).distance_to(p) < r + 0.5: grid.set_point_solid(Vector2i(i, j))

## Закрывает клетки, где по физике не поместится игрок: камни бывают шире своей отметки.
func refine(sp: PhysicsDirectSpaceState3D) -> void:
	var q := PhysicsShapeQueryParameters3D.new(); var c := CapsuleShape3D.new(); c.radius = 0.42; c.height = 1.5; q.shape = c; q.collision_mask = 1
	for j in GN:
		for i in GN:
			var k := Vector2i(i, j); if grid.is_point_solid(k): continue
			var p := grid.get_point_position(k); q.transform = Transform3D(Basis(), Vector3(p.x, height(p.x, p.y) + 1.5, p.y))
			for hit in sp.intersect_shape(q, 2): if not (hit.collider as Node).has_meta("ground"): grid.set_point_solid(k); break
	_flood()
## Закрытые карманы не в счёт: пути и враги держатся земли, куда можно дойти от начала.
var pockets := 0
var pit := PackedByteArray()   ## глухие ямы: упасть можно, выйти нельзя
func in_pit(p: Vector2) -> bool: var c := cell(p); return pit.size() > 0 and c.x >= 0 and c.y >= 0 and c.x < GN and c.y < GN and pit[c.y * GN + c.x] == 1
func _flood() -> void:
	var seen := PackedByteArray(); seen.resize(GN * GN); var s := _near(cell(pois.spawn)); if s.x < 0: return
	var q: Array[Vector2i] = [s]; seen[s.y * GN + s.x] = 1; var h := 0
	while h < q.size():
		var c := q[h]; h += 1
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n := c + d
			if n.x < 0 or n.y < 0 or n.x >= GN or n.y >= GN or seen[n.y * GN + n.x] == 1 or grid.is_point_solid(n): continue
			seen[n.y * GN + n.x] = 1; q.append(n)
	pockets = 0; pit.resize(GN * GN); pit.fill(0)
	for y in GN: for x in GN:
		if seen[y * GN + x] == 0 and not grid.is_point_solid(Vector2i(x, y)): grid.set_point_solid(Vector2i(x, y)); pockets += 1; pit[y * GN + x] = 1

func cell(p: Vector2) -> Vector2i: return Vector2i(int((p.x + HALF) / CELL), int((p.y + HALF) / CELL))
func walkable(p: Vector2) -> bool:
	var c := cell(p); return grid.is_in_boundsv(c) and not grid.is_point_solid(c)
func line_clear(a: Vector2, b: Vector2) -> bool:
	var d := a.distance_to(b); var n := int(d / 1.4) + 1
	for i in range(1, n):
		if not walkable(a.lerp(b, float(i) / n)): return false
	return true
func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var ca := _near(cell(a)); var cb := _near(cell(b))
	if ca.x < 0 or cb.x < 0: return PackedVector2Array()
	return grid.get_point_path(ca, cb, true)
func _near(c: Vector2i, far: int = 6) -> Vector2i:
	for r in far:
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) == r and grid.is_in_bounds(c.x + x, c.y + y) and not grid.is_point_solid(c + Vector2i(x, y)): return c + Vector2i(x, y)
	return Vector2i(-1, -1)
## Случайная точка для появления врага на кольце вокруг центра.
func spawn_point(c: Vector3, rmin: float, rmax: float, g: RandomNumberGenerator) -> Vector3:
	for i in 24:
		var a := g.randf() * TAU; var r := g.randf_range(rmin, rmax); var p := Vector2(c.x + cos(a) * r, c.z + sin(a) * r)
		if p.length() < R and walkable(p): return at(p)
	return at(pois.get("portal", Vector2.ZERO))

# ---------- Застава ----------
func _hub() -> void:
	var c := func(x: float, z: float, r: float) -> void: taken.append([Vector2(x, z), r])
	place("h_tree", at(Vector2(0, 0.5)), 0.0, 1.0, "-"); solid("", "c", Transform3D(Basis(), at(Vector2(0, 0.5))), 1.5); c.call(0, 0.5, 2.2)
	lamp(at(Vector2(0, 0.5), 5.0), Color("ffb050"), 5.0, 17.0, true); lamp(at(Vector2(0, -1.2), 2.0), Color("ff8a30"), 2.5, 7.0)
	place("h_izba_a", at(Vector2(-19, -9)), PI * 0.5 + PI + 0.25, 1.0, "t", 5.0); place("h_izba_b", at(Vector2(18.5, -10)), PI * 0.5 - 0.3, 1.0, "t", 4.5); place("h_izba_b", at(Vector2(-17, 13)), PI * 1.5 - 0.35, 1.05, "t", 4.5); place("h_izba_a", at(Vector2(17, 15)), PI * 0.5 + 0.4, 0.95, "t", 5.0)
	place("h_forge", at(Vector2(-13.5, 1.5)), -PI * 0.5, 1.1, "t", 2.4); lamp(at(Vector2(-14.5, 1.5), 1.8), Color("ff7a26"), 4.0, 9.0, true)
	place("p_wagon", at(Vector2(12.5, 0.5)), PI * 0.5, 1.05, "t", 2.6); lamp(at(Vector2(11.0, 0.5), 2.6), Color("ffc05a"), 3.0, 8.0)
	place("h_board", at(Vector2(6.5, -12.0)), PI - 0.35, 1.0, "t", 1.8); lamp(at(Vector2(6.5, -12.0), 3.0) + Vector3(0, 0, 1), Color("ffc05a"), 2.0, 7.0)
	place("p_portal", at(pois.portal), PI, 1.15, "t", 0.0); lamp(at(pois.portal, 2.6), Color("4ff2e2"), 4.0, 13.0)
	place("h_tower", at(Vector2(-9.5, -23)), 0.2, 1.0, "t", 2.4); place("h_tower", at(Vector2(9.5, -23.5)), -0.2, 1.0, "t", 2.4)
	var op := Vector2(-7.6, 7.4); var of := (Vector2(0.0, 16.0) - op).normalized(); pois["oak"] = op; pois["oak_yaw"] = atan2(-of.x, -of.y); pois["oak_t"] = op + of * 3.3; c.call(op.x, op.y, 3.4)
	for q: Array in [[0.0, 0.0, 1.75], [-2.7, -1.75, 0.5], [-2.2, -1.95, 0.35], [-3.2, -1.55, 0.35], [1.75, -2.05, 0.5]]: solid("", "c", Transform3D(Basis(), at(op + Vector2(q[0], q[1]).rotated(-float(pois.oak_yaw)))), q[2])
	place("p_well", at(Vector2(-9.6, 18.6)), 0.4, 1.0, "h", 1.4); place("p_campfire", at(Vector2(6.5, 9.5)), 0.0, 1.1, "-", 1.2); lamp(at(Vector2(6.5, 9.5), 1.0), Color("ff8a30"), 4.0, 11.0, true); pois["campfire"] = Vector2(6.5, 9.5)
	for q: Array in [[8.6, 11.2, 0.9], [4.4, 11.0, -0.9], [6.6, 6.9, 0.05]]: place("p_log", at(Vector2(q[0], q[1])), q[2], 0.7, "t")
	for q: Array in [[-14.4, 6.6], [-13.6, 7.2], [15.5, -3.6], [14.8, 4.4], [-16.5, 5.4]]: place("p_barrel", at(Vector2(q[0], q[1])), rng.randf() * 6.0, 1.0, "h", 0.5)
	for q: Array in [[-5, -8], [5, -6.5], [-10.5, 13.5], [11.5, 11.5], [3.6, 19.4], [-11, -7.5]]: place("p_lamp", at(Vector2(q[0], q[1])), rng.randf() * TAU, 1.05, "c"); lamp(at(Vector2(q[0], q[1]), 2.3), Color("ffb860"), 2.6, 9.5)
	for i in 46: # частокол с проёмом под врата
		var a := TAU * i / 46.0; var p := Vector2(sin(a), -cos(a)) * 29.5
		if absf(angle_difference(a, 0.0)) < 0.3: continue
		place("h_palisade", at(p, -0.1), -a, 1.0, "h", 1.5)
	pois["npc_bear"] = Vector2(-11.0, 2.8); pois["npc_bayun"] = Vector2(10.2, 0.4); pois["npc_yaga"] = Vector2(-8.8, -9.0); pois["npc_fox"] = Vector2(8.2, 13.6); pois["cases"] = Vector2(3.6, 14.6); pois["tree"] = Vector2(0, -2.0); pois["board"] = Vector2(6.1, -11.0)
	pois["dummy"] = [Vector2(20.5, 1.2), Vector2(22.5, 4.6), Vector2(20.8, 8.0)]; pois["range"] = Vector2(14.6, 7.0)
	for q: Array in [["p_pumpkins", -13.0, -5.6, 0.3], ["p_pumpkins", 15.6, 3.0, 2.2], ["p_pumpkins", 9.4, -13.2, 1.1], ["p_pumpkins", -13.4, 10.0, 4.0], ["p_stump_g", -4.6, 14.2, 0.5], ["p_stump_g", 12.8, 17.4, 2.0], ["p_tools", -11.6, -0.6, 1.4], ["p_fence", 16.4, 11.6, 0.8], ["p_fence", -20.6, 6.6, 1.6]]: place(q[0], at(Vector2(q[1], q[2])), q[3], 1.0, "-")
	for q: Vector2 in pois.dummy: c.call(q.x, q.y, 0.9)
	place("p_lamp", at(Vector2(18.6, -1.6)), 0.0, 1.05, "c"); lamp(at(Vector2(18.6, -1.6), 2.3), Color("ffb860"), 2.6, 9.5)
	for q: Vector2 in [pois.npc_bear, pois.npc_bayun, pois.npc_yaga, pois.npc_fox]: c.call(q.x, q.y, 1.0)

# ---------- Перекрёсток: мирная земля между местностями ----------
func _rest() -> void:
	var c := func(x: float, z: float, r: float) -> void: taken.append([Vector2(x, z), r])
	for q: Array in [["npc_fox", -11.5, 3.0], ["anvil", 11.5, 3.5], ["mena", 9.0, -8.0], ["lore", 0.0, -9.5], ["luck", -9.0, -9.0], ["spring", -12.5, 12.0], ["cage", 12.5, 12.5], ["campfire", 0.0, 4.0]]: pois[q[0]] = Vector2(q[1], q[2]); c.call(q[1], q[2], 1.3)
	for q: Array in [["h_izba_b", -19.0, -2.5, 1.0, 4.4], ["h_izba_a", 19.5, -3.0, 0.95, 4.8], ["p_mill", 21.0, 15.0, 1.0, 3.6], ["p_wagon", -17.0, 6.5, 1.0, 2.0], ["p_churok", -6.5, 22.0, 1.0, 1.0], ["p_churok", 6.5, 22.0, 1.0, 1.0], ["p_churok", -6.5, -21.0, 1.0, 1.0], ["p_churok", 6.5, -21.0, 1.0, 1.0]]: place(q[0], at(Vector2(q[1], q[2])), atan2(-float(q[1]), -float(q[2])) + PI, q[3], "t", q[4])
	place("p_campfire", at(pois.campfire), 0.0, 1.1, "-"); lamp(at(pois.campfire, 1.2), Color(look.fire_c), 5.0, 18.0, true); var fn := Vfx.fire_node(0.9); add_child(fn); fn.position = at(pois.campfire, 0.2)
	for i in 8: var a := i * TAU / 8.0 + 0.39; var p := Vector2.from_angle(a) * 15.5; place("p_lamp", at(p), a, 1.05, "c", 0.3); lamp(at(p, 2.3), Color(look.fire_c), 2.4, 10.0)
	for i in 5: var a := i * TAU / 5.0 + 0.3; var p := Vector2(pois.campfire) + Vector2.from_angle(a) * 2.6; place("p_stump_g", at(p), a * 3.0, 0.8, "c", 0.5)
