#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Hides the caps of the smoke launcher tubes that have fired, and shows them again once the tubes are loaded. Looks again
 * every few seconds until then, because no event tells about a rearm.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player] call kolmibrem_vehicle_fnc_updateSmokeCaps
 *
 * Public: No
 */

params ["_vehicle"];

// The ammunition is up to date only where the turret is local
if (!alive _vehicle || {!(_vehicle turretLocal [0])}) exitWith {};

private _caps = getArray (configOf _vehicle >> QGVAR(smokeCaps));
(weaponState [_vehicle, [0], "SmokeLauncher"]) params ["", "", "", "", ["_loaded", 0], "", ["_reloading", 0]];
if (_reloading > 0) then {
    _loaded = 0; // The next magazine counts as loaded from the start, but the tubes are filled at the end
};
private _fired = (count _caps - _loaded) max 0;

// The animations go to all machines
{
    private _phase = parseNumber (_forEachIndex < _fired);
    if ((_vehicle animationSourcePhase _x) isNotEqualTo _phase) then {
        _vehicle animateSource [_x, _phase, true];
    };
} forEach _caps;

if (_fired isEqualTo 0 || {_vehicle getVariable [QGVAR(isCheckingCaps), false]}) exitWith {};
_vehicle setVariable [QGVAR(isCheckingCaps), true];
[{
    params ["_vehicle"];
    _vehicle setVariable [QGVAR(isCheckingCaps), false];
    [_vehicle] call FUNC(updateSmokeCaps);
}, [_vehicle], CAPS_INTERVAL] call CBA_fnc_waitAndExecute;
