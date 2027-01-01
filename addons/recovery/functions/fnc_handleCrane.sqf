#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Does an action of the crane. Part of fnc_handleRequest, which has checked that it is possible. Runs on the server.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Unit <OBJECT>
 * 2: Action, see CRANE_ACTIONS <STRING>
 * 3: Object or number the action needs <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, player, "turnLeft", objNull] call kolmibrem_recovery_fnc_handleCrane
 *
 * Public: No
 */

params ["_vehicle", "_unit", "_action", "_argument"];

private _notify = {
    params ["_text", ["_values", []]];
    [QGVAR(notify), [_text, _values], [_unit]] call CBA_fnc_targetEvent;
};
private _setSpade = {
    params ["_position"];
    _vehicle setVariable [QGVAR(spade), _position, true];
    _vehicle animateSource ["spade", SPADE_PHASES select _position];
};
private _setTurn = {
    params ["_phase"];
    _vehicle setVariable [QGVAR(turnTo), _phase, true];
    _vehicle animateSource ["crane_turn", _phase, [LOADED_SPEED, 1] select (isNull (_vehicle getVariable [QGVAR(load), objNull]))];
};
private _setBoom = {
    params ["_phase"];
    _vehicle setVariable [QGVAR(boomTo), _phase, true];
    _vehicle animateSource ["boom", _phase, [LOADED_SPEED, 1] select (isNull (_vehicle getVariable [QGVAR(load), objNull]))];
};
private _mode = _vehicle getVariable [QGVAR(mode), CRANE_OFF];
private _load = _vehicle getVariable [QGVAR(load), objNull];
private _limit = [GVAR(maxLoad), GVAR(maxLoadHeavy)] select (_mode isEqualTo CRANE_HEAVY);
private _hoistSpeed = [HOIST_SPEED, HOIST_SPEED_HEAVY] select (_mode isEqualTo CRANE_HEAVY);

