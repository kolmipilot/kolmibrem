#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Turns a load a little towards a direction and a slope. Must run where the load is local.
 * Turning it with setVectorDirAndUp every frame would hold it in place, so this only sets how fast it turns.
 *
 * Arguments:
 * 0: Load <OBJECT>
 * 1: Direction in degrees <NUMBER>
 * 2: Up vector <ARRAY>
 * 3: Degrees per second <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject, 90, [0, 0, 1], 20] call kolmibrem_recovery_fnc_turnLoad
 *
 * Public: No
 */

params ["_load", "_direction", "_up", "_rate"];

private _current = getDir _load;
private _turn = (_direction - _current + 540) % 360 - 180;
private _yaw = rad (-_rate max (_turn * 2 min _rate));
private _tilt = (vectorUp _load vectorCrossProduct _up) vectorMultiply 2; // Right-handed, the command turns the other way
_load setAngularVelocity [-(_tilt select 0), -(_tilt select 1), _yaw];
