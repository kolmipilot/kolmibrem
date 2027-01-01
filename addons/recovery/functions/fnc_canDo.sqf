#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Tells if a recovery action is possible. Clients ask before they show it, the server before it does it.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Unit <OBJECT>
 * 2: Action, see fnc_addActions <STRING>
 * 3: Object the action is used on <OBJECT> (default: objNull)
 *
 * Return Value:
 * Possible <BOOL>
 *
 * Example:
 * [vehicle player, player, "craneOn"] call kolmibrem_recovery_fnc_canDo
 *
 * Public: No
 */

params ["_vehicle", "_unit", "_action", ["_object", objNull]];

if (!alive _vehicle || {!alive _unit}) exitWith {false};

private _isCrew = _unit in _vehicle;
private _mode = _vehicle getVariable [QGVAR(mode), CRANE_OFF];
private _spade = _vehicle getVariable [QGVAR(spade), SPADE_UP];
private _winch = _vehicle getVariable [QGVAR(winch), objNull];
private _tow = _vehicle getVariable [QGVAR(tow), objNull];
private _isSlow = vectorMagnitude velocity _vehicle < 0.6;
private _isNear = {
    params ["_point"];
    isNull objectParent _unit && {_unit distance (_vehicle modelToWorld (_vehicle selectionPosition [_point, "Memory"])) < HAND_DISTANCE}
};
private _isAtLoad = {
    isNull objectParent _unit && {_unit distance (_winch modelToWorld (_vehicle getVariable [QGVAR(winchPoint), [0, 0, 0]])) < HAND_DISTANCE}
};

// The crane and the spade are worked only from inside
if (!_isCrew && {_action in (CRANE_ACTIONS + ["spadeDown", "spadeUp"])}) exitWith {false};
if (_action in CRANE_ACTIONS) exitWith {[_vehicle, _action] call FUNC(canMoveCrane)};

switch (_action) do {
    case "spadeDown": {_spade isEqualTo SPADE_UP};
    case "spadeUp": {_spade isEqualTo SPADE_CARRY};
    case "winchTake": {["winch"] call _isNear && {isNull _winch} && {isNull (_unit getVariable [QGVAR(cable), objNull])}};
    case "winchDrop": {_winch isEqualTo _unit};
    case "winchAttach": {_winch isEqualTo _unit && {[_vehicle, _object] call FUNC(isLoad)} && {isNull objectParent _unit}};
    case "winchDetach": {
        !isNull _winch && {!(_winch isKindOf "CAManBase")}
        && {_isCrew || {["winch"] call _isNear} || {call _isAtLoad}}
    };
    case "winchIn";
    case "winchOut": {_isCrew && {!isNull _winch} && {!(_winch isKindOf "CAManBase")}};
    case "winchStop": {_isCrew && {!isNull _winch} && {[_vehicle, QGVAR(winchLength)] call FUNC(getLength) isNotEqualTo ((_vehicle getVariable [QGVAR(winchLength), [0, 0, 0]]) select 2)}};
    case "hitch": {
        isNull _tow && _isSlow && _mode isNotEqualTo CRANE_HEAVY && {_isCrew || {["pintle"] call _isNear}}
        && {!isNull ([_vehicle, "tow"] call FUNC(findLoad))}
    };
    case "unhitch": {!isNull _tow && _isSlow && {_isCrew || {["pintle"] call _isNear}}};
    default {false};
}
