#include "script_component.hpp"
/*
 * Author: Brett Mayson
 * Handles the speak from Zeus camera press down.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call acre_sys_zeus_fnc_handleZeusSpeakPress
 *
 * Public: No
 */


if (ACRE_IS_SPECTATOR) exitWith {
    [LSTRING(NoCameraSpeakInSpectator)] call FUNC(showMessage);
    false
};

if (call EFUNC(sys_core,inZeus) && {GVAR(zeusCommunicateViaCamera)}) then {
    GVAR(keyDownWait) = true;
    // The position first, so nobody places us at an old one.
    player setVariable [QGVAR(zeusPosition), [getPosASL curatorCamera, getCameraViewDirection curatorCamera], true];
    player setVariable [QGVAR(inZeus), true, true];

    // Start speaking
    // Heard around the camera. Send the camera position now rather than on the next update, or the
    // voice server starts by routing us from our unit.
    [] call EFUNC(sys_core,voiceStatePFH);
    ["zeus", SPEAKING_TYPE_ZEUS, "", []] call EFUNC(sys_core,startTransmission);

    // Update Zeus position
    GVAR(speakFromZeusHandle) = [{
        player setVariable [QGVAR(zeusPosition),
            [getPosASL curatorCamera, getCameraViewDirection curatorCamera],
        true];
    }, ZEUS_POSITION_FREQUENCY] call CBA_fnc_addPerFrameHandler;
};

false
