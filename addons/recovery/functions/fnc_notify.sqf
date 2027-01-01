#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Shows a message to the player.
 *
 * Arguments:
 * 0: Key of the text <STRING>
 * 1: Values for the text <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["STR_KOLMIBREM_Recovery_Lost", []] call kolmibrem_recovery_fnc_notify
 *
 * Public: No
 */

params ["_text", ["_values", []]];

if (!hasInterface) exitWith {};

private _message = format ([localize _text] + _values);
if (EGVAR(common,hasACE)) then {
    [_message, 2.5] call ace_common_fnc_displayTextStructured;
} else {
    [[_message], true] call CBA_fnc_notify;
};
