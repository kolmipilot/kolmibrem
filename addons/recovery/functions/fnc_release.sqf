#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lets the wheels of a load turn freely and keeps it from hitting the vehicle that holds it. Runs on every machine.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Load <OBJECT>
 * 2: Load is held <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, cursorObject, true] call kolmibrem_recovery_fnc_release
 *
 * Public: No
 */

params ["_vehicle", "_load", "_isHeld"];

if (_isHeld) then {
    _load disableCollisionWith _vehicle;
    _vehicle disableCollisionWith _load;
} else {
    _load enableCollisionWith _vehicle;
    _vehicle enableCollisionWith _load;
};
if (local _load) then {
    _load disableBrakes _isHeld;
    _load awake true;
};
