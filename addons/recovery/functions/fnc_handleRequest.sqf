#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Does a recovery action if it is possible. Runs on the server.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Unit <OBJECT>
 * 2: Action, see fnc_addActions <STRING>
 * 3: Object or number the action needs <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, player, "craneOn", objNull] call kolmibrem_recovery_fnc_handleRequest
 *
 * Public: No
 */

params ["_vehicle", "_unit", "_action", "_argument"];

private _object = if (_argument isEqualType objNull) then {_argument} else {objNull};
if !([_vehicle, _unit, _action, _object] call FUNC(canDo)) exitWith {};

private _notify = {
    params ["_text", ["_values", []]];
    [QGVAR(notify), [_text, _values], [_unit]] call CBA_fnc_targetEvent;
};
private _setSpade = {
    params ["_position"];
    _vehicle setVariable [QGVAR(spade), _position, true];
    _vehicle animateSource ["spade", SPADE_PHASES select _position];
};

if (_action in CRANE_ACTIONS) exitWith {
    [_vehicle, _unit, _action, _argument] call FUNC(handleCrane);
    [QGVAR(limitSpeed), [_vehicle], [_vehicle]] call CBA_fnc_targetEvent;
};

switch (_action) do {
    case "spadeDown": {[SPADE_CARRY] call _setSpade};
    case "spadeUp": {[SPADE_UP] call _setSpade};
    case "winchTake": {
        _vehicle setVariable [QGVAR(winch), _unit, true];
        _unit setVariable [QGVAR(cable), _vehicle, true];
    };
    case "winchDrop": {
        _vehicle setVariable [QGVAR(winch), objNull, true];
        _unit setVariable [QGVAR(cable), objNull, true];
    };
    case "winchAttach": {
        // The end of the load that is nearer to the winch
        private _origin = _vehicle modelToWorldWorld (_vehicle selectionPosition ["winch", "Memory"]);
        private _sides = ["front", "rear"] apply {
            private _point = [_object, _x] call FUNC(getPoint);
            [_origin vectorDistance (_object modelToWorldWorld _point), _x, _point]
        };
        _sides sort true;
        (_sides select 0) params ["_distance", "_side", "_point"];
        _unit setVariable [QGVAR(cable), objNull, true];
        _vehicle setVariable [QGVAR(winchPoint), _point, true];
        _vehicle setVariable [QGVAR(winch), _object, true];
        [_vehicle, QGVAR(winchLength), _distance + 0.3, 1, _distance + 0.3] call FUNC(setLength);
        [_vehicle, _object, true] call FUNC(connect);
    };
    case "winchDetach": {
        private _winch = _vehicle getVariable [QGVAR(winch), objNull];
        _vehicle setVariable [QGVAR(winch), objNull, true];
        [_vehicle, _winch, false] call FUNC(connect);
    };
    case "winchIn": {
        // Slack comes in first, at once
        private _winch = _vehicle getVariable [QGVAR(winch), objNull];
        private _origin = _vehicle modelToWorldWorld (_vehicle selectionPosition ["winch", "Memory"]);
        private _distance = _origin vectorDistance (_winch modelToWorldWorld (_vehicle getVariable [QGVAR(winchPoint), [0, 0, 0]]));
        private _length = _distance min ([_vehicle, QGVAR(winchLength)] call FUNC(getLength));
        [_vehicle, QGVAR(winchLength), WINCH_MIN min _length, GVAR(winchSpeed), _length] call FUNC(setLength);
    };
    case "winchOut": {[_vehicle, QGVAR(winchLength), GVAR(winchReach), WINCH_SPEED_OUT] call FUNC(setLength)};
    case "winchStop": {
        [_vehicle, QGVAR(winchLength), [_vehicle, QGVAR(winchLength)] call FUNC(getLength), GVAR(winchSpeed)] call FUNC(setLength);
    };
    case "hitch": {
        private _tow = [_vehicle, "tow"] call FUNC(findLoad);
        private _pintle = _vehicle modelToWorldWorld (_vehicle selectionPosition ["pintle", "Memory"]);
        private _sides = ["front", "rear"] apply {
            private _point = [_tow, _x] call FUNC(getPoint);
            [_pintle distance2D (_tow modelToWorldWorld _point), _x, _point]
        };
        _sides sort true;
        (_sides select 0) params ["", "_side", "_point"];
        // The winch lets go, from here on the bar holds the load
        if ((_vehicle getVariable [QGVAR(winch), objNull]) isEqualTo _tow) then {
            _vehicle setVariable [QGVAR(winch), objNull, true];
        };
        _vehicle setVariable [QGVAR(towPoint), _point, true];
        _vehicle setVariable [QGVAR(tow), _tow, true];
        [_vehicle, QGVAR(towLength), BAR_LENGTH + abs (_point select 1), TOW_EASE, _pintle distance2D (getPosWorld _tow)] call FUNC(setLength);
        _vehicle animateSource ["tow_bar", 1, true];
        [_vehicle, _tow, true] call FUNC(connect);
        [LSTRING(Hitched), [getText (configOf _tow >> "displayName")]] call _notify;
    };
    case "unhitch": {
        private _tow = _vehicle getVariable [QGVAR(tow), objNull];
        _vehicle setVariable [QGVAR(tow), objNull, true];
        _vehicle animateSource ["tow_bar", 0, true];
        [_vehicle, _tow, false] call FUNC(connect);
    };
};
[QGVAR(limitSpeed), [_vehicle], [_vehicle]] call CBA_fnc_targetEvent;
