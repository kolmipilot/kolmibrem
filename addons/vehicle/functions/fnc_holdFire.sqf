#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Keeps the NSVT from firing while the commander sits inside, once a frame. The smoke launchers share his turret and
 * must work from inside, so the config cannot forbid it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmibrem_vehicle_fnc_holdFire
 *
 * Public: No
 */

{
    private _commander = _x turretUnit [0];
    if (local _commander && {alive _commander} && {!isTurnedOut _commander}) then {
        _x setWeaponReloadingTime [_commander, "HMG_NSVT", 1];
    };
} forEach EGVAR(recovery,vehicles);
