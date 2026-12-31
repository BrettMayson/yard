#include "script_component.hpp"
/*
 * Author: ACRE2Team
 * Used to handle key up of multiPttKeyPress.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [] call acre_sys_core_fnc_handleMultiPttKeyPressUp
 *
 * Public: No
 */

DFUNC(doHandleMultiPttKeyPressUp) = {
    params ["_args"];
    _args params ["_radioId", "_release"];
    if (_release) then {
        [GVAR(delayReleasePTT_Handle)] call CBA_fnc_removePerFrameHandler;
        GVAR(delayReleasePTT_Handle) = nil;

        if (GVAR(pttKeyDown)) then {
            // Stop first: if the radio is gone (dropped, replaced) handlePTTUp can fail, and we'd
            // keep transmitting.
            GVAR(pttKeyDown) = false;
            [_radioId] call FUNC(stopTransmission);
            [_radioId, "handlePTTUp"] call EFUNC(sys_data,transEvent);
            ["acre_broadcast"] call EFUNC(sys_list,hideHint);
        };
    } else {
        _args set [1, true];
        _this set [0, _args];
    };
};

if (ACRE_ACTIVE_PTTKEY != -2) then {
    ACRE_ACTIVE_PTTKEY = -2;
    // Only when this key started a transmission. After a refused press (radio off or in use)
    // ACRE_BROADCASTING_RADIOID can still hold an earlier radio: a release scheduled for that would
    // outlive the next press, then cut off every later transmission.
    if (GVAR(pttKeyDown)) then {
        GVAR(delayReleasePTT_Handle) = [DFUNC(doHandleMultiPttKeyPressUp), ACRE_PTT_RELEASE_DELAY, [GVAR(pttRadioId), false]] call CBA_fnc_addPerFrameHandler;
    };
};

true
