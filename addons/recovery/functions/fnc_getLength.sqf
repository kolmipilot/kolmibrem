#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Current length of a cable that is being wound. The same on every machine without network traffic.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Variable with the length <STRING>
 *
 * Return Value:
 * Metres <NUMBER>
 *
 * Example:
 * [vehicle player, "kolmibrem_recovery_hoist"] call kolmibrem_recovery_fnc_getLength
 *
 * Public: No
 */

params ["_vehicle", "_name"];

(_vehicle getVariable [_name, [0, 0, 0, 1]]) params ["_from", "_start", "_to", "_speed"];
private _way = ((CBA_missionTime - _start) max 0) * _speed;

if (_to > _from) then {(_from + _way) min _to} else {(_from - _way) max _to}
