extends CanvasLayer
class_name HUD

signal direct_order_requested(colonist: Colonist)
signal priority_preset_requested(preset_id: String)
const PRIORITY_JOB_ORDER := ["emergency", "gather", "haul", "build", "craft", "research", "defend"]
const DEFAULT_PRIORITY_HELP := "Click to cycle 1 -> 2 -> 3 -> -."
const DEFAULT_PRESET_HELP := "Apply a colony labor preset."
const DEFAULT_RESEARCH_HELP := "Spend Data on run boosts."
const DEFAULT_UPGRADE_HELP := "Spend archive points on permanent run-start bonuses."
const DEFAULT_PAUSE_HELP := "Pause the run, restart, or quit."
const DEFAULT_BUILD_PALETTE_HELP := "Queue shelter, campfire, and stockpile without relying on hotkeys."
const MENU_NONE := ""
const MENU_OVERVIEW := "overview"
const MENU_LABOR := "labor"
const MENU_INSPECT := "inspect"
const MENU_DEBUG := "debug"

const ALERT_COLOR_STABLE := Color(0.58, 0.74, 0.62, 1.0)
const ALERT_COLOR_WARNING := Color(0.90, 0.76, 0.42, 1.0)
const ALERT_COLOR_DANGER := Color(0.88, 0.44, 0.38, 1.0)
const DIRECT_ORDER_IDLE_COLOR := Color(0.82, 0.86, 0.88, 1.0)
const DIRECT_ORDER_ACTIVE_COLOR := Color(0.94, 0.88, 0.62, 1.0)
const PRIORITY_COLOR_DISABLED := Color(0.44, 0.50, 0.54, 1.0)
const PRIORITY_COLOR_LOWEST := Color(0.58, 0.74, 0.62, 1.0)
const PRIORITY_COLOR_MEDIUM := Color(0.90, 0.76, 0.42, 1.0)
const PRIORITY_COLOR_HIGHEST := Color(0.88, 0.44, 0.38, 1.0)
const THREAT_WARNING_COLOR := Color(0.60, 0.46, 0.24, 0.0)
const THREAT_ACTIVE_COLOR := Color(0.66, 0.42, 0.26, 0.0)
const ROSTER_CARD_TASK_COLOR := Color(0.82, 0.86, 0.82, 0.95)
const ROSTER_CARD_META_COLOR := Color(0.54, 0.62, 0.66, 0.90)
const ROSTER_CARD_WARNING_SAFE_COLOR := Color(0.58, 0.74, 0.62, 1.0)
const ROSTER_CARD_WARNING_ALERT_COLOR := Color(0.90, 0.76, 0.42, 1.0)
const ROSTER_CARD_WARNING_CRITICAL_COLOR := Color(0.88, 0.44, 0.38, 1.0)
const ROSTER_CARD_BG_STABLE := Color(0.075, 0.098, 0.122, 0.90)
const ROSTER_CARD_BG_WARNING := Color(0.12, 0.10, 0.07, 0.92)
const ROSTER_CARD_BG_CRITICAL := Color(0.14, 0.08, 0.07, 0.94)
const ROSTER_CARD_BG_ORDER := Color(0.12, 0.11, 0.07, 0.92)
const ROSTER_CARD_BORDER_STABLE := Color(0.18, 0.24, 0.28, 0.6)
const ROSTER_CARD_BORDER_WARNING := Color(0.64, 0.52, 0.28, 0.7)
const ROSTER_CARD_BORDER_CRITICAL := Color(0.72, 0.36, 0.30, 0.8)
const ROSTER_CARD_BORDER_ORDER := Color(0.78, 0.72, 0.44, 0.8)
const INSPECTOR_ICON_TIMER := preload("res://assets/ui/icons/timer.svg")
const INSPECTOR_ICON_ALERT := preload("res://assets/ui/icons/alert.svg")
const INSPECTOR_ICON_TASK := preload("res://assets/ui/icons/task.svg")
const INSPECTOR_ICON_FOOD := preload("res://assets/ui/icons/food.svg")
const INSPECTOR_ICON_WOOD := preload("res://assets/ui/icons/wood.svg")
const INSPECTOR_ICON_SCRAP := preload("res://assets/ui/icons/scrap.svg")
const INSPECTOR_ICON_ARCHIVE := preload("res://assets/ui/icons/archive.svg")
const INSPECTOR_ICON_ORDER := preload("res://assets/ui/icons/order.svg")
const RESOURCE_COLOR_DIM := Color(0.40, 0.46, 0.50, 0.70)
const RESOURCE_COLOR_FOOD_OK := Color(0.68, 0.82, 0.52, 1.0)
const RESOURCE_COLOR_FOOD_WARN := Color(0.90, 0.76, 0.42, 1.0)
const RESOURCE_COLOR_FOOD_DANGER := Color(0.88, 0.44, 0.38, 1.0)
const RESOURCE_COLOR_MEALS := Color(0.88, 0.72, 0.50, 1.0)
const RESOURCE_COLOR_DATA := Color(0.52, 0.76, 0.82, 1.0)
const RESOURCE_COLOR_WOOD := Color(0.78, 0.70, 0.50, 1.0)
const RESOURCE_COLOR_SCRAP := Color(0.68, 0.74, 0.78, 1.0)
const RESOURCE_COLOR_ARCHIVE := Color(0.86, 0.80, 0.56, 1.0)
const ROSTER_NEED_COLORS := {
	"hunger": Color(0.82, 0.68, 0.36, 1.0),
	"rest": Color(0.52, 0.68, 0.82, 1.0),
	"safety": Color(0.52, 0.72, 0.56, 1.0),
	"morale": Color(0.76, 0.52, 0.62, 1.0),
}
const ACTION_ICON_BY_LABEL := {
	"Assign Order": INSPECTOR_ICON_ORDER,
	"Clear Order": INSPECTOR_ICON_ORDER,
	"Designate": INSPECTOR_ICON_TASK,
	"Cook": INSPECTOR_ICON_FOOD,
	"Charge": INSPECTOR_ICON_ARCHIVE,
	"Repaint [Z]": INSPECTOR_ICON_TASK,
	"Stop Paint": INSPECTOR_ICON_TASK,
	"Cancel Build": INSPECTOR_ICON_TASK,
}

var colonist_lines: Array[String] = []
var colonist_refs: Array[Colonist] = []
var roster_entries: Dictionary = {}
var roster_card_styles: Dictionary = {}
var directive_line: String = ""
var action_line: String = ""
var selection_line: String = ""
var milestone_line: String = "Gather materials for the Archive Beacon."
var research_help_line: String = DEFAULT_RESEARCH_HELP
var preset_help_line: String = DEFAULT_PRESET_HELP
var priority_help_line: String = DEFAULT_PRIORITY_HELP
var build_palette_help_line: String = DEFAULT_BUILD_PALETTE_HELP
var camera_help_line: String = "WASD or arrows pan. Wheel zooms. Middle drag pans. F11, Alt+Enter, or Screen [5] fullscreen. F5 saves. F9 loads."
var direct_order_help_line: String = "Pick a colonist, then click a node."
var default_direct_order_help_line: String = "Pick a colonist, then click a node."
var zone_help_line: String = "Set work scope: all map or zone only."
var priority_buttons: Dictionary = {}
var direct_order_buttons: Dictionary = {}
var research_buttons: Dictionary = {}
var zone_buttons: Dictionary = {}
var upgrade_buttons: Dictionary = {}
var direct_order_colonist_name: String = ""
var direct_order_armed: bool = false
var run_result_title: String = ""
var run_result_body: String = ""
var upgrade_help_line: String = DEFAULT_UPGRADE_HELP
var pause_help_line: String = DEFAULT_PAUSE_HELP
var is_run_result_visible: bool = false
var active_menu: String = MENU_NONE
var is_pause_menu_visible: bool = false
var screen_fill_enabled: bool = false
var restore_window_mode: int = Window.MODE_WINDOWED
var restore_window_borderless: bool = false
var restore_window_position: Vector2i = Vector2i.ZERO
var restore_window_size: Vector2i = Vector2i.ZERO
var world_controller: WorldController = null

