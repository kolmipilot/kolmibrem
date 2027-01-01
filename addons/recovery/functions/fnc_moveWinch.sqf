#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Pulls the load on the winch for one frame. Must run where the load is local.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Load <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, cursorObject] call kolmibrem_recovery_fnc_moveWinch
 *
 * Public: No
 */

params ["_vehicle", "_load"];

private _origin = _vehicle modelToWorldWorld (_vehicle selectionPosition ["winch", "Memory"]);
private _offset = _vehicle getVariable [QGVAR(winchPoint), [0, 0, 0]];
private _point = _load modelToWorldWorld _offset;
private _length = [_vehicle, QGVAR(winchLength)] call FUNC(getLength);
private _excess = (_origin vectorDistance _point) - _length;
if (_excess < 0) exitWith {}; // Slack

private _way = _origin vectorDiff _point;
_way set [2, 0];
_way = vectorNormalized _way;
private _speed = _excess * DRIVE_GAIN + ((velocity _vehicle vectorDotProduct _way) max 0);
_speed = _speed min (DRIVE_MAX max (vectorMagnitude velocity _vehicle + 1));

// The held end comes round to the winch, but only as the load moves
private _toWinch = _point getDir _origin;
if (_offset select 1 < 0) then {_toWinch = _toWinch + 180};
[_load, _way vectorMultiply _speed, _toWinch, 25 * (_speed min 1.5)] call FUNC(moveDrag);
