extends MinigameBase

# Mario Party "Bumper Balls" style: Arena shrinks or outer perimeter is deadly
@onready var lava_zone: Area2D = $LavaWaterZone

const HIT_SFX_COOLDOWN: float = 0.25
var _hit_cooldowns: Dictionary = {}
var _active_contacts: Dictionary = {}

func _ready() -> void:
	minigame_title = "Bubble Sumo"
	minigame_instructions = "Knock others into the spicy boiling water! Keep moving!"
	round_time = 30.0
	super._ready()
	
	if lava_zone:
		lava_zone.body_entered.connect(_on_lava_entered)

	for child in get_children():
		if child is FishPlayer and child.slap_hitbox:
			child.slap_hitbox.body_entered.connect(_on_fish_slap_hit.bind(child))

func _physics_process(delta: float) -> void:
	for key in _hit_cooldowns.keys():
		_hit_cooldowns[key] = maxf(0.0, _hit_cooldowns[key] - delta)

	if not is_active:
		return

	var current_contacts: Dictionary = {}
	for child in get_children():
		if child is FishPlayer and not child.is_dead:
			for i in range(child.get_slide_collision_count()):
				var col: KinematicCollision2D = child.get_slide_collision(i)
				var other: Object = col.get_collider()
				if other is FishPlayer and other != child and not other.is_dead:
					var key: String = _pair_key(child.player_id, other.player_id)
					current_contacts[key] = true
					if not _active_contacts.has(key) and _hit_cooldowns.get(key, 0.0) <= 0.0:
						_play_hit_sfx(key)
	_active_contacts = current_contacts

func _on_fish_slap_hit(body: Node2D, attacker: FishPlayer) -> void:
	if not is_active:
		return
	if body is FishPlayer and body != attacker and not body.is_dead:
		var key: String = _pair_key(attacker.player_id, body.player_id)
		if _hit_cooldowns.get(key, 0.0) <= 0.0:
			_play_hit_sfx(key)

func _pair_key(id_a: int, id_b: int) -> String:
	return "%d_%d" % [mini(id_a, id_b), maxi(id_a, id_b)]

func _play_hit_sfx(pair_key: String) -> void:
	_hit_cooldowns[pair_key] = HIT_SFX_COOLDOWN
	if has_node("/root/AudioManager"):
		get_node("/root/AudioManager").play_hit_effect()

func _on_lava_entered(body: Node2D) -> void:
	if body is FishPlayer:
		body.die("Fell into boiling coral water!")