@onready var run_label: Label = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/RunRow/RunLabel as Label
@onready var task_label: Label = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/TaskRow/TaskLabel as Label
@onready var threat_icon: TextureRect = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/ThreatRow/ThreatIcon as TextureRect
@onready var threat_label: Label = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/ThreatRow/ThreatLabel as Label
@onready var alert_label: Label = $TopBar/TopMargin/TopRow/AlertPanel/AlertMargin/AlertStack/AlertLabel as Label
@onready var alert_icon: TextureRect = $TopBar/TopMargin/TopRow/AlertPanel/AlertMargin/AlertStack/AlertHeaderRow/AlertIcon as TextureRect
@onready var threat_overlay: ColorRect = $ThreatOverlay as ColorRect
@onready var food_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/FoodRow/FoodIcon as TextureRect
@onready var food_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/FoodRow/FoodValueLabel as Label
@onready var meals_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/MealsRow/MealsIcon as TextureRect
@onready var meals_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/MealsRow/MealsValueLabel as Label
@onready var data_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/DataRow/DataIcon as TextureRect
@onready var data_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/DataRow/DataValueLabel as Label
@onready var wood_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/WoodRow/WoodIcon as TextureRect
@onready var wood_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/WoodRow/WoodValueLabel as Label
@onready var scrap_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/ScrapRow/ScrapIcon as TextureRect
@onready var scrap_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/ScrapRow/ScrapValueLabel as Label
@onready var archive_icon: TextureRect = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/ArchiveRow/ArchiveIcon as TextureRect
@onready var archive_value_label: Label = $TopBar/TopMargin/TopRow/ResourcePanel/ResourceMargin/ResourceRow/ArchiveRow/ArchiveValueLabel as Label
@onready var overview_button: Button = $TopBar/TopMargin/TopRow/MenuPanel/MenuMargin/MenuStack/MenuButtons/TopRowButtons/OverviewButton as Button
@onready var labor_button: Button = $TopBar/TopMargin/TopRow/MenuPanel/MenuMargin/MenuStack/MenuButtons/TopRowButtons/LaborButton as Button
@onready var inspect_button: Button = $TopBar/TopMargin/TopRow/MenuPanel/MenuMargin/MenuStack/MenuButtons/TopRowButtons/InspectButton as Button
@onready var debug_button: Button = $TopBar/TopMargin/TopRow/MenuPanel/MenuMargin/MenuStack/MenuButtons/TopRowButtons/DebugButton as Button
@onready var screen_button: Button = $TopBar/TopMargin/TopRow/MenuPanel/MenuMargin/MenuStack/MenuButtons/TopRowButtons/ScreenButton as Button
@onready var run_icon: TextureRect = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/RunRow/RunIcon as TextureRect
@onready var task_icon: TextureRect = $TopBar/TopMargin/TopRow/StatusPanel/StatusMargin/StatusStack/TaskRow/TaskIcon as TextureRect
@onready var build_palette_title_icon: TextureRect = $BuildPalette/PaletteMargin/PaletteStack/HeaderRow/TitleIcon as TextureRect
@onready var build_palette_help_label: Label = $BuildPalette/PaletteMargin/PaletteStack/HelpLabel as Label
@onready var shelter_button: Button = $BuildPalette/PaletteMargin/PaletteStack/BuildButtons/ShelterButton as Button
@onready var campfire_button: Button = $BuildPalette/PaletteMargin/PaletteStack/BuildButtons/CampfireButton as Button
@onready var stockpile_button: Button = $BuildPalette/PaletteMargin/PaletteStack/BuildButtons/StockpileButton as Button
@onready var beacon_button: Button = $BuildPalette/PaletteMargin/PaletteStack/BuildButtons/BeaconButton as Button
@onready var roster_title_icon: TextureRect = $RosterPanel/RosterMargin/RosterStack/HeaderRow/TitleIcon as TextureRect
@onready var roster_entries_container: VBoxContainer = $RosterPanel/RosterMargin/RosterStack/RosterScroll/RosterEntries as VBoxContainer
@onready var roster_empty_label: Label = $RosterPanel/RosterMargin/RosterStack/RosterScroll/RosterEntries/EmptyLabel as Label
@onready var bottom_inspector_title_icon: TextureRect = $BottomInspector/InspectorMargin/InspectorStack/HeaderRow/TitleIcon as TextureRect
@onready var bottom_inspector_title_label: Label = $BottomInspector/InspectorMargin/InspectorStack/HeaderRow/TitleLabel as Label
@onready var bottom_inspector_action_button: Button = $BottomInspector/InspectorMargin/InspectorStack/HeaderRow/PrimaryActionButton as Button
@onready var bottom_inspector_status_label: Label = $BottomInspector/InspectorMargin/InspectorStack/StatusLabel as Label
@onready var bottom_inspector_hint_label: Label = $BottomInspector/InspectorMargin/InspectorStack/HintLabel as Label
@onready var bottom_inspector_action_label: Label = $BottomInspector/InspectorMargin/InspectorStack/ActionLabel as Label
@onready var overview_popup: PanelContainer = $OverviewPopup as PanelContainer
@onready var labor_popup: PanelContainer = $LaborPopup as PanelContainer
@onready var inspect_popup: PanelContainer = $InspectPopup as PanelContainer
@onready var debug_popup: PanelContainer = $DebugPopup as PanelContainer
@onready var overview_close_button: Button = $OverviewPopup/PanelMargin/OverviewStack/HeaderRow/CloseButton as Button
@onready var labor_close_button: Button = $LaborPopup/PanelMargin/LaborStack/HeaderRow/CloseButton as Button
@onready var inspect_close_button: Button = $InspectPopup/PanelMargin/InspectStack/HeaderRow/CloseButton as Button
@onready var debug_close_button: Button = $DebugPopup/PanelMargin/DebugStack/HeaderRow/CloseButton as Button
@onready var directive_label: Label = $InspectPopup/PanelMargin/InspectStack/InspectorPanel/InspectorMargin/InspectorStack/DirectiveLabel as Label
@onready var action_label: Label = $InspectPopup/PanelMargin/InspectStack/InspectorPanel/InspectorMargin/InspectorStack/ActionLabel as Label
@onready var selection_label: Label = $InspectPopup/PanelMargin/InspectStack/InspectorPanel/InspectorMargin/InspectorStack/SelectionLabel as Label
@onready var milestone_label: Label = $OverviewPopup/PanelMargin/OverviewStack/ObjectivePanel/ObjectiveMargin/ObjectiveStack/MilestoneLabel as Label
@onready var phase_objective_label: Label = $OverviewPopup/PanelMargin/OverviewStack/ObjectivePanel/ObjectiveMargin/ObjectiveStack/PhaseObjectiveLabel as Label
@onready var camera_help_label: Label = $InspectPopup/PanelMargin/InspectStack/HintPanel/HintMargin/HintStack/CameraHelpLabel as Label
@onready var colonist_label: Label = $OverviewPopup/PanelMargin/OverviewStack/RosterPanel/RosterMargin/RosterStack/ColonistLabel as Label
@onready var debug_task_list_label: Label = $DebugPopup/PanelMargin/DebugStack/TaskPanel/TaskMargin/TaskStack/TaskScroll/TaskListLabel as Label
@onready var debug_colonist_label: Label = $DebugPopup/PanelMargin/DebugStack/ColonistPanel/ColonistMargin/ColonistStack/ColonistDebugLabel as Label
@onready var direct_order_help_label: Label = $OverviewPopup/PanelMargin/OverviewStack/OrderPanel/OrderMargin/OrderStack/DirectOrderHelpLabel as Label
@onready var direct_order_buttons_container: VBoxContainer = $OverviewPopup/PanelMargin/OverviewStack/OrderPanel/OrderMargin/OrderStack/DirectOrderButtons as VBoxContainer
@onready var research_help_label: Label = $OverviewPopup/PanelMargin/OverviewStack/ResearchPanel/ResearchMargin/ResearchStack/ResearchHelpLabel as Label
@onready var research_buttons_container: VBoxContainer = $OverviewPopup/PanelMargin/OverviewStack/ResearchPanel/ResearchMargin/ResearchStack/ResearchButtons as VBoxContainer
@onready var preset_help_label: Label = $LaborPopup/PanelMargin/LaborStack/PresetPanel/PresetMargin/PresetStack/PresetHelpLabel as Label
@onready var starter_roles_button: Button = $LaborPopup/PanelMargin/LaborStack/PresetPanel/PresetMargin/PresetStack/PresetButtons/StarterRolesButton as Button
@onready var salvage_push_button: Button = $LaborPopup/PanelMargin/LaborStack/PresetPanel/PresetMargin/PresetStack/PresetButtons/SalvagePushButton as Button
@onready var crisis_focus_button: Button = $LaborPopup/PanelMargin/LaborStack/PresetPanel/PresetMargin/PresetStack/PresetButtons/CrisisFocusButton as Button
@onready var priority_help_label: Label = $LaborPopup/PanelMargin/LaborStack/PriorityPanel/PriorityMargin/PriorityStack/PriorityHelpLabel as Label
@onready var priority_grid: GridContainer = $LaborPopup/PanelMargin/LaborStack/PriorityPanel/PriorityMargin/PriorityStack/PriorityScroll/PriorityGrid as GridContainer
@onready var zone_help_label: Label = $LaborPopup/PanelMargin/LaborStack/ZonePanel/ZoneMargin/ZoneStack/ZoneHelpLabel as Label
@onready var zone_buttons_container: VBoxContainer = $LaborPopup/PanelMargin/LaborStack/ZonePanel/ZoneMargin/ZoneStack/ZoneButtons as VBoxContainer
@onready var result_overlay: PanelContainer = $ResultOverlay as PanelContainer
@onready var result_title_label: Label = $ResultOverlay/ResultMargin/ResultStack/ResultHeader/ResultTitle as Label
@onready var result_body_label: Label = $ResultOverlay/ResultMargin/ResultStack/ResultBody as Label
@onready var result_upgrade_label: Label = $ResultOverlay/ResultMargin/ResultStack/UpgradeLabel as Label
@onready var result_upgrade_buttons_container: VBoxContainer = $ResultOverlay/ResultMargin/ResultStack/UpgradeButtons as VBoxContainer
@onready var pause_overlay: PanelContainer = $PauseOverlay as PanelContainer
@onready var pause_help_label: Label = $PauseOverlay/PauseMargin/PauseStack/PauseHelpLabel as Label
@onready var resume_button: Button = $PauseOverlay/PauseMargin/PauseStack/PauseButtons/ResumeButton as Button
@onready var restart_button: Button = $PauseOverlay/PauseMargin/PauseStack/PauseButtons/RestartButton as Button
@onready var quit_button: Button = $PauseOverlay/PauseMargin/PauseStack/PauseButtons/QuitButton as Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not EventBus.run_completed.is_connected(_on_run_completed):
		EventBus.run_completed.connect(_on_run_completed)
	if not EventBus.run_failed.is_connected(_on_run_failed):
		EventBus.run_failed.connect(_on_run_failed)
	if not EventBus.run_started.is_connected(_on_run_started):
		EventBus.run_started.connect(_on_run_started)
	overview_button.pressed.connect(_on_menu_button_pressed.bind(MENU_OVERVIEW))
	labor_button.pressed.connect(_on_menu_button_pressed.bind(MENU_LABOR))
	inspect_button.pressed.connect(_on_menu_button_pressed.bind(MENU_INSPECT))
	debug_button.pressed.connect(_on_menu_button_pressed.bind(MENU_DEBUG))
	screen_button.pressed.connect(_on_screen_button_pressed)
	shelter_button.pressed.connect(_on_build_palette_button_pressed.bind("shelter"))
	campfire_button.pressed.connect(_on_build_palette_button_pressed.bind("campfire"))
	stockpile_button.pressed.connect(_on_build_palette_button_pressed.bind("stockpile"))
	beacon_button.pressed.connect(_on_beacon_palette_button_pressed)
	bottom_inspector_action_button.pressed.connect(_on_bottom_inspector_action_button_pressed)
	overview_close_button.pressed.connect(_close_active_menu)
	labor_close_button.pressed.connect(_close_active_menu)
	inspect_close_button.pressed.connect(_close_active_menu)
	debug_close_button.pressed.connect(_close_active_menu)
	starter_roles_button.pressed.connect(_on_priority_preset_button_pressed.bind("starter_roles"))
	salvage_push_button.pressed.connect(_on_priority_preset_button_pressed.bind("salvage_push"))
	crisis_focus_button.pressed.connect(_on_priority_preset_button_pressed.bind("crisis_focus"))
	resume_button.pressed.connect(_on_resume_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	_rebuild_direct_order_buttons()
	_rebuild_research_buttons()
	_rebuild_priority_grid()
	_rebuild_zone_buttons()
	_rebuild_upgrade_buttons()
	_refresh_menu_state()
	_refresh_run_result_overlay()
	_refresh_pause_overlay()
	_refresh_build_palette()
	_rebuild_roster_entries()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and _is_screen_toggle_event(event as InputEventKey):
		_toggle_screen_mode()
		get_viewport().set_input_as_handled()
		return

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	if _is_modal_overlay_visible():
		if event.keycode == KEY_ESCAPE and is_pause_menu_visible and not is_run_result_visible:
			_set_pause_menu_visible(false)
			get_viewport().set_input_as_handled()
		return

	match event.keycode:
		KEY_1:
			_toggle_menu(MENU_OVERVIEW)
			get_viewport().set_input_as_handled()
		KEY_2:
			_toggle_menu(MENU_LABOR)
			get_viewport().set_input_as_handled()
		KEY_3:
			_toggle_menu(MENU_INSPECT)
			get_viewport().set_input_as_handled()
		KEY_4:
			_toggle_menu(MENU_DEBUG)
			get_viewport().set_input_as_handled()
		KEY_5:
			_toggle_screen_mode()
			get_viewport().set_input_as_handled()
		KEY_ESCAPE:
			if active_menu != MENU_NONE:
				_close_active_menu()
				get_viewport().set_input_as_handled()
			else:
				_toggle_pause_menu()
				get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	run_label.text = "%s  %s" % [_format_time(RunDirector.elapsed_seconds), RunDirector.current_phase.capitalize()]
	food_value_label.text = "%d" % GameState.get_resource(GameState.RESOURCE_FOOD)
	meals_value_label.text = "%d" % GameState.get_resource(GameState.RESOURCE_MEALS)
	data_value_label.text = "%d" % GameState.get_resource(GameState.RESOURCE_DATA)
	wood_value_label.text = "%d" % GameState.get_resource("wood")
	scrap_value_label.text = "%d" % GameState.get_resource("scrap")
	archive_value_label.text = "%d" % GameState.archive_points
	_refresh_resource_visuals()
	task_label.text = "%d" % TaskManager.get_open_task_count()
	if run_icon != null:
		run_icon.texture = _get_run_icon_texture()
	if task_icon != null:
		task_icon.texture = _get_task_icon_texture()
	threat_label.text = RunDirector.get_threat_status_text().capitalize()
	alert_label.text = RunDirector.alert_text
	directive_label.text = _format_context_line("Directive", directive_line, "Click a node to assign work.")
	_refresh_inspect_action_feedback(action_line)
	selection_label.text = _format_context_line("Selection", selection_line, "Nothing selected.")
	milestone_label.text = milestone_line
	phase_objective_label.text = RunDirector.get_phase_objective_text()
	camera_help_label.text = camera_help_line
	colonist_label.text = _build_overview_roster_text()
	debug_colonist_label.text = _build_debug_colonist_text()
	debug_task_list_label.text = _build_task_debug_text()
	direct_order_help_label.text = direct_order_help_line
	research_help_label.text = research_help_line
	preset_help_label.text = preset_help_line
	priority_help_label.text = priority_help_line
	zone_help_label.text = zone_help_line
	pause_help_label.text = pause_help_line
	_refresh_bottom_inspector()
	_refresh_research_buttons()
	_refresh_alert_visuals()
	_refresh_threat_overlay()
	_refresh_build_palette()
	_refresh_roster_entries()

func _on_menu_button_pressed(menu_name: String) -> void:
	if _is_modal_overlay_visible():
		return
	_toggle_menu(menu_name)

func _toggle_menu(menu_name: String) -> void:
	if active_menu == menu_name:
		active_menu = MENU_NONE
	else:
		active_menu = menu_name
	_refresh_menu_state()

func _close_active_menu() -> void:
	active_menu = MENU_NONE
	_refresh_menu_state()

func _refresh_menu_state() -> void:
	if overview_popup != null:
		overview_popup.visible = active_menu == MENU_OVERVIEW
	if labor_popup != null:
		labor_popup.visible = active_menu == MENU_LABOR
	if inspect_popup != null:
		inspect_popup.visible = active_menu == MENU_INSPECT
	if debug_popup != null:
		debug_popup.visible = active_menu == MENU_DEBUG

	_refresh_menu_button(overview_button, MENU_OVERVIEW, "1")
	_refresh_menu_button(labor_button, MENU_LABOR, "2")
	_refresh_menu_button(inspect_button, MENU_INSPECT, "3")
	_refresh_menu_button(debug_button, MENU_DEBUG, "4")
	_refresh_screen_button()

func _toggle_pause_menu() -> void:
	if is_pause_menu_visible:
		_set_pause_menu_visible(false)
		return
	_set_pause_menu_visible(true)

func _set_pause_menu_visible(visible: bool) -> void:
	is_pause_menu_visible = visible
	get_tree().paused = visible
	if visible:
		_close_active_menu_if_needed()
		pause_help_line = DEFAULT_PAUSE_HELP
	_refresh_menu_state()
	_refresh_pause_overlay()

func _refresh_pause_overlay() -> void:
	if pause_overlay == null:
		return
	pause_overlay.visible = is_pause_menu_visible

func _is_modal_overlay_visible() -> bool:
	return is_pause_menu_visible or is_run_result_visible

func _on_resume_button_pressed() -> void:
	_set_pause_menu_visible(false)

func _on_restart_button_pressed() -> void:
	_set_pause_menu_visible(false)
	RunDirector.start_run()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _refresh_menu_button(button: Button, menu_name: String, label_text: String) -> void:
	if button == null:
		return

	button.text = label_text
	if active_menu == menu_name:
		_set_button_font_color(button, DIRECT_ORDER_ACTIVE_COLOR)
	else:
		_set_button_font_color(button, DIRECT_ORDER_IDLE_COLOR)

func _refresh_screen_button() -> void:
	if screen_button == null:
		return

	screen_button.text = "5"
	if _is_screen_fill_enabled():
		_set_button_font_color(screen_button, DIRECT_ORDER_ACTIVE_COLOR)
	else:
		_set_button_font_color(screen_button, DIRECT_ORDER_IDLE_COLOR)

func _refresh_build_palette() -> void:
	if build_palette_help_label == null:
		return

	_sanitize_build_palette_help_line()
	build_palette_help_label.text = build_palette_help_line
	build_palette_help_label.visible = build_palette_help_line != DEFAULT_BUILD_PALETTE_HELP
	if build_palette_title_icon != null:
		build_palette_title_icon.texture = _get_build_palette_header_icon()
	_refresh_build_palette_button(
		shelter_button,
		world_controller.get_build_palette_button_text("shelter") if world_controller != null else "Shelter [B]",
		world_controller.get_build_palette_button_tooltip("shelter") if world_controller != null else "",
		world_controller.is_build_mode_active_for("shelter") if world_controller != null else false,
		RunDirector.is_run_active
	)
	_refresh_build_palette_button(
		campfire_button,
		world_controller.get_build_palette_button_text("campfire") if world_controller != null else "Campfire [C]",
		world_controller.get_build_palette_button_tooltip("campfire") if world_controller != null else "",
		world_controller.is_build_mode_active_for("campfire") if world_controller != null else false,
		RunDirector.is_run_active
	)
	_refresh_build_palette_button(
		stockpile_button,
		world_controller.get_build_palette_button_text("stockpile") if world_controller != null else "Stockpile [V]",
		world_controller.get_build_palette_button_tooltip("stockpile") if world_controller != null else "",
		world_controller.is_build_mode_active_for("stockpile") if world_controller != null else false,
		RunDirector.is_run_active
	)

	if beacon_button == null:
		return

	var beacon_visible := world_controller != null and world_controller.is_archive_beacon_palette_visible()
	beacon_button.visible = beacon_visible
	if not beacon_visible:
		return

	var beacon_state := world_controller.get_archive_beacon_palette_state()
	beacon_button.text = world_controller.get_archive_beacon_palette_text()
	beacon_button.tooltip_text = "Select or charge the Archive Beacon when the storm gate allows it."
	beacon_button.disabled = not world_controller.is_archive_beacon_palette_enabled()
	match beacon_state:
		"ready":
			_set_button_font_color(beacon_button, PRIORITY_COLOR_MEDIUM)
		"charging", "online":
			_set_button_font_color(beacon_button, DIRECT_ORDER_ACTIVE_COLOR)
		"blocked":
			_set_button_font_color(beacon_button, PRIORITY_COLOR_DISABLED)
		_:
			_set_button_font_color(beacon_button, DIRECT_ORDER_IDLE_COLOR)

func _refresh_bottom_inspector() -> void:
	if bottom_inspector_title_label == null:
		return

	if world_controller == null:
		if bottom_inspector_title_icon != null:
			bottom_inspector_title_icon.texture = INSPECTOR_ICON_TASK
		bottom_inspector_title_label.text = "Inspector"
		bottom_inspector_status_label.text = "Awaiting world feed."
		bottom_inspector_hint_label.text = "Select something in the world."
		_refresh_bottom_inspector_action_feedback("")
		_hide_bottom_inspector_action_button()
		return

	var inspector_title := world_controller.get_inspector_title_text()
	var inspector_status := world_controller.get_inspector_status_text()
	var inspector_hint := world_controller.get_inspector_hint_text()
	bottom_inspector_title_label.text = inspector_title
	bottom_inspector_status_label.text = inspector_status
	bottom_inspector_hint_label.text = inspector_hint
	_refresh_bottom_inspector_action_feedback(action_line)

	var action_label_text := world_controller.get_inspector_primary_action_label()
	if bottom_inspector_title_icon != null:
		bottom_inspector_title_icon.texture = _get_bottom_inspector_header_icon(
			inspector_title,
			inspector_status,
			inspector_hint,
			action_label_text
		)
	var has_action := not action_label_text.is_empty()
	if not has_action:
		_hide_bottom_inspector_action_button()
		return

	bottom_inspector_action_button.visible = true
	bottom_inspector_action_button.text = action_label_text
	bottom_inspector_action_button.icon = _get_bottom_inspector_action_icon(action_label_text)
	bottom_inspector_action_button.disabled = _is_modal_overlay_visible()
	if bottom_inspector_action_button.disabled:
		_set_button_font_color(bottom_inspector_action_button, PRIORITY_COLOR_DISABLED)
	else:
		_set_button_font_color(bottom_inspector_action_button, DIRECT_ORDER_IDLE_COLOR)

func _hide_bottom_inspector_action_button() -> void:
	if bottom_inspector_action_button == null:
		return
	bottom_inspector_action_button.visible = false
	bottom_inspector_action_button.icon = null
	bottom_inspector_action_button.disabled = false

func _get_bottom_inspector_action_icon(action_label_text: String) -> Texture2D:
	if ACTION_ICON_BY_LABEL.has(action_label_text):
		return ACTION_ICON_BY_LABEL[action_label_text] as Texture2D
	return null

func _get_bottom_inspector_header_icon(
	inspector_title: String,
	inspector_status: String,
	inspector_hint: String,
	action_label_text: String
) -> Texture2D:
	var action_icon := _get_bottom_inspector_action_icon(action_label_text)
	if action_icon != null:
		return action_icon

	var inspector_context := "%s %s %s" % [inspector_title, inspector_status, inspector_hint]
	var normalized_context := inspector_context.to_lower()
	if "archive beacon" in normalized_context or "survey beacon" in normalized_context or "signal cache" in normalized_context or "data" in normalized_context:
		return INSPECTOR_ICON_ARCHIVE
	if "stockpile" in normalized_context or "haul" in normalized_context or "scrap" in normalized_context or "wreckage" in normalized_context or "supply crate" in normalized_context:
		return INSPECTOR_ICON_SCRAP
	if "tree" in normalized_context or "timber" in normalized_context or "wood" in normalized_context:
		return INSPECTOR_ICON_WOOD
	if "berry" in normalized_context or "campfire" in normalized_context or "food" in normalized_context or "meal" in normalized_context:
		return INSPECTOR_ICON_FOOD
	if "direct order" in normalized_context:
		return INSPECTOR_ICON_ORDER
	return INSPECTOR_ICON_TASK

func _refresh_bottom_inspector_action_feedback(value: String) -> void:
	if bottom_inspector_action_label == null:
		return

	var cleaned_value := value.strip_edges()
	bottom_inspector_action_label.visible = not cleaned_value.is_empty()
	if not bottom_inspector_action_label.visible:
		bottom_inspector_action_label.text = ""
		return

	bottom_inspector_action_label.text = _format_context_line("Action", cleaned_value, "")

func _refresh_inspect_action_feedback(value: String) -> void:
	if action_label == null:
		return

	var cleaned_value := value.strip_edges()
	action_label.visible = not cleaned_value.is_empty()
	if not action_label.visible:
		action_label.text = ""
		return

	action_label.text = _format_context_line("Action", cleaned_value, "")

func _refresh_build_palette_button(
	button: Button,
	label_text: String,
	tooltip_text: String,
	is_active: bool,
	is_enabled: bool
) -> void:
	if button == null:
		return

	button.text = label_text
	button.tooltip_text = tooltip_text
	button.disabled = not is_enabled
	if not is_enabled:
		_set_button_font_color(button, PRIORITY_COLOR_DISABLED)
	elif is_active:
		_set_button_font_color(button, DIRECT_ORDER_ACTIVE_COLOR)
	else:
		_set_button_font_color(button, DIRECT_ORDER_IDLE_COLOR)

func _on_screen_button_pressed() -> void:
	if _is_modal_overlay_visible():
		return
	_toggle_screen_mode()

func _on_build_palette_button_pressed(building_type: String) -> void:
	if _is_modal_overlay_visible() or world_controller == null:
		return

	world_controller.request_build_mode(building_type)
	build_palette_help_line = _get_build_palette_help_feedback(building_type)
	_refresh_build_palette()

func _on_beacon_palette_button_pressed() -> void:
	if _is_modal_overlay_visible() or world_controller == null:
		return

	world_controller.request_archive_beacon_action()
	build_palette_help_line = _get_beacon_palette_help_feedback()
	_refresh_build_palette()

func _on_bottom_inspector_action_button_pressed() -> void:
	if _is_modal_overlay_visible() or world_controller == null:
		return

	world_controller.request_inspector_primary_action()
	_refresh_build_palette()
	_refresh_bottom_inspector()

func _get_build_palette_help_feedback(building_type: String) -> String:
	if world_controller == null:
		return DEFAULT_BUILD_PALETTE_HELP
	if world_controller.is_build_mode_active_for(building_type):
		return "Build mode -> %s." % building_type.capitalize()
	return "Build palette ready. Select a structure or place one on the map."

func _get_beacon_palette_help_feedback() -> String:
	if world_controller == null:
		return DEFAULT_BUILD_PALETTE_HELP
	if world_controller.get_archive_beacon_palette_state() == "charging":
		return "Archive Beacon charging."
	return "Select or charge the Archive Beacon when the storm gate allows it."

func _sanitize_build_palette_help_line() -> void:
	if world_controller == null:
		build_palette_help_line = DEFAULT_BUILD_PALETTE_HELP
		return

	var active_build_mode := _get_active_build_palette_help_line()
	if active_build_mode != "":
		build_palette_help_line = active_build_mode
		return

	if world_controller.get_archive_beacon_palette_state() == "charging":
		build_palette_help_line = "Archive Beacon charging."
		return

	build_palette_help_line = DEFAULT_BUILD_PALETTE_HELP

func _get_active_build_palette_help_line() -> String:
	if world_controller == null:
		return ""

	for building_type in ["shelter", "campfire", "stockpile"]:
		if world_controller.is_build_mode_active_for(building_type):
			return "Build mode -> %s." % building_type.capitalize()
	return ""

func _get_build_palette_header_icon() -> Texture2D:
	if world_controller == null:
		return INSPECTOR_ICON_TASK

	var beacon_state := world_controller.get_archive_beacon_palette_state()
	if beacon_state in ["charging", "online", "blocked", "ready", "waiting"]:
		return INSPECTOR_ICON_ARCHIVE
	if world_controller.is_build_mode_active_for("stockpile"):
		return INSPECTOR_ICON_SCRAP
	if world_controller.is_build_mode_active_for("campfire"):
		return INSPECTOR_ICON_FOOD
	if world_controller.is_build_mode_active_for("shelter"):
		return INSPECTOR_ICON_WOOD
	return INSPECTOR_ICON_TASK

func _get_roster_header_icon(has_entries: bool, has_warning: bool, has_critical: bool) -> Texture2D:
	if direct_order_armed:
		return INSPECTOR_ICON_ORDER
	if not has_entries:
		return INSPECTOR_ICON_TASK
	if has_critical:
		return INSPECTOR_ICON_ARCHIVE
	if has_warning:
		return INSPECTOR_ICON_FOOD
	return INSPECTOR_ICON_TASK

func _toggle_screen_mode() -> void:
	var window := get_window()
	if window == null:
		return

	if _is_screen_fill_enabled():
		_restore_windowed_mode(window)
	else:
		_apply_screen_fill_mode(window)
	_refresh_screen_button()

func _apply_screen_fill_mode(window: Window) -> void:
	restore_window_mode = window.mode
	restore_window_borderless = window.borderless
	restore_window_position = window.position
	restore_window_size = window.size

	var usable_rect := DisplayServer.screen_get_usable_rect(DisplayServer.SCREEN_OF_MAIN_WINDOW)
	if usable_rect.size == Vector2i.ZERO:
		usable_rect = Rect2i(Vector2i.ZERO, DisplayServer.screen_get_size(DisplayServer.SCREEN_OF_MAIN_WINDOW))

	window.mode = Window.MODE_WINDOWED
	window.borderless = true
	window.position = usable_rect.position
	window.size = usable_rect.size
	screen_fill_enabled = true

func _restore_windowed_mode(window: Window) -> void:
	window.mode = Window.MODE_WINDOWED if restore_window_mode == Window.MODE_MINIMIZED else restore_window_mode
	window.borderless = restore_window_borderless
	if restore_window_size != Vector2i.ZERO:
		window.size = restore_window_size
	window.position = restore_window_position
	screen_fill_enabled = false

func _is_screen_fill_enabled() -> bool:
	return screen_fill_enabled

func _is_screen_toggle_event(event: InputEventKey) -> bool:
	if not event.pressed or event.echo:
		return false
	if event.keycode == KEY_F11 or event.physical_keycode == KEY_F11:
		return true
	return event.keycode == KEY_ENTER and event.alt_pressed

func set_colonist_lines(lines: Array[String]) -> void:
	colonist_lines = lines

func bind_colonists(colonists: Array[Colonist]) -> void:
	colonist_refs = colonists.duplicate()
	_rebuild_direct_order_buttons()
	_rebuild_research_buttons()
	_rebuild_priority_grid()
	_rebuild_zone_buttons()
	_rebuild_roster_entries()

func bind_world(world: WorldController) -> void:
	world_controller = world
	if world_controller != null:
		milestone_line = world_controller.get_milestone_text()
	_refresh_build_palette()
	_refresh_bottom_inspector()

func set_world_lines(directive: String, action: String, selection: String) -> void:
	directive_line = directive
	action_line = action
	selection_line = selection

func set_milestone_line(value: String) -> void:
	milestone_line = value

func set_direct_order_status(colonist_name: String, armed: bool) -> void:
	direct_order_colonist_name = colonist_name
	direct_order_armed = armed
	if armed:
		direct_order_help_line = "Ordering %s. Click a node." % colonist_name
	else:
		direct_order_help_line = default_direct_order_help_line
	_refresh_direct_order_ui()

func _rebuild_direct_order_buttons() -> void:
	if direct_order_buttons_container == null:
		return

	_clear_dynamic_buttons(direct_order_buttons_container, direct_order_buttons)

	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0.0, 28.0)
		button.pressed.connect(_on_direct_order_button_pressed.bind(colonist))
		direct_order_buttons[colonist.colonist_name] = button
		direct_order_buttons_container.add_child(button)

	_refresh_direct_order_ui()

