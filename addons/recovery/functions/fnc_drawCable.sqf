#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Puts a local cable model between two points.
 *
 * Arguments:
 * 0: Cable <OBJECT>
 * 1: Start, position ASL <ARRAY>
 * 2: End, position ASL <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_cable, _start, _end] call kolmibrem_recovery_fnc_drawCable
 *
 * Public: No
 */

params ["_cable", "_start", "_end"];

private _way = _end vectorDiff _start;
private _length = vectorMagnitude _way;
if (_length < 0.01) exitWith {};
private _forward = _way vectorMultiply (1 / _length);
private _side = [_forward vectorCrossProduct [0, 0, 1], [1, 0, 0]] select (abs (_forward select 2) > 0.99);
_cable setPosWorld _start;
_cable setVectorDirAndUp [_forward, vectorNormalized (_side vectorCrossProduct _forward)];

// Sections of the model slide out of each other. Only the ones that change are touched
private _phase = (_length / CABLE_REACH) min 1;
private _last = _cable getVariable [QGVAR(phase), -1];
if (abs (_phase - _last) < 0.0001) exitWith {};
_cable setVariable [QGVAR(phase), _phase];
private _begin = 0;
{
    if (_last < 0 || {(_phase min _last) <= _x && {(_phase max _last) >= _begin}}) then {
        private _name = format ["part_%1", _forEachIndex + 1];
        _cable animate [_name, _phase, true];
        if (_forEachIndex > 0) then {_cable animate [_name + "_off", _phase, true]};
    };
    _begin = _x;
} forEach [0.0078125, 0.015625, 0.03125, 0.0625, 0.125, 0.25, 0.5, 1];
