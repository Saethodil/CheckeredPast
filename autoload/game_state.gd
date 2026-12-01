extends Node

var _data: Dictionary = {}

const DATA_KEY_SEGMENT_INDEX = "segment_complete"

func reset():
	_data = {}
	
func increment_data_value(key: String, offset):
	var current_value = 0 if !has_data_value(key) else _data[key]
	_data[key] = current_value + offset
	
func set_data_value(key: String, value):
	_data[key] = value
	
func has_data_value(key: String):
	return _data.has(key)
	
func get_data_value(key: String):
	if !has_data_value(key):
		return null
	return _data[key]
