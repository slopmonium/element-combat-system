class_name Scheduler
extends RefCounted
## Runs callbacks later in battle time, so slow motion slows them too.


class Task:
	var left: float
	var action: Callable


var _tasks: Array[Task] = []


func after(delay: float, action: Callable) -> void:
	var task := Task.new()
	task.left = delay
	task.action = action
	_tasks.append(task)


func advance(delta: float) -> void:
	var due: Array[Task] = []
	for task in _tasks:
		task.left -= delta
		if task.left <= 0.0:
			due.append(task)
	for task in due:
		_tasks.erase(task)
		task.action.call()


func clear() -> void:
	_tasks.clear()
