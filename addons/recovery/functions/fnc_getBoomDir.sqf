#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Compass direction the crane points to, without the constant angle of its rest: the direction of the vehicle and how far
 * the crane is turned.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * Direction in degrees <NUMBER>
 *
 * Example:
 * [vehicle player] call kolmibrem_recovery_fnc_getBoomDir
 *
 * Public: No
 */

params ["_vehicle"];

getDir _vehicle + 360 * (_vehicle animationSourcePhase "crane_turn")
