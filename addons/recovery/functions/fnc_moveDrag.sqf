#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves a load over the ground for one frame, along the slope. Must run where the load is local.
 *
 * Arguments:
 * 0: Load <OBJECT>
 * 1: Velocity without height <ARRAY>
 * 2: Direction the load turns to in degrees <NUMBER>
 * 3: Degrees per second <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject, [0, 1, 0], 0, 20] call kolmibrem_recovery_fnc_moveDrag
 *
 * Public: No
 */

params ["_load", "_velocity", "_direction", "_rate"];

private _position = getPosWorld _load;
private _isAfloat = surfaceIsWater _position && {_position select 2 < 1.5};
private _normal = [surfaceNormal _position, [0, 0, 1]] select _isAfloat;

// How far the load is over the height at which it stands. A ray, because roads and bridges lie over the terrain
private _hits = lineIntersectsSurfaces [
    _position vectorAdd [0, 0, 0.5], _position vectorAdd [0, 0, -8],
    _load, _load getVariable [QGVAR(holder), objNull], true, 1, "GEOM", "NONE"
];
private _over = 8;
if (_hits isNotEqualTo []) then {
    _hits select 0 params ["_ground", "_groundNormal"];
    _over = (_position select 2) - (_ground select 2);
    if (!_isAfloat && {_groundNormal select 2 > 0.8}) then {_normal = _groundNormal};
};
private _rest = _load getVariable [QGVAR(restHeight), -1];
if (_rest < 0) then { // Set at the first move, while the load still stands on its own
    _rest = [_over, 0] select (_over > 4);
    _load setVariable [QGVAR(restHeight), _rest, true];
};
_over = _over - _rest;
[_load, _direction, _normal, _rate] call FUNC(turnLoad);

// The height of the way follows from the slope. Above the ground only gravity may move the load up or down:
// holding it at the height of the slope there would let it fly behind the vehicle
private _slope = -((_velocity select 0) * (_normal select 0) + (_velocity select 1) * (_normal select 1)) / ((_normal select 2) max 0.3);
private _height = (velocity _load select 2) min (_slope + 0.2);
if (_over < -0.06) then {_height = _height max (_slope + ((-0.06 - _over) min 0.3))};
if (_isAfloat) then {_height = velocity _load select 2};
_load setVelocity [_velocity select 0, _velocity select 1, _height];
