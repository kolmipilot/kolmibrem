#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves the hitched load for one frame like a trailer. Must run where the load is local.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Load <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, cursorObject] call kolmibrem_recovery_fnc_moveTow
 *
 * Public: No
 */

params ["_vehicle", "_load"];

private _pintle = _vehicle modelToWorldWorld (_vehicle selectionPosition ["pintle", "Memory"]);
private _center = getPosWorld _load;
private _length = [_vehicle, QGVAR(towLength)] call FUNC(getLength);
private _isFront = (_vehicle getVariable [QGVAR(towPoint), [0, 0, 0]]) select 1 > 0;

// Bar and load are one link behind the pintle. It follows by itself, and backwards it stops short of folding up
private _back = _pintle getDir _center;
private _angle = (_back - getDir _vehicle - 180 + 900) % 360 - 180;
_back = getDir _vehicle + 180 + (-TOW_ANGLE max (_angle min TOW_ANGLE));

// On a slope the link covers less ground
private _rise = ((_load modelToWorldWorld (_vehicle getVariable [QGVAR(towPoint), [0, 0, 0]])) select 2) - (_pintle select 2);
_length = sqrt ((_length ^ 2 - _rise ^ 2) max 1);
private _place = _pintle vectorAdd [_length * sin _back, _length * cos _back, 0];

private _way = [sin _back, cos _back, 0];
private _follow = _way vectorMultiply (velocity _vehicle vectorDotProduct _way);
private _error = _place vectorDiff _center;
_error set [2, 0];
private _velocity = (_error vectorMultiply DRIVE_GAIN) vectorAdd _follow;
private _limit = vectorMagnitude velocity _vehicle + DRIVE_MAX;
if (vectorMagnitude _velocity > _limit) then {_velocity = vectorNormalized _velocity vectorMultiply _limit};

// At rest the load stands on its own
if (vectorMagnitude _velocity < 0.05 && {vectorMagnitude velocity _vehicle < 0.05}) exitWith {};
[_load, _velocity, [_back, _back + 180] select _isFront, 40] call FUNC(moveDrag);
