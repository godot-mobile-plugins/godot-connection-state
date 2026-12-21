#
# Copyright (c) 2026-present Godot Mobile Plugins (https://github.com/godot-mobile-plugins)
#

# Checks how the ConnectionState node behaves when the mobile (Android/iOS) part of the plugin is
# missing, as on a desktop build: it must report the missing singleton and fail safely. The tests
# run on a Godot editor build, like a project run from the editor, so the missing singleton is
# reported as a warning; exported builds report it as an error.
extends IntegrationTest

const SINGLETON_NAME: String = "ConnectionStatePlugin"
const NOT_INITIALIZED: String = "ConnectionStatePlugin plugin not initialized"

var _node: ConnectionState


func before_each() -> void:
	_node = ConnectionState.new()


func after_each() -> void:
	if is_instance_valid(_node):
		_node.free()
	_node = null


func test_native_singleton_is_not_available() -> void:
	assert_false(Engine.has_singleton(SINGLETON_NAME), "no native plugin is expected in headless desktop Godot")


func test_ready_warns_about_missing_singleton() -> void:
	await _add_node()


func test_get_connection_state_returns_empty_array() -> void:
	await _add_node()
	var __connections: Array[ConnectionInfo] = _node.get_connection_state()
	assert_true(__connections.is_empty(), "get_connection_state() must be empty without the native plugin")
	expect_error(NOT_INITIALIZED)


func test_application_resumed_retries_singleton_lookup() -> void:
	await _add_node()
	_node.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func test_signals_are_declared() -> void:
	for __name: String in ["connection_established", "connection_lost"]:
		assert_true(_node.has_signal(__name), "%s signal must exist" % __name)
		for __signal in _node.get_signal_list():
			if __signal.name == __name:
				assert_eq(__signal.args.size(), 1, "%s must have one argument" % __name)
				if __signal.args.size() == 1:
					assert_eq(__signal.args[0].type, TYPE_OBJECT, "%s argument must be an object" % __name)


func test_connection_types_match_native_values() -> void:
	assert_eq(
		ConnectionInfo.ConnectionType,
		{
			"UNKNOWN": 0,
			"WIFI": 1,
			"CELLULAR": 2,
			"ETHERNET": 3,
			"BLUETOOTH": 4,
			"VPN": 5,
			"LOOPBACK": 6,
		}
	)


func test_connection_info_reads_native_keys() -> void:
	var __data: Dictionary = {
		"connection_type": ConnectionInfo.ConnectionType.WIFI,
		"is_active": true,
		"is_metered": true,
	}
	var __info: ConnectionInfo = ConnectionInfo.new(__data)
	assert_eq(__info.get_connection_type(), ConnectionInfo.ConnectionType.WIFI)
	assert_true(__info.is_active(), "is_active must be read from the native data")
	assert_true(__info.is_metered(), "is_metered must be read from the native data")


func test_connection_info_defaults_for_missing_keys() -> void:
	var __info: ConnectionInfo = ConnectionInfo.new({})
	assert_eq(__info.get_connection_type(), ConnectionInfo.ConnectionType.UNKNOWN)
	assert_false(__info.is_active(), "is_active must default to false")
	assert_false(__info.is_metered(), "is_metered must default to false")


func _add_node() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)