func _rebuild_research_buttons() -> void:
	if research_buttons_container == null:
		return

	_clear_dynamic_buttons(research_buttons_container, research_buttons)

	for research_id in GameState.get_research_ids():
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0.0, 28.0)
		button.pressed.connect(_on_research_button_pressed.bind(research_id))
		research_buttons[research_id] = button
		research_buttons_container.add_child(button)

	_refresh_research_buttons()

func _refresh_direct_order_buttons() -> void:
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var button = direct_order_buttons.get(colonist.colonist_name)
		if button == null:
			continue

		var is_selected := direct_order_armed and direct_order_colonist_name == colonist.colonist_name
		if is_selected:
			button.text = "Ordering %s" % colonist.colonist_name
			_set_button_font_color(button, DIRECT_ORDER_ACTIVE_COLOR)
		else:
			button.text = "Order %s" % colonist.colonist_name
			_set_button_font_color(button, DIRECT_ORDER_IDLE_COLOR)

func _refresh_direct_order_ui() -> void:
	_refresh_direct_order_buttons()
	_refresh_roster_entries()

func _on_direct_order_button_pressed(colonist: Colonist) -> void:
	if not is_instance_valid(colonist):
		return

	emit_signal("direct_order_requested", colonist)

func _refresh_research_buttons() -> void:
	for research_id in research_buttons.keys():
		var button = research_buttons.get(research_id)
		if button == null:
			continue
		
		button.tooltip_text = GameState.get_research_description(research_id)
		_apply_research_button_state(button, research_id)

