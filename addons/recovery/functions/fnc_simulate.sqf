#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves everything that hangs on a recovery vehicle, once a frame. Runs on every machine, each moves the loads that are local to it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmibrem_recovery_fnc_simulate
 *
 * Public: No
 */

{
    private _vehicle = _x;
    if (alive _vehicle) then {
        if (local _vehicle) then {[_vehicle] call FUNC(holdVehicle)};
        {
            _x params ["_name", "_function"];
            private _load = _vehicle getVariable [_name, objNull];
            if (!isNull _load && {local _load} && {!(_load isKindOf "CAManBase")}) then {
                [_vehicle, _load] call _function;
            };
        } forEach [
            [QGVAR(tow), FUNC(moveTow)],
            [QGVAR(winch), FUNC(moveWinch)],
            [QGVAR(load), FUNC(moveCrane)]
        ];
    };
} forEach GVAR(vehicles);
