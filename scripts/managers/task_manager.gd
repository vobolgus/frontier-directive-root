extends Node
class_name TaskManagerService

const STATE_OPEN := "open"
const STATE_CLAIMED := "claimed"
const STATE_IN_PROGRESS := "in_progress"
const STATE_COMPLETE := "complete"
const STATE_CANCELLED := "cancelled"

var next_task_id: int = 1
var tasks: Array[TaskData] = []

func reset_for_new_run() -> void:
    next_task_id = 1
    tasks.clear()

func get_save_data() -> Dictionary:
    var task_payloads: Array[Dictionary] = []
    for task in tasks:
        task_payloads.append(task.get_save_data())
    return {
        "next_task_id": next_task_id,
        "tasks": task_payloads,
    }

func load_save_data(data: Dictionary) -> void:
    reset_for_new_run()
    next_task_id = maxi(int(data.get("next_task_id", 1)), 1)
    var task_payloads: Array = data.get("tasks", [])
    for task_payload in task_payloads:
        if typeof(task_payload) != TYPE_DICTIONARY:
            continue
        var task := TaskData.new()
        task.apply_save_data(task_payload)
        tasks.append(task)

func create_task(job_type: String, target_name: String, base_priority: int = 2, required_seconds: float = 2.0, reward_resource: String = "", reward_amount: int = 0, target_position: Vector2 = Vector2.ZERO, target_node_path: NodePath = NodePath(""), destination_name: String = "", destination_position: Vector2 = Vector2.ZERO, stat_focus: String = "") -> TaskData:
    var task := TaskData.new()
    task.task_id = next_task_id
    next_task_id += 1
    task.job_type = job_type
    task.target_name = target_name
    task.target_position = target_position
    task.target_node_path = target_node_path
    task.destination_name = destination_name
    task.destination_position = destination_position
    task.stat_focus = stat_focus
    task.base_priority = base_priority
    task.required_seconds = required_seconds
    task.reward_resource = reward_resource
    task.reward_amount = reward_amount
    tasks.append(task)
    EventBus.task_created.emit(task.task_id)
    return task

func get_open_tasks() -> Array[TaskData]:
    var result: Array[TaskData] = []
    for task in tasks:
        if task.state == STATE_OPEN:
            result.append(task)
    return result

func get_task_by_id(task_id: int) -> TaskData:
    for task in tasks:
        if task.task_id == task_id:
            return task
    return null

func has_active_task_for_target(target_node_path: NodePath) -> bool:
    if target_node_path == NodePath(""):
        return false

    for task in tasks:
        if _is_active_target_task(task, target_node_path):
            return true

    return false

func get_active_task_for_target(target_node_path: NodePath) -> TaskData:
    if target_node_path == NodePath(""):
        return null

    for task in tasks:
        if _is_active_target_task(task, target_node_path):
            return task

    return null

func claim_task(task_id: int, colonist_name: String) -> bool:
    var task: TaskData = get_task_by_id(task_id)
    if task == null:
        return false
    if task.state != STATE_OPEN:
        return false
    task.claim(colonist_name)
    EventBus.task_claimed.emit(task.task_id, colonist_name)
    return true

func start_task(task_id: int) -> bool:
    var task: TaskData = get_task_by_id(task_id)
    if task == null:
        return false
    if task.state != STATE_CLAIMED:
        return false
    task.start()
    EventBus.task_started.emit(task.task_id, task.claimed_by)
    return true

func complete_task(task_id: int, colonist_name: String) -> bool:
    var task: TaskData = get_task_by_id(task_id)
    if task == null:
        return false
    if task.state != STATE_CLAIMED and task.state != STATE_IN_PROGRESS:
        return false
    if task.claimed_by != "" and task.claimed_by != colonist_name:
        return false
    task.complete()
    EventBus.task_completed.emit(task.task_id, colonist_name)
    return true

func reopen_task(task_id: int) -> bool:
    var task: TaskData = get_task_by_id(task_id)
    if task == null:
        return false
    if task.state != STATE_CLAIMED and task.state != STATE_IN_PROGRESS:
        return false
    task.reopen()
    EventBus.task_reopened.emit(task.task_id)
    return true

func cancel_task(task_id: int, reason: String = "") -> bool:
    var task: TaskData = get_task_by_id(task_id)
    if task == null:
        return false
    if task.state == STATE_COMPLETE or task.state == STATE_CANCELLED:
        return false
    task.cancel(reason)
    EventBus.task_cancelled.emit(task.task_id, reason)
    return true

func get_open_task_count() -> int:
    return get_open_tasks().size()

func get_claimed_task_count() -> int:
    var count := 0
    for task in tasks:
        if task.state == STATE_CLAIMED or task.state == STATE_IN_PROGRESS:
            count += 1
    return count

func get_open_task_counts_by_job() -> Dictionary:
    var counts: Dictionary = {}
    for task in tasks:
        if task.state != STATE_OPEN:
            continue
        counts[task.job_type] = int(counts.get(task.job_type, 0)) + 1
    return counts

func get_task_count() -> int:
    return tasks.size()

func debug_task_list() -> PackedStringArray:
    var lines := PackedStringArray()
    for task in tasks:
        lines.append(task.debug_summary())
    return lines

func _is_active_target_task(task: TaskData, target_node_path: NodePath) -> bool:
    if task.target_node_path != target_node_path:
        return false
    return task.state != STATE_COMPLETE and task.state != STATE_CANCELLED
