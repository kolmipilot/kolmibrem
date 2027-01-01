#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds the CBA settings.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmibrem_recovery_fnc_initSettings
 *
 * Public: No
 */

{
    _x params ["_name", "_title", "_tooltip", "_range"];
    [_name, "SLIDER", [_title, _tooltip], [LELSTRING(Main,ModName), LLSTRING(DisplayName)], _range, 1] call CBA_fnc_addSetting;
} forEach [
    [QGVAR(maxLoad), LLSTRING(MaxLoad), LLSTRING(MaxLoad_Tooltip), [1, 40, 12, 0]],
    [QGVAR(maxLoadHeavy), LLSTRING(MaxLoadHeavy), LLSTRING(MaxLoadHeavy_Tooltip), [5, 100, 19, 0]],
    [QGVAR(craneSpeed), LLSTRING(CraneSpeed), LLSTRING(CraneSpeed_Tooltip), [3, 40, 12, 0]],
    [QGVAR(towSpeed), LLSTRING(TowSpeed), LLSTRING(TowSpeed_Tooltip), [5, 50, 30, 0]],
    [QGVAR(winchSpeed), LLSTRING(WinchSpeed), LLSTRING(WinchSpeed_Tooltip), [0.1, 2, 0.6, 1]],
    [QGVAR(winchReach), LLSTRING(WinchReach), LLSTRING(WinchReach_Tooltip), [20, 200, 200, 0]]
];
