extends Node

signal run_started()
signal run_failed(reason: String)
signal run_completed(summary: Dictionary)
signal task_created(task_id: int)
signal task_claimed(task_id: int, colonist_name: String)
signal task_started(task_id: int, colonist_name: String)
signal task_reopened(task_id: int)
signal task_cancelled(task_id: int, reason: String)
signal task_completed(task_id: int, colonist_name: String)
signal crisis_started(crisis_id: String)
signal crisis_cleared(crisis_id: String)
signal archive_beacon_completed()
