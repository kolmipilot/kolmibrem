#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves the caps of one smoke salvo through the air until they lie on the ground, and deletes them in the end. Per frame
 * handler of fnc_ejectSmokeCaps.
 *
 * Arguments:
 * 0: Arguments <ARRAY>
 *     0: Caps, each with its object, position, velocity, axis and speed of the tumbling <ARRAY>
 *     1: Time of the last frame <NUMBER>
 *     2: Time to delete the caps <NUMBER>
 * 1: Handle <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [kolmibrem_vehicle_fnc_moveSmokeCaps, 0, [_caps, CBA_missionTime, CBA_missionTime + 8]] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

params ["_args", "_handle"];
_args params ["_caps", "_last", "_end"];

if (CBA_missionTime > _end) exitWith {
    [_handle] call CBA_fnc_removePerFrameHandler;
    {
        deleteVehicle (_x select 0);
    } forEach _caps;
};

private _delta = CBA_missionTime - _last;
_args set [1, CBA_missionTime];
if (_delta <= 0) exitWith {}; // Paused

{
    _x params ["_cap", "_position", "_velocity", "_axis", "_spin"];
    if (_spin isEqualTo 0) then {continue}; // Lies on the ground

    _velocity = _velocity vectorAdd [0, 0, -9.81 * _delta];
    _position = _position vectorAdd (_velocity vectorMultiply _delta);

    private _ground = (getTerrainHeightASL _position) max 0;
    if (_position select 2 <= _ground + CAP_RADIUS) then {
        _position set [2, _ground + CAP_RADIUS];
        // Bounces a few times, then stays
        _velocity = _velocity vectorMultiply 0.35;
        _velocity set [2, abs (_velocity select 2)];
        _spin = [_spin * 0.5, 0] select (vectorMagnitude _velocity < 0.6);
        _x set [4, _spin];
    };
    _x set [1, _position];
    _x set [2, _velocity];

    private _angle = _spin * _delta;
    _cap setPosWorld _position;
    _cap setVectorDirAndUp ([vectorDir _cap, vectorUp _cap] apply {
        [_x, _axis, _angle] call CBA_fnc_vectRotate3D
    });
} forEach _caps;