func _on_research_button_pressed(research_id: String) -> void:
	var label_text := GameState.get_research_label(research_id)
	if GameState.unlock_research(research_id):
		research_help_line = "Researched %s: %s" % [
			label_text,
			GameState.get_research_description(research_id),
		]
	else:
		research_help_line = "Need %d Data for %s." % [
			GameState.get_research_cost(research_id),
			label_text,
		]
	_refresh_research_buttons()

func _apply_research_button_state(button: Button, research_id: String) -> void:
	var label_text := GameState.get_research_label(research_id)
	var cost := GameState.get_research_cost(research_id)
	if GameState.is_research_unlocked(research_id):
		button.text = "%s [Unlocked]" % label_text
		button.disabled = true
		_set_button_font_color(button, DIRECT_ORDER_ACTIVE_COLOR)
		return

	button.text = "%s [%d Data]" % [label_text, cost]
	button.disabled = not GameState.can_unlock_research(research_id)
	if button.disabled:
		_set_button_font_color(button, PRIORITY_COLOR_DISABLED)
	else:
		_set_button_font_color(button, PRIORITY_COLOR_MEDIUM)

func _rebuild_priority_grid() -> void:
	if priority_grid == null:
		return

	for child in priority_grid.get_children():
		child.queue_free()
	priority_buttons.clear()

	priority_grid.columns = PRIORITY_JOB_ORDER.size() + 1
	priority_grid.add_child(_make_grid_label("Colonist"))
	for job_type in PRIORITY_JOB_ORDER:
		priority_grid.add_child(_make_grid_label(job_type.capitalize()))

	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		priority_grid.add_child(_make_grid_label(colonist.colonist_name))
		for job_type in PRIORITY_JOB_ORDER:
			var button := Button.new()
			button.custom_minimum_size = Vector2(44.0, 24.0)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.pressed.connect(_on_priority_button_pressed.bind(colonist, job_type))
			priority_grid.add_child(button)
			priority_buttons[_priority_button_key(colonist, job_type)] = button

	_refresh_priority_grid()

