#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Tells if an action of the crane is possible. Part of fnc_canDo, which has checked who asks.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Action, see CRANE_ACTIONS <STRING>
 *
 * Return Value:
 * Possible <BOOL>
 *
 * Example:
 * [vehicle player, "turnLeft"] call kolmibrem_recovery_fnc_canMoveCrane
 *
 * Public: No
 */

params ["_vehicle", "_action"];

private _mode = _vehicle getVariable [QGVAR(mode), CRANE_OFF];
private _load = _vehicle getVariable [QGVAR(load), objNull];
private _isOn = _mode isNotEqualTo CRANE_OFF;
private _isWhole = _vehicle getHitPointDamage "HitBoom" < BOOM_MAX_DAMAGE;
private _boom = _vehicle animationSourcePhase "boom";
private _turn = _vehicle animationSourcePhase "crane_turn";

switch (_action) do {
    case "craneOn": {_mode isNotEqualTo CRANE_ON && _isWhole};
    case "craneHeavy": {
        _mode isNotEqualTo CRANE_HEAVY && _isWhole
        && {vectorMagnitude velocity _vehicle < 0.6}
        && {isNull (_vehicle getVariable [QGVAR(tow), objNull])}
    };
    case "craneOff": {_isOn && {isNull _load}};
    case "hook": {_isOn && {isNull _load} && {_boom > BOOM_LOW - 0.02} && {!isNull ([_vehicle, "crane"] call FUNC(findLoad))}};
    case "unhook": {!isNull _load && {isTouchingGround _load || {getPosATL _load select 2 < 1}}};
    case "hoistUp";
    case "hoistDown": {_isOn};
    case "hoistStop": {_isOn && {[_vehicle, QGVAR(hoist)] call FUNC(getLength) isNotEqualTo ((_vehicle getVariable [QGVAR(hoist), [0, 0, 0]]) select 2)}};
    case "turnLeft": {_isOn && _isWhole && {_boom > BOOM_LOW - 0.01} && {_turn > CRANE_LEFT + 0.001}};
    case "turnRight": {_isOn && _isWhole && {_boom > BOOM_LOW - 0.01} && {_turn < CRANE_RIGHT - 0.001}};
    case "turnStop": {_isOn && {abs (_turn - (_vehicle getVariable [QGVAR(turnTo), 0])) > 0.001}};
    case "boomUp": {_isOn && _isWhole && {_boom < 0.999}};
    case "boomDown": {_isOn && _isWhole && {_boom > BOOM_LOW + 0.001}};
    case "boomStop": {_isOn && {abs (_boom - (_vehicle getVariable [QGVAR(boomTo), 0])) > 0.001}};
    default {false};
}
