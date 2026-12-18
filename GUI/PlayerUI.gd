extends CanvasLayer
class_name PlayerUI

"""
do later -
	let WeaponHeat panel blink a bit upon reaching 0 before clearing
	
	display weapon cooldown (CYCLING...) with vertical bar to left of auxiliary heat
	let the text for this also be vertical
"""

const MSG_IDLE: String = "OPTICAL FEED :: ACTIVE"
const MSG_FOCUSED: String = "OPTICAL FEED :: SCANNING"
const MSG_COMBAT: String = "ENGAGING"

const ENEMY_BAR_MIN: int = 300

const COMBATANT_TEXT_BUFFER: String = " :: "

const CORE_HEAT_PREFIX: String = "GUILLOTINE-07 TEMPERATURE:"
const CORE_HEAT_SUFFIX: String = "° C FROM PEAK"
const CORE_HEAT_SUFFX_MAX: String = "° C FROM PEAK [FULLY COOLED]"

const AUXILIARY_MAX_HEAT_PREFIX: String = "MAX: "
const AUXILIARY_MAX_HEAT_SUFFIX: String = "° C"
const AUXILIARY_MAX_HEAT_SUFFIX_WARN: String = "° C [!!!]"
const OVERHEAT_WARNING: String = "OVERHEATING"

const AUXILIARY_HEAT_SUFFIX: String = "° C"

const AUXILIARY_HEAT_HEADER: String = "AUXILIARY HEAT"

const HEAT_WARN_FACTOR: float = 0.65

const AUXILIARY_HEAT_BAR_Y: int = 420;
const CORE_HEAT_BAR_X_FACTOR: int = 2

const BATTLE_DELAY: float = 8.0
const DESTRUCTION_FLICKER: float = 1.4
const CRITICAL_FLICKER: float = 0.8

@onready var OpticalLabel: Label = $OpticalIndicator/MarginContainer/VBoxContainer/OpticalLabel
@onready var EnemyLabel: Label = $OpticalIndicator/MarginContainer/VBoxContainer/EnemyLabel
@onready var EnemyHealthBar: ColorRect = $OpticalIndicator/MarginContainer/VBoxContainer/EnemyHealthBar
@onready var DestructionLabel: Label = $OpticalIndicator/MarginContainer/VBoxContainer/DestructionLabel

@onready var CoreHeatPanel: Control = $CoreHeatPanel
@onready var CoreHeatHeader: Label = $CoreHeatPanel/MarginContainer/VBoxContainer/CoreHeatHeader
@onready var CoreHeatBar: ColorRect = $CoreHeatPanel/CoreHeatBar
@onready var CoreHeat: Label = $CoreHeatPanel/MarginContainer/VBoxContainer/CoreHeat

@onready var AuxiliaryHeatPanel: Control = $AuxiliaryHeatPanel
@onready var AuxiliaryMaxHeat: Label = $AuxiliaryHeatPanel/AuxiliaryHeatVisual/AuxiliaryHeatLimit/AuxiliaryMaxHeat
@onready var OverheatWarning: Label = $AuxiliaryHeatPanel/AuxiliaryHeatVisual/AuxiliaryHeatLimit/OverheatWarning
@onready var AuxiliaryHeatBar: ColorRect = $AuxiliaryHeatPanel/AuxiliaryHeatBar
@onready var AuxiliaryHeatHeader: Label = $AuxiliaryHeatPanel/MarginContainer/VBoxContainer/AuxiliaryHeatHeader
@onready var AuxiliaryHeat: Label = $AuxiliaryHeatPanel/MarginContainer/VBoxContainer/AuxiliaryHeat

@onready var CriticalPanel: Control = $CriticalPanel
@onready var CriticalLabel: Label = $CriticalPanel/MarginContainer/CriticalLabel

@onready var BattleDelay: Timer = $BattleDelay
@onready var DestroyFlicker: Timer = $DestroyFlicker
@onready var CriticalFlicker: Timer = $CriticalFlicker

@onready var AllClearLabel: Label = $AllClearLabel

var fully_cooled: bool = false
var in_combat: bool = false
var combatant: String
var current_player_ref: Player

func _ready() -> void:
	adjust_weapon_heat(0)
	initialize_battle_delay_timer()
	intialize_destroy_flicker()
	initialize_critical_flicker()
	
	OpticalLabel.set_text(MSG_IDLE)
	EnemyLabel.set_visible(false)
	EnemyHealthBar.set_visible(false)
	DestructionLabel.set_visible(false)
	CriticalPanel.set_visible(false)
	AllClearLabel.set_visible(false)
	
	CoreHeatHeader.set_text(CORE_HEAT_PREFIX)
	CoreHeat.set_text("%2.1f %s" % [Player.CORE_HEAT_INITIAL_MAX, CORE_HEAT_SUFFIX])
	CoreHeatBar.size.x = Player.CORE_HEAT_INITIAL_MAX * CORE_HEAT_BAR_X_FACTOR
	
	AuxiliaryMaxHeat.set_text("%s %s" % [AUXILIARY_MAX_HEAT_PREFIX, AUXILIARY_MAX_HEAT_SUFFIX])
	AuxiliaryHeatHeader.set_text(AUXILIARY_HEAT_HEADER)
	
	OverheatWarning.set_text(OVERHEAT_WARNING)
	OverheatWarning.set_visible(false)
	
	Events.weapon_heat_updated.connect(adjust_weapon_heat)
	Events.new_target_hit.connect(trigger_combat_behavior)
	Events.target_destroyed.connect(display_destruction_label)
	Events.enemy_uncalibrated.connect(trigger_critical_flicker)
	Events.all_clear.connect(func(): AllClearLabel.set_visible(true))
	Events.player_died.connect(func(): AllClearLabel.set_visible(false))