func _rebuild_zone_buttons() -> void:
	if zone_buttons_container == null:
		return

	_clear_dynamic_buttons(zone_buttons_container, zone_buttons)

	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0.0, 28.0)
		button.pressed.connect(_on_zone_button_pressed.bind(colonist))
		zone_buttons[colonist.colonist_name] = button
		zone_buttons_container.add_child(button)

	_refresh_zone_buttons()

func _refresh_zone_buttons() -> void:
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var button = zone_buttons.get(colonist.colonist_name)
		if button == null:
			continue

		var zone_mode := colonist.get_allowed_zone_mode()
		if zone_mode == Colonist.ZONE_MODE_WORK_ONLY:
			button.text = "%s: Work zone only" % colonist.colonist_name
			_set_button_font_color(button, PRIORITY_COLOR_MEDIUM)
		else:
			button.text = "%s: All map" % colonist.colonist_name
			_set_button_font_color(button, DIRECT_ORDER_IDLE_COLOR)

func _on_zone_button_pressed(colonist: Colonist) -> void:
	if not is_instance_valid(colonist):
		return

	if colonist.get_allowed_zone_mode() == Colonist.ZONE_MODE_WORK_ONLY:
		colonist.set_allowed_zone_mode(Colonist.ZONE_MODE_ALL)
	else:
		colonist.set_allowed_zone_mode(Colonist.ZONE_MODE_WORK_ONLY)

	zone_help_line = "%s zone -> %s" % [
		colonist.colonist_name,
		colonist.get_zone_summary(),
	]
	_refresh_zone_buttons()

func _refresh_priority_grid() -> void:
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		for job_type in PRIORITY_JOB_ORDER:
			var button = priority_buttons.get(_priority_button_key(colonist, job_type))
			if button == null:
				continue

			var priority_value := colonist.get_job_priority(job_type)
			var priority_color := _get_priority_color(priority_value)
			button.text = _format_priority_value(priority_value)
			button.tooltip_text = "%s %s priority" % [colonist.colonist_name, job_type]
			_set_button_font_color(button, priority_color)

