#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Throws the caps of the tubes of one smoke salvo out along the tubes. They tumble to the ground, lie there for a moment
 * and disappear. Only an effect: every machine with a player makes its own local objects, and only near the camera.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Index of the salvo <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, 0] call kolmibrem_vehicle_fnc_ejectSmokeCaps
 *
 * Public: No
 */

params ["_vehicle", "_salvo"];

if (isNull _vehicle || {_vehicle distance (positionCameraToWorld [0, 0, 0]) > CAPS_DISTANCE}) exitWith {};

private _config = configOf _vehicle;
private _model = getText (_config >> QGVAR(smokeCapModel));
private _tubes = getArray (_config >> QGVAR(smokeTubes)) param [_salvo, []];
private _velocity = velocity _vehicle;

private _caps = _tubes apply {
    private _from = _vehicle modelToWorldVisualWorld (_vehicle selectionPosition [_x + "_a", "Memory"]);
    private _to = _vehicle modelToWorldVisualWorld (_vehicle selectionPosition [_x + "_b", "Memory"]);
    private _direction = _from vectorFromTo _to;

    private _cap = createSimpleObject [_model, _from, true];
    _cap setVectorDirAndUp [_direction, (_direction vectorCrossProduct [0, 0, 1]) vectorCrossProduct _direction];

    // Object, position, velocity, axis and speed of the tumbling
    [
        _cap,
        _from,
        _velocity vectorAdd (_direction vectorMultiply (6 + random 3)) vectorAdd [random 1 - 0.5, random 1 - 0.5, random 1],
        vectorNormalized [random 2 - 1, random 2 - 1, 0.2],
        360 + random 720
    ]
};

[LINKFUNC(moveSmokeCaps), 0, [_caps, CBA_missionTime, CBA_missionTime + CAPS_LIFETIME]] call CBA_fnc_addPerFrameHandler;
