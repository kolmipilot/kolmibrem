#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Holds a vehicle in place while its spade is dug in. The blade swings under the bow and pushes it up. Runs once a frame where the vehicle is local.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player] call kolmibrem_recovery_fnc_holdVehicle
 *
 * Public: No
 */

params ["_vehicle"];

private _isDug = _vehicle getVariable [QGVAR(spade), SPADE_UP] isEqualTo SPADE_DUG;
private _anchor = _vehicle getVariable [QGVAR(anchor), []];
if (!_isDug && {_anchor isEqualTo []}) exitWith {};

// Only where it moves: writing the speed every frame makes the springs lift the vehicle
if (_anchor isEqualTo []) exitWith {
    if (vectorMagnitude velocity _vehicle > 0.1 || {vectorMagnitude angularVelocity _vehicle > 0.03}) then {
        _vehicle setVelocity [0, 0, (velocity _vehicle select 2) min 0];
        _vehicle setAngularVelocity [0, 0, 0];
    } else {
        // Public, so that a new driver on another machine keeps the same place
        _vehicle setVariable [QGVAR(anchor), [getPosWorld _vehicle, vectorDir _vehicle, vectorUp _vehicle], true];
    };
};

_anchor params ["_position", "_forward", "_up"];
private _right = _forward vectorCrossProduct _up;

// Where the cutting edge would be if the vehicle still stood on its tracks, and how far that is under the ground
(_vehicle selectionPosition ["spade_edge", "Memory"]) params ["_edgeX", "_edgeY", "_edgeZ"];
private _edge = _position vectorAdd (_right vectorMultiply _edgeX) vectorAdd (_forward vectorMultiply _edgeY) vectorAdd (_up vectorMultiply _edgeZ);
private _lift = ((getTerrainHeightASL _edge) - SPADE_DEPTH - (_edge select 2)) min SPADE_LIFT_MAX;
if (_lift <= 0) exitWith {
    if (!_isDug) exitWith {_vehicle setVariable [QGVAR(anchor), nil, true]};
    // Tracks still creep a little
    if (_position distance getPosWorld _vehicle > 0.05 || {_forward vectorDotProduct vectorDir _vehicle < 0.99995} || {_up vectorDotProduct vectorUp _vehicle < 0.9999}) then {
        _vehicle setVectorDirAndUp [_forward, _up];
        _vehicle setPosWorld _position;
    };
};

// Tip up around the last road wheel
private _angle = asin (_lift / (_edgeY - SPADE_REAR));
private _newForward = (_forward vectorMultiply cos _angle) vectorAdd (_up vectorMultiply sin _angle);
private _newUp = (_up vectorMultiply cos _angle) vectorDiff (_forward vectorMultiply sin _angle);
_vehicle setVectorDirAndUp [_newForward, _newUp];
_vehicle setPosWorld (_position vectorAdd ((_forward vectorDiff _newForward) vectorMultiply SPADE_REAR));
_vehicle setVelocity [0, 0, 0];
_vehicle setAngularVelocity [0, 0, 0];