func _make_grid_label(text_value: String) -> Label:
	var label := Label.new()
	label.text = text_value
	label.custom_minimum_size = Vector2(58.0, 0.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _on_priority_button_pressed(colonist: Colonist, job_type: String) -> void:
	if not is_instance_valid(colonist):
		return

	var current_value := colonist.get_job_priority(job_type)
	var next_value := _get_next_priority_value(current_value)
	colonist.set_job_priority(job_type, next_value)
	priority_help_line = "%s %s priority -> %s" % [
		colonist.colonist_name,
		job_type,
		_format_priority_value(next_value),
	]
	_refresh_priority_grid()

func _on_priority_preset_button_pressed(preset_id: String) -> void:
	preset_help_line = "Preset applied: %s" % preset_id.replace("_", " ").capitalize()
	emit_signal("priority_preset_requested", preset_id)

func refresh_labor_ui() -> void:
	_refresh_priority_grid()
	_refresh_zone_buttons()

func _get_next_priority_value(current_value: int) -> int:
	if current_value <= 0:
		return 1
	if current_value >= 3:
		return 0
	return current_value + 1

func _format_priority_value(priority_value: int) -> String:
	if priority_value <= 0:
		return "-"
	return str(priority_value)

func _priority_button_key(colonist: Colonist, job_type: String) -> String:
	return "%s:%s" % [colonist.get_instance_id(), job_type]

func _get_priority_color(priority_value: int) -> Color:
	if priority_value <= 0:
		return PRIORITY_COLOR_DISABLED
	if priority_value == 1:
		return PRIORITY_COLOR_HIGHEST
	if priority_value == 2:
		return PRIORITY_COLOR_MEDIUM
	return PRIORITY_COLOR_LOWEST

func _set_button_font_color(button: Button, color: Color) -> void:
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_disabled_color", color)
	button.add_theme_color_override("font_hover_color", color)
	button.add_theme_color_override("font_pressed_color", color)

func _clear_dynamic_buttons(container: Container, button_cache: Dictionary) -> void:
	for child in container.get_children():
		child.queue_free()
	button_cache.clear()

func _format_time(total_seconds: float) -> String:
	var seconds := int(total_seconds)
	var minutes := int(seconds / 60)
	var rem := seconds % 60
	return "%02d:%02d" % [minutes, rem]

func _format_context_line(prefix: String, value: String, fallback: String) -> String:
	var cleaned_value := value.strip_edges()
	if cleaned_value.is_empty():
		cleaned_value = fallback
	else:
		var lower_prefix := prefix.to_lower() + ":"
		if cleaned_value.to_lower().begins_with(lower_prefix):
			cleaned_value = cleaned_value.substr(lower_prefix.length()).strip_edges()
	return "%s: %s" % [prefix, cleaned_value]

func _build_task_debug_text() -> String:
	var task_lines := TaskManager.debug_task_list()
	var family_counts := _format_open_task_family_counts()
	var idle_colonists := _get_idle_colonist_count()
	var idle_colonists_text := _format_idle_colonist_count(idle_colonists)
	var exposed_colonists_text := _format_debug_colonist_metric(_get_exposed_colonist_count())
	var critical_colonists_text := _format_debug_colonist_metric(_get_critical_need_colonist_count())
	var run_state := _format_debug_run_state()
	if task_lines.is_empty():
		return "%s\nOpen: %d | Claimed: %d | Total: %d | Idle crew: %s | Exposed: %s | Critical: %s\n%s\n\nNo tasks created yet." % [
			run_state,
			TaskManager.get_open_task_count(),
			TaskManager.get_claimed_task_count(),
			TaskManager.get_task_count(),
			idle_colonists_text,
			exposed_colonists_text,
			critical_colonists_text,
			family_counts,
		]
	return "%s\nOpen: %d | Claimed: %d | Total: %d | Idle crew: %s | Exposed: %s | Critical: %s\n%s\n\n%s" % [
		run_state,
		TaskManager.get_open_task_count(),
		TaskManager.get_claimed_task_count(),
		TaskManager.get_task_count(),
		idle_colonists_text,
		exposed_colonists_text,
		critical_colonists_text,
		family_counts,
		"\n".join(task_lines),
	]

func _format_open_task_family_counts() -> String:
	var counts := TaskManager.get_open_task_counts_by_job()
	var parts: Array[String] = []
	for job_type in PRIORITY_JOB_ORDER:
		parts.append("%s %d" % [job_type.capitalize(), int(counts.get(job_type, 0))])
	return "Families: %s" % " | ".join(parts)

func _format_debug_run_state() -> String:
	var run_goal_seconds := maxf(float(GameState.run_config.get("run_goal_seconds", 720.0)), 0.0)
	var run_seconds_remaining := maxi(int(ceil(run_goal_seconds - RunDirector.elapsed_seconds)), 0)
	var beacon_debug_text := "Beacon: -"
	var crisis_target_text := "Target: -"
	if world_controller != null:
		beacon_debug_text = world_controller.get_debug_beacon_text()
		crisis_target_text = world_controller.get_debug_crisis_target_text()
	return "Phase: %s | Threat: %s | %s | %s | %s | Run left: %s" % [
		RunDirector.current_phase.capitalize(),
		RunDirector.get_threat_status_text(),
		RunDirector.get_food_pressure_debug_text(),
		crisis_target_text,
		beacon_debug_text,
		_format_time(float(run_seconds_remaining)),
	]

func _build_overview_roster_text() -> String:
	var entries: Array[String] = []
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var task_text := colonist.get_roster_task_summary()
		var warning_text := colonist.get_roster_warning_summary()
		var summary := "%s\n%s" % [colonist.colonist_name, task_text]
		if warning_text != "Stable":
			summary += "\n%s" % warning_text
		entries.append(summary)

	if entries.is_empty():
		return "Awaiting roster feed"
	return "\n\n".join(entries)

func _build_debug_colonist_text() -> String:
	var entries: Array[String] = []
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue
		entries.append("%s | %s | %s | Zone %s\nFlags: %s\nReason: %s\nStatus: %s" % [
			colonist.get_roster_name(),
			colonist.get_stat_summary(),
			"%s | %s" % [colonist.get_need_summary(), colonist.get_tool_summary()],
			colonist.get_zone_summary(),
			colonist.get_debug_flag_summary(),
			colonist.get_debug_reason_summary(),
			colonist.debug_status(),
		])

	if not entries.is_empty():
		return "\n\n".join(entries)
	if not colonist_lines.is_empty():
		return "Awaiting live colonist refs\n\n%s" % "\n".join(colonist_lines)
	return "Awaiting roster feed"

func _get_idle_colonist_count() -> int:
	var count := 0
	var has_live_refs := false
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue
		has_live_refs = true
		if colonist.is_idle_for_debug():
			count += 1
	if not has_live_refs:
		return -1
	return count

func _get_exposed_colonist_count() -> int:
	var count := 0
	var has_live_refs := false
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue
		has_live_refs = true
		if colonist.is_exposed_for_debug():
			count += 1
	if not has_live_refs:
		return -1
	return count

func _get_critical_need_colonist_count() -> int:
	var count := 0
	var has_live_refs := false
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue
		has_live_refs = true
		if colonist.has_critical_need_for_debug():
			count += 1
	if not has_live_refs:
		return -1
	return count

func _format_debug_colonist_metric(value: int) -> String:
	if value < 0:
		return "-"
	return str(value)

func _format_idle_colonist_count(idle_colonists: int) -> String:
	return _format_debug_colonist_metric(idle_colonists)

func _rebuild_roster_entries() -> void:
	if roster_entries_container == null:
		return

	for child in roster_entries_container.get_children():
		if child == roster_empty_label:
			continue
		child.queue_free()

	roster_entries.clear()

	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 6)
		margin.add_theme_constant_override("margin_top", 5)
		margin.add_theme_constant_override("margin_right", 6)
		margin.add_theme_constant_override("margin_bottom", 5)
		panel.add_child(margin)

		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 2)
		margin.add_child(stack)

		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 4)
		stack.add_child(header)

		var name_value := Label.new()
		name_value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_value.add_theme_font_size_override("font_size", 12)
		header.add_child(name_value)

		var order_value := Label.new()
		order_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		order_value.add_theme_font_size_override("font_size", 9)
		header.add_child(order_value)

		var task_value := Label.new()
		task_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		task_value.add_theme_font_size_override("font_size", 10)
		stack.add_child(task_value)

		var needs_row := HBoxContainer.new()
		needs_row.add_theme_constant_override("separation", 4)
		stack.add_child(needs_row)

		var need_bars: Dictionary = {}
		for need_key in ["hunger", "rest", "safety", "morale"]:
			var need_box := VBoxContainer.new()
			need_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			need_box.add_theme_constant_override("separation", 2)
			needs_row.add_child(need_box)

			var need_label := Label.new()
			need_label.text = need_key.substr(0, 1).to_upper()
			need_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			need_label.add_theme_font_size_override("font_size", 8)
			need_label.self_modulate = ROSTER_CARD_META_COLOR
			need_box.add_child(need_label)

			var need_bar := ProgressBar.new()
			need_bar.min_value = 0.0
			need_bar.max_value = 100.0
			need_bar.show_percentage = false
			need_bar.custom_minimum_size = Vector2(0.0, 5.0)
			need_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			need_bar.modulate = ROSTER_NEED_COLORS.get(need_key, Color.WHITE)
			need_box.add_child(need_bar)

			need_bars[need_key] = need_bar

		var meta_value := Label.new()
		meta_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meta_value.add_theme_font_size_override("font_size", 9)
		stack.add_child(meta_value)

		var warning_value := Label.new()
		warning_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warning_value.add_theme_font_size_override("font_size", 9)
		stack.add_child(warning_value)

		roster_entries_container.add_child(panel)
		roster_entries[colonist.colonist_name] = {
			"panel": panel,
			"name": name_value,
			"order": order_value,
			"task": task_value,
			"needs": need_bars,
			"meta": meta_value,
			"warning": warning_value,
			"style_key": "",
		}

	_refresh_roster_entries()

