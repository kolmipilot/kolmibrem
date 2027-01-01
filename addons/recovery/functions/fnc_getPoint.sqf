#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Finds where a load is held.
 *
 * Arguments:
 * 0: Load <OBJECT>
 * 1: "top" for the crane, "front" or "rear" for towing <STRING>
 *
 * Return Value:
 * Position in the model <ARRAY>
 *
 * Example:
 * [cursorObject, "top"] call kolmibrem_recovery_fnc_getPoint
 *
 * Public: No
 */

params ["_load", "_side"];

(0 boundingBoxReal _load) params ["_min", "_max"];

// The geometry of the vehicle without antennas and the like, where the model has one
private _box = 2 boundingBoxReal _load;
if ((_box select 1 select 1) > 0.3) then {
    _min = _box select 0;
    _max = _box select 1;
};
if (_side isEqualTo "top") exitWith {
    // The roof over the centre of mass. The box also holds antennas and machine guns
    private _center = getCenterOfMass _load;
    private _top = [_center select 0, _center select 1, _max select 2];
    private _hits = lineIntersectsSurfaces [
        _load modelToWorldWorld (_top vectorAdd [0, 0, 0.5]), _load modelToWorldWorld _center,
        objNull, objNull, true, 5, "GEOM", "NONE"
    ];
    private _index = _hits findIf {(_x select 3) isEqualTo _load};
    if (_index isNotEqualTo -1) then {
        _top = _load worldToModel ASLToAGL (_hits select _index select 0);
    };
    _top
};

private _isFront = _side isEqualTo "front";
private _start = [(_min select 1) - 0.5, (_max select 1) + 0.5] select _isFront;
private _best = [];

// Where the hull reaches out furthest, up to 1.5 m over the ground. The box of a tank ends at the muzzle of its gun
{
    private _height = (_min select 2) + _x;
    {
        private _hits = lineIntersectsSurfaces [
            _load modelToWorldWorld [_x, _start, _height], _load modelToWorldWorld [_x, 0, _height],
            objNull, objNull, true, 5, "GEOM", "NONE"
        ];
        private _index = _hits findIf {(_x select 3) isEqualTo _load};
        if (_index isNotEqualTo -1) then {
            private _y = (_load worldToModel ASLToAGL (_hits select _index select 0)) select 1;
            if (_best isEqualTo [] || {abs _y > abs (_best select 1) + 0.05}) then {_best = [0, _y, _height]};
        };
    } forEach [-0.7, 0, 0.7];
} forEach [0.5, 0.7, 0.9, 1.1, 1.3, 1.5];

if (_best isEqualTo []) exitWith {[0, [_min select 1, _max select 1] select _isFront, (_min select 2) + 0.7]};
_best
