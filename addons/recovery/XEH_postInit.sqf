#include "script_component.hpp"
#include "\a3\ui_f\hpp\defineDIKCodes.inc"

GVAR(isCtrlDown) = false;

[QGVAR(notify), LINKFUNC(notify)] call CBA_fnc_addEventHandler;
[QGVAR(release), LINKFUNC(release)] call CBA_fnc_addEventHandler;
[QGVAR(limitSpeed), LINKFUNC(limitSpeed)] call CBA_fnc_addEventHandler; // Raised where the vehicle is local

if (isServer) then {
    [QGVAR(request), LINKFUNC(handleRequest)] call CBA_fnc_addEventHandler;
    [LINKFUNC(checkVehicles), 1] call CBA_fnc_addPerFrameHandler;
};

[LINKFUNC(simulate)] call CBA_fnc_addPerFrameHandler;

["Tank", "init", {
    params ["_vehicle"];
    if (getNumber (configOf _vehicle >> QGVAR(enabled)) isNotEqualTo 1) exitWith {};
    GVAR(vehicles) pushBackUnique _vehicle;
    if (hasInterface) then {[_vehicle] call FUNC(addActions)};
}, true, [], true] call CBA_fnc_addClassEventHandler;

// A new driver on another machine takes over the vehicle
["Tank", "Local", {
    params ["_vehicle", "_isLocal"];
    if (_isLocal && {_vehicle in GVAR(vehicles)}) then {[_vehicle] call FUNC(limitSpeed)};
}] call CBA_fnc_addClassEventHandler;

["Tank", "Deleted", {
    params ["_vehicle"];
    if !(_vehicle in GVAR(vehicles)) exitWith {};
    // It exists until the next frame. Left in the list, it would get its hook and cables drawn again and nothing would remove them
    GVAR(vehicles) = GVAR(vehicles) - [_vehicle];
    [_vehicle] call FUNC(clearVisuals);
    {
        private _load = _vehicle getVariable [_x, objNull];
        if (!isNull _load && {!(_load isKindOf "CAManBase")}) then {[_vehicle, _load, false] call FUNC(release)};
    } forEach [QGVAR(load), QGVAR(winch), QGVAR(tow)];
}] call CBA_fnc_addClassEventHandler;

if (hasInterface) then {
    [LINKFUNC(updateVisuals)] call CBA_fnc_addPerFrameHandler;
    ["unit", {params ["_unit"]; [_unit] call FUNC(addUnitActions)}, true] call CBA_fnc_addPlayerEventHandler;

    // Hold a key: the first of its actions that is possible starts, and stops again when the key goes up
    GVAR(startKey) = {
        private _unit = call CBA_fnc_currentUnit;
        private _vehicle = vehicle _unit;
        if !(_vehicle in GVAR(vehicles)) exitWith {false};
        private _index = _this findIf {[_vehicle, _unit, _x] call FUNC(canDo)};
        if (_index isEqualTo -1) exitWith {false};
        [_vehicle, _unit, _this select _index] call FUNC(request);
        true
    };
    private _category = [LELSTRING(Main,ModName), LLSTRING(DisplayName)];
    {
        _x params ["_name", "_title", "_tooltip", "_key", "_start", "_stop"];
        [_category, _name, [_title, _tooltip], _start, _stop, [_key, [false, false, false]], false] call CBA_fnc_addKeybind;
    } forEach [
        [QGVAR(keyUp), LLSTRING(KeyUp), LLSTRING(Key_Tooltip), DIK_PGUP, {["hoistUp", "winchIn"] call GVAR(startKey)}, {["hoistStop", "winchStop"] call GVAR(startKey)}],
        [QGVAR(keyDown), LLSTRING(KeyDown), LLSTRING(Key_Tooltip), DIK_PGDN, {["hoistDown", "winchOut"] call GVAR(startKey)}, {["hoistStop", "winchStop"] call GVAR(startKey)}],
        [QGVAR(keyLeft), LLSTRING(KeyLeft), LLSTRING(KeyTurn_Tooltip), DIK_HOME, {["turnLeft"] call GVAR(startKey)}, {["turnStop"] call GVAR(startKey)}],
        [QGVAR(keyRight), LLSTRING(KeyRight), LLSTRING(KeyTurn_Tooltip), DIK_END, {["turnRight"] call GVAR(startKey)}, {["turnStop"] call GVAR(startKey)}],
        [QGVAR(keyBoomUp), LLSTRING(KeyBoomUp), LLSTRING(KeyBoom_Tooltip), DIK_INSERT, {["boomUp"] call GVAR(startKey)}, {["boomStop"] call GVAR(startKey)}],
        [QGVAR(keyBoomDown), LLSTRING(KeyBoomDown), LLSTRING(KeyBoom_Tooltip), DIK_DELETE, {["boomDown"] call GVAR(startKey)}, {["boomStop"] call GVAR(startKey)}]
    ];

    // Ctrl and the mouse wheel move the hook in small steps
    [{!isNull findDisplay 46}, {
        findDisplay 46 displayAddEventHandler ["MouseZChanged", {
            params ["", "_scroll"];
            if (!GVAR(isCtrlDown)) exitWith {false};
            private _unit = call CBA_fnc_currentUnit;
            private _vehicle = vehicle _unit;
            if !(_vehicle in GVAR(vehicles)) exitWith {false};
            if !([_vehicle, _unit, "hoistUp"] call FUNC(canDo)) exitWith {false};
            [_vehicle, _unit, "hoistUp", [HOIST_STEP, -HOIST_STEP] select (_scroll > 0)] call FUNC(request);
            true
        }];
        findDisplay 46 displayAddEventHandler ["KeyDown", {
            params ["", "_key", "", "_isCtrl"];
            GVAR(isCtrlDown) = _isCtrl || {_key in [DIK_LCONTROL, DIK_RCONTROL]};
            false
        }];
        findDisplay 46 displayAddEventHandler ["KeyUp", {
            params ["", "_key", "", "_isCtrl"];
            GVAR(isCtrlDown) = _isCtrl && {!(_key in [DIK_LCONTROL, DIK_RCONTROL])};
            false
        }];
    }] call CBA_fnc_waitUntilAndExecute;
};