func _refresh_roster_entries() -> void:
	if roster_entries_container == null:
		return

	var has_entries := false
	var has_warning := false
	var has_critical := false
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue

		var entry: Dictionary = roster_entries.get(colonist.colonist_name, {})
		if entry.is_empty():
			continue

		has_entries = true
		var panel := entry.get("panel") as PanelContainer
		var name_value := entry.get("name") as Label
		var order_value := entry.get("order") as Label
		var task_value := entry.get("task") as Label
		var needs_bars: Dictionary = entry.get("needs", {})
		var meta_value := entry.get("meta") as Label
		var warning_value := entry.get("warning") as Label
		var is_ordering := direct_order_armed and direct_order_colonist_name == colonist.colonist_name
		var is_critical := colonist.has_critical_need_for_debug()
		var warning_text := colonist.get_roster_warning_summary()
		var is_warning := warning_text != "Stable"
		has_critical = has_critical or is_critical
		has_warning = has_warning or is_warning

		if name_value != null:
			name_value.text = colonist.get_roster_name()
			name_value.self_modulate = DIRECT_ORDER_ACTIVE_COLOR if is_ordering else Color(0.82, 0.86, 0.88, 0.98)
		if order_value != null:
			order_value.text = "ORDER" if is_ordering else ""
			order_value.self_modulate = DIRECT_ORDER_ACTIVE_COLOR if is_ordering else DIRECT_ORDER_IDLE_COLOR
		if task_value != null:
			task_value.text = colonist.get_roster_task_summary()
			task_value.self_modulate = ROSTER_CARD_TASK_COLOR
		var need_values := colonist.get_roster_need_values()
		for need_key in needs_bars.keys():
			var need_bar := needs_bars.get(need_key) as ProgressBar
			if need_bar == null:
				continue
			need_bar.value = clampf(float(need_values.get(need_key, 0.0)), 0.0, 100.0)
		if meta_value != null:
			meta_value.text = "%s | %s" % [colonist.get_tool_summary(), colonist.get_zone_summary()]
			meta_value.self_modulate = ROSTER_CARD_META_COLOR
		if warning_value != null:
			warning_value.text = warning_text
			warning_value.self_modulate = _get_roster_warning_color(is_warning, is_critical)
		if panel != null:
			var style_key := _get_roster_card_style_key(is_ordering, is_warning, is_critical)
			if str(entry.get("style_key", "")) != style_key:
				panel.add_theme_stylebox_override("panel", _get_roster_card_stylebox(style_key))
				entry["style_key"] = style_key

	if roster_empty_label != null:
		roster_empty_label.visible = not has_entries
	if roster_title_icon != null:
		roster_title_icon.texture = _get_roster_header_icon(has_entries, has_warning, has_critical)

func _refresh_alert_visuals() -> void:
	if "Run failed" in RunDirector.alert_text or "Starving" in RunDirector.alert_text:
		alert_label.self_modulate = ALERT_COLOR_DANGER
	elif "Emergency" in RunDirector.alert_text or "Low food" in RunDirector.alert_text:
		alert_label.self_modulate = ALERT_COLOR_WARNING
	else:
		alert_label.self_modulate = ALERT_COLOR_STABLE
	if alert_icon != null:
		alert_icon.texture = _get_alert_icon_texture()
		alert_icon.self_modulate = alert_label.self_modulate

	action_label.self_modulate = Color(0.88, 0.82, 0.64, 1.0)
	selection_label.self_modulate = Color(0.62, 0.72, 0.70, 1.0)
	milestone_label.self_modulate = Color(0.86, 0.80, 0.56, 1.0)
	phase_objective_label.self_modulate = Color(0.58, 0.66, 0.68, 1.0)
	camera_help_label.self_modulate = Color(0.48, 0.54, 0.58, 0.90)
	threat_label.self_modulate = Color(0.88, 0.72, 0.50, 1.0) if RunDirector.is_run_active else Color(0.50, 0.56, 0.60, 1.0)
	if threat_icon != null:
		threat_icon.texture = _get_threat_icon_texture()
		threat_icon.self_modulate = threat_label.self_modulate

func _refresh_threat_overlay() -> void:
	if threat_overlay == null:
		return

	var overlay_color := Color(0.0, 0.0, 0.0, 0.0)
	if RunDirector.active_crisis_id != "":
		var pulse := 0.085 + 0.035 * (0.5 + 0.5 * sin(Time.get_ticks_msec() / 260.0))
		overlay_color = THREAT_ACTIVE_COLOR
		overlay_color.a = pulse
	elif RunDirector.is_run_active:
		var crisis_time := float(GameState.run_config.get("crisis_start_seconds", 360))
		var warning_seconds := maxf(float(GameState.run_config.get("crisis_warning_seconds", 90)), 1.0)
		var seconds_remaining := crisis_time - RunDirector.elapsed_seconds
		if seconds_remaining > 0.0 and seconds_remaining <= warning_seconds:
			var warning_strength := 1.0 - clampf(seconds_remaining / warning_seconds, 0.0, 1.0)
			overlay_color = THREAT_WARNING_COLOR
			overlay_color.a = lerpf(0.0, 0.05, warning_strength)

	threat_overlay.color = overlay_color
	threat_overlay.visible = overlay_color.a > 0.001

func _get_alert_icon_texture() -> Texture2D:
	var alert_text := RunDirector.alert_text
	if "Archive Beacon online" in alert_text:
		return INSPECTOR_ICON_ARCHIVE
	if "Emergency" in alert_text:
		return INSPECTOR_ICON_TASK
	if "Low food" in alert_text or "Starving" in alert_text:
		return INSPECTOR_ICON_FOOD
	if "Run failed" in alert_text:
		return INSPECTOR_ICON_ARCHIVE
	return INSPECTOR_ICON_TASK

func _get_threat_icon_texture() -> Texture2D:
	if not RunDirector.is_run_active:
		return INSPECTOR_ICON_TASK
	if RunDirector.active_crisis_id != "":
		return INSPECTOR_ICON_ALERT
	if RunDirector.crisis_fired:
		return INSPECTOR_ICON_ARCHIVE
	return INSPECTOR_ICON_TIMER

func _refresh_resource_visuals() -> void:
	var low_food_threshold := maxi(int(GameState.run_config.get("low_food_threshold", 2)), 0)
	var raw_food_amount := GameState.get_resource(GameState.RESOURCE_FOOD)
	var meals_amount := GameState.get_resource(GameState.RESOURCE_MEALS)
	var total_edible_food := GameState.get_total_edible_food()
	var food_color := RESOURCE_COLOR_FOOD_OK
	if total_edible_food <= 0:
		food_color = RESOURCE_COLOR_FOOD_DANGER
	elif total_edible_food <= low_food_threshold:
		food_color = RESOURCE_COLOR_FOOD_WARN
	var meals_color := RESOURCE_COLOR_MEALS if meals_amount > 0 else RESOURCE_COLOR_DIM
	if raw_food_amount <= 0 and meals_amount > 0:
		meals_color = food_color

	_apply_resource_visual(food_icon, food_value_label, food_color)
	_apply_resource_visual(meals_icon, meals_value_label, meals_color)
	_apply_resource_visual(data_icon, data_value_label, RESOURCE_COLOR_DATA if GameState.get_resource(GameState.RESOURCE_DATA) > 0 else RESOURCE_COLOR_DIM)
	_apply_resource_visual(wood_icon, wood_value_label, RESOURCE_COLOR_WOOD if GameState.get_resource("wood") > 0 else RESOURCE_COLOR_DIM)
	_apply_resource_visual(scrap_icon, scrap_value_label, RESOURCE_COLOR_SCRAP if GameState.get_resource("scrap") > 0 else RESOURCE_COLOR_DIM)
	_apply_resource_visual(archive_icon, archive_value_label, RESOURCE_COLOR_ARCHIVE if GameState.archive_points > 0 else RESOURCE_COLOR_DIM)

	if raw_food_amount <= 0 and meals_amount > 0 and food_value_label != null:
		food_value_label.self_modulate = RESOURCE_COLOR_DIM

func _apply_resource_visual(icon: TextureRect, label: Label, color: Color) -> void:
	if icon != null:
		icon.self_modulate = color
	if label != null:
		label.self_modulate = color

func _get_run_icon_texture() -> Texture2D:
	if not RunDirector.is_run_active:
		return INSPECTOR_ICON_TASK
	match RunDirector.current_phase:
		"landing":
			return INSPECTOR_ICON_TIMER
		"stabilize":
			return INSPECTOR_ICON_FOOD
		"crisis":
			return INSPECTOR_ICON_ALERT
		"extract", "complete":
			return INSPECTOR_ICON_ARCHIVE
		"failed":
			return INSPECTOR_ICON_TASK
		_:
			return INSPECTOR_ICON_TASK

func _get_task_icon_texture() -> Texture2D:
	if not RunDirector.is_run_active:
		return INSPECTOR_ICON_TASK
	if TaskManager.get_open_task_count() <= 0:
		return INSPECTOR_ICON_ARCHIVE if RunDirector.milestone_complete else INSPECTOR_ICON_TASK
	if RunDirector.active_crisis_id != "":
		return INSPECTOR_ICON_ALERT
	return INSPECTOR_ICON_ORDER

func _get_roster_card_style_key(is_ordering: bool, is_warning: bool, is_critical: bool) -> String:
	if is_ordering and is_critical:
		return "order_critical"
	if is_ordering and is_warning:
		return "order_warning"
	if is_critical:
		return "critical"
	if is_ordering:
		return "order"
	if is_warning:
		return "warning"
	return "stable"

func _get_roster_card_stylebox(style_key: String) -> StyleBoxFlat:
	if roster_card_styles.has(style_key):
		return roster_card_styles[style_key] as StyleBoxFlat

	var style := StyleBoxFlat.new()
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_bottom_left = 4
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.2)
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 1)
	if style_key == "order_critical":
		style.bg_color = ROSTER_CARD_BG_CRITICAL
		style.border_color = ROSTER_CARD_BORDER_ORDER
	elif style_key == "order_warning":
		style.bg_color = ROSTER_CARD_BG_WARNING
		style.border_color = ROSTER_CARD_BORDER_ORDER
	elif style_key == "critical":
		style.bg_color = ROSTER_CARD_BG_CRITICAL
		style.border_color = ROSTER_CARD_BORDER_CRITICAL
	elif style_key == "order":
		style.bg_color = ROSTER_CARD_BG_ORDER
		style.border_color = ROSTER_CARD_BORDER_ORDER
	elif style_key == "warning":
		style.bg_color = ROSTER_CARD_BG_WARNING
		style.border_color = ROSTER_CARD_BORDER_WARNING
	else:
		style.bg_color = ROSTER_CARD_BG_STABLE
		style.border_color = ROSTER_CARD_BORDER_STABLE

	roster_card_styles[style_key] = style
	return style

