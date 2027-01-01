#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds the actions for somebody who carries the end of the winch cable. They belong to the unit, so they work on every load.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call kolmibrem_recovery_fnc_addUnitActions
 *
 * Public: No
 */

params ["_unit"];

if (_unit getVariable [QGVAR(hasActions), false]) exitWith {};
_unit setVariable [QGVAR(hasActions), true];

_unit addAction [
    LLSTRING(WinchAttach),
    {
        params ["", "_caller"];
        [_caller getVariable [QGVAR(cable), objNull], _caller, "winchAttach", [_caller] call FUNC(getAimedLoad)] call FUNC(request);
    },
    nil,
    10,
    true,
    true,
    "",
    QUOTE(_target isEqualTo _this && {!isNull (_this getVariable [ARR_2(QQGVAR(cable),objNull)])} && {!isNull ([_this] call FUNC(getAimedLoad))})
];
_unit addAction [
    LLSTRING(WinchDrop),
    {
        params ["", "_caller"];
        [_caller getVariable [QGVAR(cable), objNull], _caller, "winchDrop"] call FUNC(request);
    },
    nil,
    1,
    false,
    true,
    "",
    QUOTE(_target isEqualTo _this && {!isNull (_this getVariable [ARR_2(QQGVAR(cable),objNull)])})
];
