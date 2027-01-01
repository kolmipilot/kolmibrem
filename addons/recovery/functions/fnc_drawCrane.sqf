#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Draws the hook of the raised boom with its falls and the slings of the load.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Names of the objects drawn in this frame, gets longer <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, []] call kolmibrem_recovery_fnc_drawCrane
 *
 * Public: No
 */

params ["_vehicle", "_used"];

if (_vehicle animationSourcePhase "boom" <= 0.03) exitWith {};

private _load = _vehicle getVariable [QGVAR(load), objNull];

// The hook hangs down, or over the load
private _tip = _vehicle modelToWorldVisualWorld (_vehicle selectionPosition ["boom_tip", "Memory"]);
private _hook = _tip vectorDiff [0, 0, [_vehicle, QGVAR(hoist)] call FUNC(getLength)];
if (!isNull _load) then {
    private _top = _load modelToWorldVisualWorld (_vehicle getVariable [QGVAR(loadPoint), [0, 0, 0]]);
    _hook = _top vectorAdd [0, 0, HOOK_HEIGHT + SLING_HEIGHT];
    (0 boundingBoxReal _load) params ["_min", "_max"];
    private _eye = _top vectorAdd [0, 0, SLING_HEIGHT];
    private _height = (_min select 2) + 0.55 * ((_max select 2) - (_min select 2));
    {
        _x params ["_right", "_forward"];
        private _corner = [
            0.36 * _right * ((_max select 0) - (_min select 0)),
            ((_max select 1) + (_min select 1)) / 2 + 0.3 * _forward * ((_max select 1) - (_min select 1)),
            _height
        ];
        [[_vehicle, format ["sling_%1", _forEachIndex], CABLE_MODEL, _used] call FUNC(getVisual), _eye, _load modelToWorldVisualWorld _corner] call FUNC(drawCable);
    } forEach [[-1, -1], [-1, 1], [1, -1], [1, 1]];
};
private _block = [_vehicle, "hook", HOOK_MODEL, _used] call FUNC(getVisual);
_block setPosWorld _hook;
private _direction = [_vehicle] call FUNC(getBoomDir);
_block setVectorDirAndUp [[sin _direction, cos _direction, 0], [0, 0, 1]];
private _right = [0.07 * cos _direction, -0.07 * sin _direction, 0];
{
    [[_vehicle, format ["fall_%1", _x], CABLE_MODEL, _used] call FUNC(getVisual), _tip vectorAdd (_right vectorMultiply _x), _hook vectorAdd (_right vectorMultiply _x) vectorDiff [0, 0, 0.2]] call FUNC(drawCable);
} forEach [-1, 1];