func _get_roster_warning_color(is_warning: bool, is_critical: bool) -> Color:
	if is_critical:
		return ROSTER_CARD_WARNING_CRITICAL_COLOR
	if is_warning:
		return ROSTER_CARD_WARNING_ALERT_COLOR
	return ROSTER_CARD_WARNING_SAFE_COLOR

func _on_run_completed(summary: Dictionary) -> void:
	_set_pause_menu_visible(false)
	_close_active_menu_if_needed()
	var archive_points_awarded := int(summary.get("archive_points_awarded", 0))
	var data_collected := int(summary.get("data_collected", 0))
	var data_bonus := int(summary.get("data_bonus", 0))
	var archive_points_label := "archive point" if archive_points_awarded == 1 else "archive points"
	run_result_title = "Run Complete"
	run_result_body = "Archive Beacon online. +%d %s." % [archive_points_awarded, archive_points_label]
	if data_bonus > 0:
		run_result_body += "\nData banked: %d (+%d ARCH)." % [data_collected, data_bonus]
	elif data_collected > 0:
		run_result_body += "\nData banked: %d." % data_collected
	run_result_body += "\n\n%s" % _build_run_summary_text()
	run_result_body += "\nPress R to start the next run."
	is_run_result_visible = true
	_refresh_run_result_overlay()

func _on_run_failed(reason: String) -> void:
	_set_pause_menu_visible(false)
	_close_active_menu_if_needed()
	run_result_title = "Run Failed"
	run_result_body = "%s\n\n%s\nPress R to restart the run." % [reason, _build_run_summary_text()]
	is_run_result_visible = true
	_refresh_run_result_overlay()

func _on_run_started() -> void:
	_reset_overlay_and_menu_state()

func prepare_loaded_run_state() -> void:
	_reset_overlay_and_menu_state()

func _reset_transient_ui_state() -> void:
	research_help_line = DEFAULT_RESEARCH_HELP
	preset_help_line = DEFAULT_PRESET_HELP
	priority_help_line = DEFAULT_PRIORITY_HELP
	upgrade_help_line = DEFAULT_UPGRADE_HELP
	build_palette_help_line = DEFAULT_BUILD_PALETTE_HELP
	direct_order_help_line = default_direct_order_help_line
	zone_help_line = "Set work scope: all map or zone only."
	direct_order_colonist_name = ""
	direct_order_armed = false
	directive_line = ""
	action_line = ""
	selection_line = ""
	_refresh_direct_order_ui()
	_refresh_research_buttons()
	_refresh_zone_buttons()

func _reset_overlay_and_menu_state() -> void:
	_reset_transient_ui_state()
	get_tree().paused = false
	is_pause_menu_visible = false
	is_run_result_visible = false
	run_result_title = ""
	run_result_body = ""
	_refresh_inspect_action_feedback("")
	_refresh_bottom_inspector_action_feedback("")
	_close_active_menu_if_needed()
	_refresh_menu_state()
	_refresh_run_result_overlay()
	_refresh_pause_overlay()

func _refresh_run_result_overlay() -> void:
	if result_overlay == null:
		return

	result_overlay.visible = is_run_result_visible
	result_title_label.text = run_result_title
	result_body_label.text = run_result_body
	_refresh_upgrade_offer()

func _rebuild_upgrade_buttons() -> void:
	if result_upgrade_buttons_container == null:
		return

	_clear_dynamic_buttons(result_upgrade_buttons_container, upgrade_buttons)

	for upgrade_id in GameState.get_upgrade_ids():
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0.0, 28.0)
		button.tooltip_text = GameState.get_upgrade_description(upgrade_id)
		button.pressed.connect(_on_result_upgrade_button_pressed.bind(upgrade_id))
		upgrade_buttons[upgrade_id] = button
		result_upgrade_buttons_container.add_child(button)

	_refresh_upgrade_buttons()

func _refresh_upgrade_offer() -> void:
	if result_upgrade_label == null or result_upgrade_buttons_container == null:
		return

	result_upgrade_label.text = _build_upgrade_summary_text()
	_refresh_upgrade_buttons()

func _refresh_upgrade_buttons() -> void:
	for upgrade_id in GameState.get_upgrade_ids():
		var button = upgrade_buttons.get(upgrade_id)
		if button == null:
			continue
		button.tooltip_text = GameState.get_upgrade_description(upgrade_id)
		_apply_upgrade_button_state(button, upgrade_id)

func _apply_upgrade_button_state(button: Button, upgrade_id: String) -> void:
	var label_text := GameState.get_upgrade_label(upgrade_id)
	var cost := GameState.get_upgrade_cost(upgrade_id)
	if GameState.has_upgrade(upgrade_id):
		button.text = "%s [Owned]" % label_text
		button.disabled = true
		_set_button_font_color(button, DIRECT_ORDER_ACTIVE_COLOR)
		return

	var prerequisites_met := GameState.are_upgrade_prerequisites_met(upgrade_id)
	button.disabled = not GameState.can_buy_upgrade(upgrade_id)
	if prerequisites_met:
		button.text = "%s [%d ARCH]" % [label_text, cost]
	else:
		button.text = "%s [Needs %s]" % [label_text, _format_upgrade_prerequisites(upgrade_id)]

	if button.disabled:
		_set_button_font_color(button, PRIORITY_COLOR_DISABLED)
	else:
		_set_button_font_color(button, PRIORITY_COLOR_MEDIUM)

func _build_upgrade_summary_text() -> String:
	var summary_lines: Array[String] = [
		"Archive points: %d" % GameState.archive_points,
		upgrade_help_line,
	]
	var owned_upgrades: Array[String] = []
	for upgrade_id in GameState.get_upgrade_ids():
		if GameState.has_upgrade(upgrade_id):
			owned_upgrades.append(GameState.get_upgrade_label(upgrade_id))

	if owned_upgrades.is_empty():
		summary_lines.append("Owned: none")
	else:
		summary_lines.append("Owned: %s" % ", ".join(owned_upgrades))

	var bonus_parts: Array[String] = []
	var food_bonus := GameState.get_starting_resource_bonus(GameState.RESOURCE_FOOD)
	var wood_bonus := GameState.get_starting_resource_bonus("wood")
	var scrap_bonus := GameState.get_starting_resource_bonus("scrap")
	if food_bonus > 0:
		bonus_parts.append("+%d food" % food_bonus)
	if wood_bonus > 0:
		bonus_parts.append("+%d wood" % wood_bonus)
	if scrap_bonus > 0:
		bonus_parts.append("+%d scrap" % scrap_bonus)
	if bonus_parts.is_empty():
		summary_lines.append("Next run bonuses: none")
	else:
		summary_lines.append("Next run bonuses: %s" % ", ".join(bonus_parts))
	return "\n".join(summary_lines)

func _build_run_summary_text() -> String:
	var summary_lines: Array[String] = []
	summary_lines.append("Time: %s" % _format_time(RunDirector.elapsed_seconds))
	summary_lines.append("Stocked: %s" % _build_resource_summary_text())
	summary_lines.append("Crew: %s" % _build_crew_summary_text())
	return "\n".join(summary_lines)

func _build_resource_summary_text() -> String:
	var resource_parts: Array[String] = []
	resource_parts.append("Food %d" % GameState.get_resource(GameState.RESOURCE_FOOD))
	resource_parts.append("Meals %d" % GameState.get_resource(GameState.RESOURCE_MEALS))
	resource_parts.append("Wood %d" % GameState.get_resource("wood"))
	resource_parts.append("Scrap %d" % GameState.get_resource("scrap"))
	resource_parts.append("Data %d" % GameState.get_resource(GameState.RESOURCE_DATA))
	return ", ".join(resource_parts)

func _build_crew_summary_text() -> String:
	var crew_count := 0
	var strained_count := 0
	for colonist in colonist_refs:
		if not is_instance_valid(colonist):
			continue
		crew_count += 1
		if _is_colonist_warning_active(colonist):
			strained_count += 1

	if crew_count <= 0:
		return "No crew tracked"
	if strained_count <= 0:
		return "%d/%d stable" % [crew_count, crew_count]
	return "%d/%d stable, %d strained" % [crew_count - strained_count, crew_count, strained_count]

func _is_colonist_warning_active(colonist: Colonist) -> bool:
	var need_summary := colonist.get_need_summary()
	return "!" in need_summary or "~" in need_summary

func _close_active_menu_if_needed() -> void:
	if active_menu == MENU_NONE:
		return
	active_menu = MENU_NONE

func _format_upgrade_prerequisites(upgrade_id: String) -> String:
	var prerequisite_labels: Array[String] = []
	for prerequisite_id in GameState.get_upgrade_prerequisites(upgrade_id):
		prerequisite_labels.append(GameState.get_upgrade_label(prerequisite_id))
	return " + ".join(prerequisite_labels)

func _on_result_upgrade_button_pressed(upgrade_id: String) -> void:
	if not GameState.buy_upgrade(upgrade_id):
		return

	upgrade_help_line = "Unlocked %s." % GameState.get_upgrade_label(upgrade_id)
	var result_lines := run_result_body.split("\n")
	if result_lines.is_empty():
		run_result_body = "Meta upgrade purchased. Press R to start the next run."
	else:
		result_lines[result_lines.size() - 1] = "Meta upgrade purchased. Press R to start the next run."
		run_result_body = "\n".join(result_lines)
	_refresh_run_result_overlay()
