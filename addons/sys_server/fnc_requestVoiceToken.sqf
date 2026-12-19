#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * A client asks for a voice server join token (server event). The token is for the player with the
 * given owner ID and is only sent to that client, so nobody can get someone else's token.
 *
 * Arguments:
 * 0: Owner ID of the client <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["acre_sys_server_requestVoiceToken", [clientOwner]] call CBA_fnc_serverEvent
 *
 * Public: No
 */

if (!isServer) exitWith {};

params [["_owner", 0, [0]]];
if (_owner == 0) exitWith {};

private _user = (allUsers apply {getUserInfo _x}) select {(_x select 1) == _owner};
if (_user isEqualTo []) exitWith {
    WARNING_1("Voice token requested by unknown client %1",_owner);
};
private _uid = (_user select 0) select 2;

if (!GVAR(voiceReady)) exitWith {
    [QEGVAR(sys_io,voiceToken), ["", "the server is not connected to a voice server"], _owner] call CBA_fnc_ownerEvent;
};

TRACE_2("issuing voice token",_uid,_owner);
GVAR(tokenOwners) set [_uid, _owner];
["authority:token", [_uid]] call EFUNC(sys_io,ext);
