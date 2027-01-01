#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Gives a local object of a vehicle by its name and makes it when it is missing.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Name <STRING>
 * 2: Model <STRING>
 * 3: Names of the objects drawn in this frame, the name is added <ARRAY>
 *
 * Return Value:
 * Local object <OBJECT>
 *
 * Example:
 * [vehicle player, "hook", "\z\kolmibrem\addons\recovery\data\kolmibrem_hook.p3d", []] call kolmibrem_recovery_fnc_getVisual
 *
 * Public: No
 */

params ["_vehicle", "_name", "_model", "_used"];

_used pushBack _name;
private _visuals = _vehicle getVariable QGVAR(visuals);
private _object = _visuals getOrDefault [_name, objNull];
if (isNull _object) then {
    _object = createSimpleObject [_model, getPosWorld _vehicle, true];
    _visuals set [_name, _object];
};
_object
