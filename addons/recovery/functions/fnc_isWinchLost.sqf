#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Checks if the winch cable has to come off: too long, or the vehicle or the person with the hook is out of action.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Person who carries the hook, or load on the cable <OBJECT>
 *
 * Return Value:
 * Cable comes off <BOOL>
 *
 * Example:
 * [vehicle player, cursorObject] call kolmibrem_recovery_fnc_isWinchLost
 *
 * Public: No
 */

params ["_vehicle", "_winch"];

if (!alive _vehicle) exitWith {true};
if (_winch isKindOf "CAManBase") exitWith {
    !alive _winch || {!isNull objectParent _winch} || {_winch distance _vehicle > GVAR(winchReach)} || {lifeState _winch isEqualTo "INCAPACITATED"}
};

private _origin = _vehicle modelToWorldWorld (_vehicle selectionPosition ["winch", "Memory"]);
private _point = _winch modelToWorldWorld (_vehicle getVariable [QGVAR(winchPoint), [0, 0, 0]]);
(_origin vectorDistance _point) - ([_vehicle, QGVAR(winchLength)] call FUNC(getLength)) > BREAK_DISTANCE * 2
