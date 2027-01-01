#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds the load that somebody with the winch cable stands at and looks at.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Load, null if there is none <OBJECT>
 *
 * Example:
 * [player] call kolmibrem_recovery_fnc_getAimedLoad
 *
 * Public: No
 */

params ["_unit"];

private _vehicle = _unit getVariable [QGVAR(cable), objNull];
private _load = cursorObject;
if (isNull _vehicle || {!([_vehicle, _load] call FUNC(isLoad))}) exitWith {objNull};

private _isNear = ["front", "rear"] findIf {_unit distance (_load modelToWorld ([_load, _x] call FUNC(getPoint))) < HAND_DISTANCE} isNotEqualTo -1;
[objNull, _load] select _isNear
