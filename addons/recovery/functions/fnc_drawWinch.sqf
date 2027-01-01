#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Draws the cable of the main winch, which sags when it is slack.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Names of the objects drawn in this frame, gets longer <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, []] call kolmibrem_recovery_fnc_drawWinch
 *
 * Public: No
 */

params ["_vehicle", "_used"];

private _winch = _vehicle getVariable [QGVAR(winch), objNull];
if (isNull _winch) exitWith {};

private _start = _vehicle modelToWorldVisualWorld (_vehicle selectionPosition ["winch", "Memory"]);
private _isCarried = _winch isKindOf "CAManBase";
private _end = if (_isCarried) then {
    _winch modelToWorldVisualWorld (_winch selectionPosition "righthand")
} else {
    _winch modelToWorldVisualWorld (_vehicle getVariable [QGVAR(winchPoint), [0, 0, 0]])
};
private _distance = _start vectorDistance _end;
private _length = if (_isCarried) then {_distance + 0.4} else {[_vehicle, QGVAR(winchLength)] call FUNC(getLength)};
// Slack makes it sag down to the ground
private _sag = sqrt (0.375 * _distance * ((_length - _distance) max 0)) min 4;
private _from = _start;
for "_i" from 1 to WINCH_SEGMENTS do {
    private _part = _i / WINCH_SEGMENTS;
    private _to = _start vectorAdd ((_end vectorDiff _start) vectorMultiply _part) vectorDiff [0, 0, 4 * _sag * _part * (1 - _part)];
    if (_i < WINCH_SEGMENTS) then {_to set [2, (_to select 2) max (getTerrainHeightASL _to + 0.03)]};
    [[_vehicle, format ["winch_%1", _i], CABLE_MODEL, _used] call FUNC(getVisual), _from, _to] call FUNC(drawCable);
    _from = _to;
};
