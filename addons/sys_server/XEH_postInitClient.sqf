#include "script_component.hpp"

if (!hasInterface) exitWith {};

[QGVAR(clientGCRadio), { call FUNC(clientGCRadio) }] call CALLSTACK(CBA_fnc_addEventHandler);
["acre_updateIdObjects", { call FUNC(updateIdObjects) }] call CALLSTACK(CBA_fnc_addEventHandler);

[QGVAR(intentToGarbageCollect), { call FUNC(clientIntentToGarbageCollect) }] call CALLSTACK(CBA_fnc_addEventHandler);

[QGVAR(openRadioCheckResult), { call FUNC(openRadioCheckResult) }] call CALLSTACK(CBA_fnc_addEventHandler);
