#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Adds the recovery actions to a recovery vehicle. The crew has them in the ACE self interaction, without ACE in the action
 * menu of the game. Somebody on foot always has them in the action menu.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject] call kolmibrem_recovery_fnc_addActions
 *
 * Public: No
 */

params ["_vehicle"];

{
    _x params ["_action", "_name", "_priority", "_isForCrew", "_isOnFoot"];

    if (EGVAR(common,hasACE) && _isForCrew) then {
        private _aceAction = [
            format [QGVAR(%1), _action],
            _name,
            "",
            {
                params ["_target", "_player", "_action"];
                [_target, _player, _action] call FUNC(request);
            },
            {
                params ["_target", "_player", "_action"];
                [_target, _player, _action] call FUNC(canDo)
            },
            {},
            _action
        ] call ace_interact_menu_fnc_createAction;
        [_vehicle, 1, ["ACE_SelfActions"], _aceAction] call ace_interact_menu_fnc_addActionToObject;
    };

    // Not twice for the crew
    if (EGVAR(common,hasACE) && !_isOnFoot) then {continue};
    private _condition = ["", "isNull objectParent _this && "] select EGVAR(common,hasACE);

    _vehicle addAction [
        _name,
        {
            params ["_target", "_caller", "", "_action"];
            [_target, _caller, _action] call FUNC(request);
        },
        _action,
        _priority,
        false,
        true,
        "",
        format ["%1([_originalTarget, _this, '%2'] call %3)", _condition, _action, QFUNC(canDo)],
        10
    ];
} forEach [
    ["hoistUp", LLSTRING(HoistUp), 9, true, false],
    ["hoistDown", LLSTRING(HoistDown), 8.9, true, false],
    ["hoistStop", LLSTRING(HoistStop), 8.8, true, false],
    ["turnLeft", LLSTRING(TurnLeft), 8.7, true, false],
    ["turnRight", LLSTRING(TurnRight), 8.69, true, false],
    ["turnStop", LLSTRING(TurnStop), 8.68, true, false],
    ["boomUp", LLSTRING(BoomUp), 8.6, true, false],
    ["boomDown", LLSTRING(BoomDown), 8.59, true, false],
    ["boomStop", LLSTRING(BoomStop), 8.58, true, false],
    ["hook", LLSTRING(Hook), 8.5, true, false],
    ["winchIn", LLSTRING(WinchIn), 8, true, false],
    ["winchOut", LLSTRING(WinchOut), 7.9, true, false],
    ["winchStop", LLSTRING(WinchStop), 7.8, true, false],
    ["winchTake", LLSTRING(WinchTake), 7.6, false, true],
    ["winchDrop", LLSTRING(WinchDrop), 7.5, false, true],
    ["hitch", LLSTRING(Hitch), 7, true, true],
    ["craneOn", LLSTRING(CraneOn), 3, true, false],
    ["craneHeavy", LLSTRING(CraneHeavy), 2.9, true, false],
    ["craneOff", LLSTRING(CraneOff), 2.8, true, false],
    ["spadeDown", LLSTRING(SpadeDown), 2.5, true, false],
    ["spadeUp", LLSTRING(SpadeUp), 2.5, true, false],
    ["unhook", LLSTRING(Unhook), LAST_PRIORITY, true, false],
    ["winchDetach", LLSTRING(WinchDetach), LAST_PRIORITY, true, true],
    ["unhitch", LLSTRING(Unhitch), LAST_PRIORITY, true, true]
];
