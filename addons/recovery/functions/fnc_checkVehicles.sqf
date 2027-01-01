#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Lets loads go that are gone, too far away or held by a wreck. Runs on the server once a second.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmibrem_recovery_fnc_checkVehicles
 *
 * Public: No
 */

GVAR(vehicles) = GVAR(vehicles) select {!isNull _x};
{
    private _vehicle = _x;
    private _isAlive = alive _vehicle;
    private _load = _vehicle getVariable [QGVAR(load), objNull];
    private _winch = _vehicle getVariable [QGVAR(winch), objNull];
    private _tow = _vehicle getVariable [QGVAR(tow), objNull];
    private _drop = {
        params ["_name", "_object", ["_text", ""]];
        _vehicle setVariable [_name, objNull, true];
        if (_object isKindOf "CAManBase") then {
            _object setVariable [QGVAR(cable), objNull, true];
        } else {
            [_vehicle, _object, false] call FUNC(connect);
        };
        if (_text isNotEqualTo "") then {[QGVAR(notify), [_text, []], crew _vehicle] call CBA_fnc_targetEvent};
        [QGVAR(limitSpeed), [_vehicle], [_vehicle]] call CBA_fnc_targetEvent;
    };

    if (!isNull _load) then {
        private _tip = _vehicle modelToWorldWorld (_vehicle selectionPosition ["boom_tip", "Memory"]);
        if (!_isAlive || {_tip distance2D getPosWorld _load > HOOK_DISTANCE + BREAK_DISTANCE}) then {[QGVAR(load), _load, LSTRING(Lost)] call _drop};
    };
    if (!isNull _winch && {[_vehicle, _winch] call FUNC(isWinchLost)}) then {
        [QGVAR(winch), _winch, [LSTRING(Lost), ""] select (_winch isKindOf "CAManBase")] call _drop;
    };
    if (!isNull _tow) then {
        private _pintle = _vehicle modelToWorldWorld (_vehicle selectionPosition ["pintle", "Memory"]);
        private _length = [_vehicle, QGVAR(towLength)] call FUNC(getLength);
        if (!_isAlive || {abs ((_pintle distance2D getPosWorld _tow) - _length) > BREAK_DISTANCE}) then {
            [QGVAR(tow), _tow, LSTRING(Lost)] call _drop;
            _vehicle animateSource ["tow_bar", 0, true];
        };
    };
} forEach GVAR(vehicles);
