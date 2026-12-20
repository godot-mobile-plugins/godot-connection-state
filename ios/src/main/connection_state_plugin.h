//
// © 2025-present https://github.com/cengiz-pz
//

#ifndef connection_state_plugin_h
#define connection_state_plugin_h

#import <Foundation/Foundation.h>

#include "core/object/class_db.h"
#include "core/object/object.h"

@class ConnectionState;

extern const String CONNECTION_ESTABLISHED_SIGNAL;
extern const String CONNECTION_LOST_SIGNAL;

// Notes for plugin authors targeting Godot 4.8+:
// - GDCLASS types are no longer copy-assignable (the macro deletes operator=).
//   Keep engine objects behind pointers, as this singleton does; never assign one
//   Object-derived instance to another.
// - The memdelete_notnull() macro was removed. memdelete() now ignores nullptr,
//   so guard with a plain null check or call memdelete() directly.
class ConnectionStatePlugin : public Object {
	GDCLASS(ConnectionStatePlugin, Object);

private:
	static ConnectionStatePlugin *instance; // Singleton instance
	ConnectionState *connection_state_monitor;

	Array get_connection_state();

	static void _bind_methods();

public:
	ConnectionStatePlugin();
	~ConnectionStatePlugin();
};

#endif /* connection_state_plugin_h */
