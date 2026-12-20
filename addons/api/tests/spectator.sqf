["Spectating before voice connects shouldn't add a placeholder ID", {
    private _before = +ACRE_SPECTATORS_LIST;

    private _accepted = [true] call acre_api_fnc_setSpectator;
    private _during = +ACRE_SPECTATORS_LIST;
    [false] call acre_api_fnc_setSpectator;

    [_accepted, "YARD rejected the request to spectate"] call hemtt_fnc_assert;
    [_during, _before, "The spectator list changed without a voice connection"] call hemtt_fnc_assertEq;
}] call hemtt_fnc_test;
