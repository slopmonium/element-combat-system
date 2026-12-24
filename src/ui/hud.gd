class_name Hud
extends CanvasLayer
## The interface's single way in. It takes what the widgets show and hands it to them, so
## that no other scene has to reach inside this one.

@export var battle: Battle
@export var team: Team
@export var reaction_log: ReactionLog
@export var devices: DeviceMonitor
@export var look: LookInput
@export var mouse: MouseInput
@export var player_input: PlayerInput
@export var graphics: GraphicsSettings
@export var volume: VolumeSettings
@export var attention: Attention
@export var scenes: SceneCamera

@export_group("Widgets")
@export var menu: SandboxMenu
@export var visibility: HudVisibility
@export var overhead: OverheadLayer
@export var floating_text: FloatingTextLayer
@export var compass: CompassWidget
@export var party: PartyPanel
@export var vitals: VitalsBar
@export var feed: ReactionFeed
@export var training: TrainingPanel
@export var action_bar: ActionBar
@export var look_area: LookArea
@export var graphics_page: GraphicsPage
@export var sound_page: SoundPage
@export var frame_rate: FrameRate
@export var use_prompt: UsePrompt
@export var words: WordsPanel
@export var quiet: QuietParts
## The wheel of ideologies, which means nothing to wild creatures.
@export var wheel: QuietParts
@export var curtain: SceneCurtain


## Entering the tree comes before the widgets' own _ready, where they start listening.
func _enter_tree() -> void:
	overhead.battle = battle
	floating_text.battle = battle
	party.team = team
	party.devices = devices
	vitals.team = team
	action_bar.team = team
	action_bar.devices = devices
	feed.log = reaction_log
	training.log = reaction_log
	training.devices = devices
	menu.team_page.team = team
	menu.team_page.devices = devices
	menu.page_keys.devices = devices
	look_area.look = look
	graphics_page.settings = graphics
	sound_page.volume = volume
	frame_rate.settings = graphics
	use_prompt.attention = attention
	use_prompt.devices = devices
	words.attention = attention
	quiet.watch.battle = battle
	wheel.watch.battle = battle
	curtain.scenes = scenes
	visibility.devices = devices
	visibility.mouse = mouse
	visibility.player_input = player_input


## In a place where ideologies matter, everything about them shows all the time.
func set_political(is_political: bool) -> void:
	quiet.always = is_political
	wheel.always = is_political


## Whether foes can be called up in this place.
func set_training(is_allowed: bool) -> void:
	training.visible = is_allowed


func _ready() -> void:
	compass.watch(battle.compass, battle.rules.tuning)