switch (_action) do {
    case "craneOn": {
        if (!isNull _load && {getMass _load > GVAR(maxLoad) * 1000}) exitWith {
            [LSTRING(TooHeavy), [round (getMass _load / 100) / 10, GVAR(maxLoad)]] call _notify;
        };
        if (_mode isEqualTo CRANE_HEAVY) then {[SPADE_UP] call _setSpade};
        if (_mode isEqualTo CRANE_OFF) then {[_vehicle, QGVAR(hoist), HOIST_REST, HOIST_SPEED, HOIST_MIN] call FUNC(setLength)};
        _vehicle setVariable [QGVAR(mode), CRANE_ON, true];
        if (_mode isEqualTo CRANE_OFF) then {[BOOM_PHASE] call _setBoom};
    };
    case "craneHeavy": {
        [SPADE_DUG] call _setSpade;
        if (_mode isEqualTo CRANE_OFF) then {[_vehicle, QGVAR(hoist), HOIST_REST, HOIST_SPEED, HOIST_MIN] call FUNC(setLength)};
        _vehicle setVariable [QGVAR(mode), CRANE_HEAVY, true];
        if (_mode isEqualTo CRANE_OFF) then {[BOOM_PHASE] call _setBoom};
    };
    case "craneOff": {
        if (_mode isEqualTo CRANE_HEAVY) then {[SPADE_UP] call _setSpade};
        [_vehicle, QGVAR(hoist), HOIST_MIN, 1] call FUNC(setLength);
        _vehicle setVariable [QGVAR(mode), CRANE_OFF, true];
        // First back over the engine, then down
        [BOOM_LOW max (_vehicle animationSourcePhase "boom")] call _setBoom;
        [0] call _setTurn;
        [{
            params ["_vehicle"];
            !alive _vehicle || {_vehicle getVariable [QGVAR(mode), CRANE_OFF] isNotEqualTo CRANE_OFF}
            || {abs (_vehicle animationSourcePhase "crane_turn") < CRANE_STOWED}
        }, {
            params ["_vehicle"];
            if (!alive _vehicle || {_vehicle getVariable [QGVAR(mode), CRANE_OFF] isNotEqualTo CRANE_OFF}) exitWith {};
            _vehicle setVariable [QGVAR(boomTo), 0, true];
            _vehicle animateSource ["boom", 0];
        }, [_vehicle], FOLD_TIME] call CBA_fnc_waitUntilAndExecute;
    };
    case "hook": {
        _load = [_vehicle, "crane"] call FUNC(findLoad);
        if (getMass _load > _limit * 1000) exitWith {
            private _text = [LSTRING(TooHeavy), LSTRING(TooHeavy_Heavy)] select (_mode isEqualTo CRANE_HEAVY);
            [_text, [round (getMass _load / 100) / 10, _limit]] call _notify;
        };
        // The cable reaches down to the load and is not tight yet
        private _tip = _vehicle modelToWorldWorld (_vehicle selectionPosition ["boom_tip", "Memory"]);
        private _point = [_load, "top"] call FUNC(getPoint);
        private _top = _load modelToWorldWorld _point;
        private _length = (_tip select 2) - (_top select 2) - HOOK_HEIGHT - SLING_HEIGHT;
        if (_length < HOIST_MIN) exitWith {
            [LSTRING(TooHigh)] call _notify;
        };
        // A long load hangs across the boom. Every load turns with the crane
        (0 boundingBoxReal _load) params ["_min", "_max"];
        private _turn = (getDir _load) - ([_vehicle] call FUNC(getBoomDir));
        private _isLong = ((_max select 1) - (_min select 1)) > 4.5;
        if (_isLong) then {
            _turn = [270, 90] select (((_turn + 720) % 360) < 180);
        };
        _vehicle setVariable [QGVAR(loadPoint), _point, true];
        _vehicle setVariable [QGVAR(loadTurn), _turn, true];
        _vehicle setVariable [QGVAR(load), _load, true];
        // What still moves goes on at the speed for a load
        [_vehicle getVariable [QGVAR(turnTo), 0]] call _setTurn;
        [_vehicle getVariable [QGVAR(boomTo), BOOM_PHASE]] call _setBoom;
        [_vehicle, QGVAR(hoist), _length min HOIST_MAX, HOIST_SPEED, _length min HOIST_MAX] call FUNC(setLength);
        [_vehicle, _load, true] call FUNC(connect);
        [LSTRING(Hooked), [getText (configOf _load >> "displayName"), round (getMass _load / 100) / 10]] call _notify;
    };
    case "unhook": {
        _vehicle setVariable [QGVAR(load), objNull, true];
        [_vehicle, _load, false] call FUNC(connect);
        [_vehicle, QGVAR(hoist), HOIST_REST, HOIST_SPEED * 2] call FUNC(setLength);
    };
    case "hoistUp";
    case "hoistDown": {
        private _end = [HOIST_MIN, HOIST_MAX] select (_action isEqualTo "hoistDown");
        // A number moves the hook only by this much
        if (_argument isEqualType 0) then {
            private _target = (_vehicle getVariable [QGVAR(hoist), [0, 0, HOIST_REST, 1]]) select 2;
            _end = HOIST_MIN max ((_target + _argument) min HOIST_MAX);
        };
        [_vehicle, QGVAR(hoist), _end, _hoistSpeed] call FUNC(setLength);
    };
    case "hoistStop": {
        [_vehicle, QGVAR(hoist), [_vehicle, QGVAR(hoist)] call FUNC(getLength), _hoistSpeed] call FUNC(setLength);
    };
    case "turnLeft": {[CRANE_LEFT] call _setTurn};
    case "turnRight": {[CRANE_RIGHT] call _setTurn};
    case "turnStop": {[_vehicle animationSourcePhase "crane_turn"] call _setTurn};
    case "boomUp": {[1] call _setBoom};
    case "boomDown": {[BOOM_LOW] call _setBoom};
    case "boomStop": {[_vehicle animationSourcePhase "boom"] call _setBoom};
};
