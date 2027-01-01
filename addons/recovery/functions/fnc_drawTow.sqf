#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Draws the tow bar, and the cable that draws a load to it.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Names of the objects drawn in this frame, gets longer <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, []] call kolmibrem_recovery_fnc_drawTow
 *
 * Public: No
 */

params ["_vehicle", "_used"];

private _tow = _vehicle getVariable [QGVAR(tow), objNull];
if (isNull _tow) exitWith {};

private _pintle = _vehicle modelToWorldVisualWorld (_vehicle selectionPosition ["pintle", "Memory"]);
private _point = _tow modelToWorldVisualWorld (_vehicle getVariable [QGVAR(towPoint), [0, 0, 0]]);
private _way = _point vectorDiff _pintle;
private _bar = [_vehicle, "bar", TOWBAR_MODEL, _used] call FUNC(getVisual);
_bar setPosWorld _pintle;
private _forward = vectorNormalized (_way vectorMultiply -1);
_bar setVectorDirAndUp [_forward, vectorNormalized ((_forward vectorCrossProduct [0, 0, 1]) vectorCrossProduct _forward)];
// Until the load is at the bar, a cable draws it in
if (vectorMagnitude _way > BAR_LENGTH + 0.3) then {
    [[_vehicle, "draw", CABLE_MODEL, _used] call FUNC(getVisual), _pintle vectorAdd (vectorNormalized _way vectorMultiply BAR_LENGTH), _point] call FUNC(drawCable);
};
