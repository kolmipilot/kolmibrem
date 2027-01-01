#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Removes the local cables, hook and tow bar of a vehicle.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player] call kolmibrem_recovery_fnc_clearVisuals
 *
 * Public: No
 */

params ["_vehicle"];

{deleteVehicle _y} forEach (_vehicle getVariable [QGVAR(visuals), createHashMap]);
_vehicle setVariable [QGVAR(visuals), createHashMap];
