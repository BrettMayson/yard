#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Asks the server for a voice server join token. A CBA event rather than remoteExec, which missions
 * can block with CfgRemoteExec.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call acre_sys_io_fnc_requestToken
 *
 * Public: No
 */

GVAR(lastTokenRequest) = diag_tickTime;
TRACE_1("requesting voice token",clientOwner);
[QEGVAR(sys_server,requestVoiceToken), [clientOwner]] call CBA_fnc_serverEvent;
