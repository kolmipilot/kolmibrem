#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Asks the server for a recovery action.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Unit <OBJECT>
 * 2: Action, see fnc_addActions <STRING>
 * 3: Object or number the action needs <ANY> (default: objNull)
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, player, "craneOn"] call kolmibrem_recovery_fnc_request
 *
 * Public: No
 */

params ["_vehicle", "_unit", "_action", ["_argument", objNull]];

[QGVAR(request), [_vehicle, _unit, _action, _argument]] call CBA_fnc_serverEvent;
