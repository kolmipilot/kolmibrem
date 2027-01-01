#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Moves the load on the hook for one frame. Must run where the load is local.
 * The ropes of the game cannot lift tanks and tip vehicles over, so the load follows the tip of the boom by velocity.
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 * 1: Load <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [vehicle player, cursorObject] call kolmibrem_recovery_fnc_moveCrane
 *
 * Public: No
 */

params ["_vehicle", "_load"];

private _tip = _vehicle modelToWorldWorld (_vehicle selectionPosition ["boom_tip", "Memory"]);
private _point = _load modelToWorldWorld (_vehicle getVariable [QGVAR(loadPoint), [0, 0, 0]]);
private _length = ([_vehicle, QGVAR(hoist)] call FUNC(getLength)) + HOOK_HEIGHT + SLING_HEIGHT;
private _error = _tip vectorDiff [0, 0, _length] vectorDiff _point;

// Speed of the tip while the vehicle drives
private _step = diag_deltaTime max 0.001;
private _last = _load getVariable [QGVAR(lastTip), _tip];
_load setVariable [QGVAR(lastTip), _tip];
private _speed = (_tip vectorDiff _last) vectorMultiply (1 / _step);
if (vectorMagnitude _speed > 15) then {_speed = [0, 0, 0]};
_speed = ((_load getVariable [QGVAR(tipSpeed), [0, 0, 0]]) vectorMultiply 0.8) vectorAdd (_speed vectorMultiply 0.2);
_load setVariable [QGVAR(tipSpeed), _speed];

// On the ground with a slack cable the load is on its own
private _isDown = isTouchingGround _load || {getPosATL _load select 2 < 0.05};
if (_isDown && {_error select 2 < 0.02}) exitWith {};

// Turned against the hull or an obstacle, the crane stops instead of dragging the load. Right after hooking up, a load may
// be to the side too, but then it comes closer
private _lag = vectorMagnitude [_error select 0, _error select 1, 0];
private _isTurning = abs ((_vehicle animationSourcePhase "crane_turn") - (_vehicle getVariable [QGVAR(turnTo), 0])) > 0.001;
if (_isTurning && {_lag > CAUGHT_LAG} && {_lag > (_load getVariable [QGVAR(lag), 0])} && {time > (_load getVariable [QGVAR(caughtAt), -1]) + 1}) then {
    _load setVariable [QGVAR(caughtAt), time];
    private _crew = crew _vehicle select {alive _x};
    if (_crew isNotEqualTo []) then {[_vehicle, _crew select 0, "turnStop"] call FUNC(request)};
    [QGVAR(notify), [LSTRING(Caught), []], _crew] call CBA_fnc_targetEvent;
};
_load setVariable [QGVAR(lag), _lag];

// The first centimetres go straight up, then the load swings under the boom
private _height = getPosATL _load select 2;
private _free = linearConversion [0.05, 0.4, _height, 0, 1, true];
private _aside = [_error select 0, _error select 1, 0] vectorMultiply (DRIVE_GAIN * _free);
if (vectorMagnitude _aside > 1) then {_aside = vectorNormalized _aside};
private _lift = -DRIVE_MAX max ((_error select 2) * DRIVE_GAIN min DRIVE_MAX);

[_load, ([_vehicle] call FUNC(getBoomDir)) + (_vehicle getVariable [QGVAR(loadTurn), 0]), [0, 0, 1], 25 * _free] call FUNC(turnLoad);
_load setVelocity (_aside vectorAdd [_speed select 0, _speed select 1, (_speed select 2) + _lift + 9.8 * (_step min 0.05)]);