func _process(delta) -> void:
	display_weapon_heat()
	display_core_heat()
	display_optical_text()

func initialize_battle_delay_timer() -> void:
	BattleDelay.set_wait_time(BATTLE_DELAY)
	BattleDelay.set_one_shot(true)
	BattleDelay.timeout.connect(clear_combat_behavior)

func intialize_destroy_flicker() -> void:
	DestroyFlicker.set_wait_time(DESTRUCTION_FLICKER)
	DestroyFlicker.set_one_shot(true)
	DestroyFlicker.timeout.connect(DestructionLabel.hide)

func initialize_critical_flicker() -> void:
	CriticalFlicker.set_wait_time(CRITICAL_FLICKER)
	CriticalFlicker.set_one_shot(true)
	CriticalFlicker.timeout.connect(CriticalPanel.hide)

func set_current_player_ref(player: Player) -> void:
	current_player_ref = player

func display_weapon_heat() -> void:
	AuxiliaryHeatPanel.visible = !fully_cooled
	
	if current_player_ref:
		if current_player_ref.auxiliary_heat >= current_player_ref.auxiliary_heat_max:
			OverheatWarning.set_visible(true)
			AuxiliaryMaxHeat.set_text("%s %2.1f %s" % [AUXILIARY_MAX_HEAT_PREFIX, current_player_ref.auxiliary_heat_max, AUXILIARY_MAX_HEAT_SUFFIX_WARN])
		elif current_player_ref.auxiliary_heat >= current_player_ref.auxiliary_heat_max * HEAT_WARN_FACTOR:
			OverheatWarning.set_visible(false)
			AuxiliaryMaxHeat.set_text("%s %2.1f %s" % [AUXILIARY_MAX_HEAT_PREFIX, current_player_ref.auxiliary_heat_max, AUXILIARY_MAX_HEAT_SUFFIX_WARN])
		else:
			OverheatWarning.set_visible(false)
			AuxiliaryMaxHeat.set_text("%s %2.1f %s" % [AUXILIARY_MAX_HEAT_PREFIX, current_player_ref.auxiliary_heat_max, AUXILIARY_MAX_HEAT_SUFFIX])

func display_core_heat() -> void:
	if current_player_ref:
		
		if current_player_ref.core_heat == current_player_ref.core_heat_max:
			CoreHeat.set_text("%2.1f %s" % [current_player_ref.core_heat, CORE_HEAT_SUFFX_MAX])
		else:
			CoreHeat.set_text("%2.1f %s" % [current_player_ref.core_heat, CORE_HEAT_SUFFIX])
		
		CoreHeatBar.size.x = current_player_ref.core_heat * CORE_HEAT_BAR_X_FACTOR

func display_optical_text() -> void:
	if current_player_ref:
		
		if not in_combat:
			if current_player_ref.move_state == current_player_ref.MOVEMENT_STATES.FOCUS:
				OpticalLabel.set_text(MSG_FOCUSED)
			else:
				OpticalLabel.set_text(MSG_IDLE)
		else:
			OpticalLabel.set_text(MSG_COMBAT)

func adjust_weapon_heat(value: float) -> void:
	AuxiliaryHeatBar.size.y = value
	AuxiliaryHeatBar.position.y = AUXILIARY_HEAT_BAR_Y
	AuxiliaryHeat.set_text("%6.2f %s" % [value, AUXILIARY_HEAT_SUFFIX])
	
	fully_cooled = (value <= 0)

func trigger_combat_behavior(new_target: String, hp: float, max_hp: float) -> void:
	DestructionLabel.set_visible(false)
	DestroyFlicker.stop()
	
	in_combat = true
	combatant = new_target
	
	EnemyLabel.set_visible(true)
	EnemyHealthBar.set_visible(true)
	
	EnemyLabel.set_text("%s %s %6.2f" % [combatant, COMBATANT_TEXT_BUFFER, hp])
	EnemyHealthBar.size.x = ENEMY_BAR_MIN * (hp / max_hp)
	
	BattleDelay.start()

func clear_combat_behavior() -> void:
	in_combat = false
	combatant = ""
	
	EnemyLabel.set_visible(false)
	EnemyHealthBar.set_visible(false)
	
	EnemyLabel.set_text("%s %s %6.2f" % [combatant, COMBATANT_TEXT_BUFFER, 0])

func display_destruction_label() -> void:
	clear_combat_behavior()
	
	DestructionLabel.set_visible(true)
	DestroyFlicker.start()

func trigger_critical_flicker() -> void:
	CriticalPanel.set_visible(true)
	CriticalFlicker.start()
