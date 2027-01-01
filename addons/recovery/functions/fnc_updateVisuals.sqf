#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Draws the cables, the hook and the tow bar of all recovery vehicles near the camera, once a frame. They exist only on this machine.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * call kolmibrem_recovery_fnc_updateVisuals
 *
 * Public: No
 */

private _camera = positionCameraToWorld [0, 0, 0];
{
    private _vehicle = _x;
    private _visuals = _vehicle getVariable QGVAR(visuals);
    if (isNil "_visuals") then {
        _visuals = createHashMap;
        _vehicle setVariable [QGVAR(visuals), _visuals];
    };
    private _isVisible = alive _vehicle && {_camera distance _vehicle < VISUAL_DISTANCE} && {!isObjectHidden _vehicle};
    private _used = [];

    if (_isVisible) then {
        [_vehicle, _used] call FUNC(drawCrane);
        [_vehicle, _used] call FUNC(drawWinch);
        [_vehicle, _used] call FUNC(drawTow);
    };

    // What is not drawn any more goes away
    if (count _visuals > count _used) then {
        {
            deleteVehicle (_visuals get _x);
            _visuals deleteAt _x;
        } forEach ((keys _visuals) - _used);
    };
} forEach GVAR(vehicles);
