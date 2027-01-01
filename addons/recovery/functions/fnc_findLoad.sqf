#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds the nearest object under the hook or behind the pintle.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: "crane" or "tow" <STRING>
 *
 * Return Value:
 * Load, null if there is none <OBJECT>
 *
 * Example:
 * [vehicle player, "crane"] call kolmibrem_recovery_fnc_findLoad
 *
 * Public: No
 */

params ["_vehicle", "_kind"];

private _isCrane = _kind isEqualTo "crane";
private _center = _vehicle modelToWorld (_vehicle selectionPosition [["pintle", "boom_tip"] select _isCrane, "Memory"]);
private _reach = [TOW_DISTANCE, HOOK_DISTANCE] select _isCrane;
private _loads = [];
{
    private _load = _x;
    if ([_vehicle, _load] call FUNC(isLoad)) then {
        private _points = [["front", "rear"], ["top"]] select _isCrane;
        private _distance = selectMin (_points apply {_center distance2D (_load modelToWorld ([_load, _x] call FUNC(getPoint)))});
        // Only what is behind the vehicle can be towed
        if (_distance < _reach && {_isCrane || {(_vehicle worldToModel (getPosATL _load)) select 1 < -4}}) then {
            _loads pushBack [_distance, _load];
        };
    };
} forEach (nearestObjects [_center, ["LandVehicle", "Air", "Ship", "ThingX"], _reach + 12]);

if (_loads isEqualTo []) exitWith {objNull};
_loads sort true;
_loads select 0 select 1
