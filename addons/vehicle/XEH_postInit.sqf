#include "script_component.hpp"

[LINKFUNC(holdFire)] call CBA_fnc_addPerFrameHandler;

// The first salvo throws the caps off every second tube, the other one those of the rest
["kolmibrem_brem1", "fired", {
    params ["_vehicle", "_weapon"];
    if (_weapon isNotEqualTo "SmokeLauncher") exitWith {};
    // The ammunition is counted down one frame later
    [LINKFUNC(updateSmokeCaps), [_vehicle]] call CBA_fnc_execNextFrame;
    if !(_vehicle turretLocal [0]) exitWith {};
    // Rounds left after this one tell which tubes have fired. After the last round they are 0, or already those of the next magazine
    private _salvos = count getArray (configOf _vehicle >> QGVAR(smokeCaps));
    private _salvo = (2 * _salvos - 1 - (weaponState [_vehicle, [0], _weapon] select 4)) mod _salvos;
    [QGVAR(smokeFired), [_vehicle, _salvo]] call CBA_fnc_globalEvent;
}] call CBA_fnc_addClassEventHandler;

if (hasInterface) then {
    [QGVAR(smokeFired), LINKFUNC(ejectSmokeCaps)] call CBA_fnc_addEventHandler;
};

// The turret can go to another machine while tubes are empty
{
    ["kolmibrem_brem1", _x, {
        params ["_vehicle"];
        [LINKFUNC(updateSmokeCaps), [_vehicle]] call CBA_fnc_execNextFrame;
    }] call CBA_fnc_addClassEventHandler;
} forEach ["getIn", "getOut", "seatSwitched", "local"];

// The repair of the game would work next to the one of ACE, without parts and without an engineer
if (EGVAR(common,hasACE)) then {
    ["kolmibrem_brem1", "init", {
        params ["_vehicle"];
        if (local _vehicle) then {
            _vehicle setRepairCargo 0;
        };
    }, true, [], true] call CBA_fnc_addClassEventHandler;
};

if (isServer) then {
    [QGVAR(destroy), {
        params ["_vehicle", "_shooter", "_instigator"];
        _vehicle setDamage [1, true, _shooter, _instigator];
    }] call CBA_fnc_addEventHandler;
};

[QGVAR(hit), LINKFUNC(applyHit)] call CBA_fnc_addEventHandler;
[QGVAR(woundUnit), LINKFUNC(woundUnit)] call CBA_fnc_addEventHandler;

// The same damage with ACE vehicle damage, without it and without ACE
["kolmibrem_brem1", "init", {
    params ["_vehicle"];
    // ACE does not add its own event when it finds this. It leaves to chance what a hit breaks
    _vehicle setVariable ["ace_vehicle_damage_handleDamage", -1];
    _vehicle addEventHandler ["HandleDamage", {call FUNC(handleDamage)}];
    _vehicle addEventHandler ["HitPart", {call FUNC(handleHitPart)}];
}, true, [], true] call CBA_fnc_addClassEventHandler;
