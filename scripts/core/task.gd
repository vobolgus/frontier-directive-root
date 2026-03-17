extends RefCounted
class_name TaskData

var task_id: int = 0
var job_type: String = ""
var target_name: String = ""
var target_position: Vector2 = Vector2.ZERO
var target_node_path: NodePath = NodePath("")
var destination_name: String = ""
var destination_position: Vector2 = Vector2.ZERO
var stat_focus: String = ""
var state: String = "open"
var base_priority: int = 2
var required_seconds: float = 2.0
var reward_resource: String = ""
var reward_amount: int = 0
var claimed_by: String = ""
var cancel_reason: String = ""

func claim(colonist_name: String) -> void:
	state = "claimed"
	claimed_by = colonist_name
	cancel_reason = ""

func start() -> void:
	state = "in_progress"
	cancel_reason = ""

func complete() -> void:
	state = "complete"
	cancel_reason = ""

func cancel(reason: String = "") -> void:
	state = "cancelled"
	cancel_reason = reason

func reopen() -> void:
	state = "open"
	claimed_by = ""
	cancel_reason = ""

func debug_summary() -> String:
	var owner_text := ""
	if claimed_by != "":
		owner_text = " by %s" % claimed_by
	var cancel_text := ""
	if state == "cancelled" and cancel_reason != "":
		cancel_text = " | %s" % cancel_reason
	var stat_text := ""
	if stat_focus != "":
		stat_text = " | %s" % stat_focus
	if destination_name != "":
		return "#%d %s %s -> %s [%s%s%s%s]" % [task_id, job_type, target_name, destination_name, state, owner_text, stat_text, cancel_text]
	return "#%d %s %s @ %s [%s%s%s%s]" % [task_id, job_type, target_name, target_position, state, owner_text, stat_text, cancel_text]

func get_save_data() -> Dictionary:
	return {
		"task_id": task_id,
		"job_type": job_type,
		"target_name": target_name,
		"target_position": target_position,
		"target_node_path": target_node_path,
		"destination_name": destination_name,
		"destination_position": destination_position,
		"stat_focus": stat_focus,
		"state": state,
		"base_priority": base_priority,
		"required_seconds": required_seconds,
		"reward_resource": reward_resource,
		"reward_amount": reward_amount,
		"claimed_by": claimed_by,
		"cancel_reason": cancel_reason,
	}

func apply_save_data(data: Dictionary) -> void:
	task_id = int(data.get("task_id", 0))
	job_type = str(data.get("job_type", ""))
	target_name = str(data.get("target_name", ""))
	target_position = data.get("target_position", Vector2.ZERO)
	target_node_path = NodePath(data.get("target_node_path", NodePath("")))
	destination_name = str(data.get("destination_name", ""))
	destination_position = data.get("destination_position", Vector2.ZERO)
	stat_focus = str(data.get("stat_focus", ""))
	state = str(data.get("state", "open"))
	base_priority = int(data.get("base_priority", 2))
	required_seconds = float(data.get("required_seconds", 2.0))
	reward_resource = str(data.get("reward_resource", ""))
	reward_amount = int(data.get("reward_amount", 0))
	claimed_by = str(data.get("claimed_by", ""))
	cancel_reason = str(data.get("cancel_reason", ""))
