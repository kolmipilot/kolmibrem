#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Tells if an object can be recovered.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Object <OBJECT>
 *
 * Return Value:
 * Can be recovered <BOOL>
 *
 * Example:
 * [vehicle player, cursorObject] call kolmibrem_recovery_fnc_isLoad
 *
 * Public: No
 */

params ["_vehicle", "_load"];

!isNull _load
&& _load isNotEqualTo _vehicle
&& {_load isKindOf "LandVehicle" || {_load isKindOf "Air"} || {_load isKindOf "Ship"} || {_load isKindOf "ThingX"}}
&& {!(_load isKindOf "ParachuteBase")}
&& {!isSimpleObject _load}
&& {isNull attachedTo _load}
&& {getMass _load > 100}
&& {isNull (_load getVariable [QGVAR(holder), objNull]) || {(_load getVariable QGVAR(holder)) isEqualTo _vehicle}}
