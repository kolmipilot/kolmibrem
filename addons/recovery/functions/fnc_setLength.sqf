#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Winds a cable to a new length, beginning with the one it has now.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Variable with the length <STRING>
 * 2: New length in metres <NUMBER>
 * 3: Metres per second <NUMBER>
 * 4: Start from this length instead <NUMBER> (default: the current length)
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, "kolmibrem_recovery_hoist", 3, 0.4] call kolmibrem_recovery_fnc_setLength
 *
 * Public: No
 */

params ["_vehicle", "_name", "_to", "_speed", "_from"];

if (isNil "_from") then {
    _from = [_vehicle, _name] call FUNC(getLength);
};
_vehicle setVariable [_name, [_from, CBA_missionTime, _to, _speed], true];
