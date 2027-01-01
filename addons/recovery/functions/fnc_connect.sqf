#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Prepares a load for being moved, or gives it back to the game. Runs on the server.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Load <OBJECT>
 * 2: Connect <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, cursorObject, true] call kolmibrem_recovery_fnc_connect
 *
 * Public: No
 */

params ["_vehicle", "_load", "_isConnected"];

if (isNull _load) exitWith {};

// One load can hang on the winch while it is hitched or hooked up, so it is only free when nothing holds it any more
private _isHeld = _load in [
    _vehicle getVariable [QGVAR(load), objNull],
    _vehicle getVariable [QGVAR(winch), objNull],
    _vehicle getVariable [QGVAR(tow), objNull]
];
_load setVariable [QGVAR(holder), [objNull, _vehicle] select _isHeld, true];

// Both vehicles on one machine move together without delay. A load with a player at the wheel stays with the player
if (_isConnected && isMultiplayer && {crew _load findIf {alive _x} isEqualTo -1} && {owner _load isNotEqualTo owner _vehicle}) then {
    _load setOwner owner _vehicle;
};
if (!_isHeld) then {_load setVariable [QGVAR(restHeight), nil, true]};
[QGVAR(release), [_vehicle, _load, _isHeld]] call CBA_fnc_globalEvent;
