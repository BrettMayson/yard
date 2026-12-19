#include "script_component.hpp"

LOG("Starting radio id handler events");
["acre_getRadioId", { call FUNC(onGetRadioId) }] call CALLSTACK(CBA_fnc_addEventHandler);
["acre_acknowledgeId", { call FUNC(acknowledgeId) }] call CALLSTACK(CBA_fnc_addEventHandler);
[QGVAR(stopRadioGarbageCollect), { call FUNC(stopRadioGarbageCollect) }] call CALLSTACK(CBA_fnc_addEventHandler);
[QGVAR(removeGCQueue), { call FUNC(removeGCQueue) }] call CALLSTACK(CBA_fnc_addEventHandler);
[QGVAR(invalidGarbageCollect), { call FUNC(invalidGarbageCollect) }] call CALLSTACK(CBA_fnc_addEventHandler);

[FUNC(masterIdTracker), 1, []] call CBA_fnc_addPerFrameHandler;

ACRE_SERVER_INIT = true;

[QGVAR(onSetSpector), { call FUNC(setSpectator) }] call CALLSTACK(CBA_fnc_addEventHandler);
[QGVAR(doAddComponentCargo), { call FUNC(doAddComponentCargo) }] call CALLSTACK(CBA_fnc_addEventHandler);

[QGVAR(openRadioCheck), {call FUNC(openRadioCheckRequest)}] call CALLSTACK(CBA_fnc_addEventHandler);
[QGVAR(openRadioUpdate), {call FUNC(openRadioUpdateState)}] call CALLSTACK(CBA_fnc_addEventHandler);

[QGVAR(requestVoiceToken), {call FUNC(requestVoiceToken)}] call CBA_fnc_addEventHandler;

publicVariable "ACRE_SERVER_INIT";

ACRE_FULL_SERVER_VERSION = QUOTE(VERSION_STR);

publicVariable "ACRE_FULL_SERVER_VERSION";

// Host the voice server once the CBA settings (port, address) are known.
["CBA_settingsInitialized", {[] call FUNC(startAuthority)}] call CBA_fnc_addEventHandler;
// Stop it when the mission ends, freeing the port for the next mission. (Missions left without
// ending, e.g. #missions, are handled by the next mission's start, which restarts it.)
addMissionEventHandler ["MPEnded", {
    GVAR(voiceReady) = false;
    ["server:stop"] call EFUNC(sys_io,ext);
}];

// Event handler to remove disconnected clients from the spectator list and the voice server
addMissionEventHandler ["PlayerDisconnected", {call FUNC(handlePlayerDisconnected);}];
