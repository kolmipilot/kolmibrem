#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Limits the speed of a vehicle to what it is doing. Must run where the vehicle is local.
 * The engine's limiter only affects player drivers, in heavy mode fnc_simulate holds the vehicle as well.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player] call kolmibrem_recovery_fnc_limitSpeed
 *
 * Public: No
 */

params ["_vehicle"];

if (!local _vehicle) exitWith {};

private _limit = 0; // Turns the limiter off
if (!isNull (_vehicle getVariable [QGVAR(tow), objNull])) then {_limit = GVAR(towSpeed)};
if (!isNull (_vehicle getVariable [QGVAR(load), objNull])) then {_limit = GVAR(craneSpeed)};
if (_vehicle getVariable [QGVAR(spade), SPADE_UP] isEqualTo SPADE_DUG) then {_limit = -1}; // Cannot drive forward
_vehicle setCruiseControl [_limit, false];
