// Menu test. Run it before every release, with ACE and without: hemtt launch menu_test and hemtt launch menu_test_no_ace, then Play.
// It takes about 4 minutes. The player takes each seat and uses every function of the vehicle from its menu: the interaction menu
// of ACE, or the action menu of the game if ACE is not loaded. All cases have to pass

T_results = [];
T_ace = isClass (configFile >> "CfgPatches" >> "ace_interact_menu");

T_check = {
    params ["_name", "_passed"];
    T_results pushBack [_name, _passed];
    diag_log text format ["menu_test: %1 %2", ["FAILED", "passed"] select _passed, _name];
    systemChat format ["%1: %2", _name, ["FAILED", "passed"] select _passed];
};

// Entries of the action menu carry the name of the function as their argument
T_find = {
    params ["_object", "_function"];
    if (T_ace && {!isNull objectParent player}) exitWith {
        private _found = [];
        {
            private _action = _x # 0;
            if (_action # 0 isEqualTo ("kolmibrem_recovery_" + _function)) then {_found = _action};
        } forEach (_object getVariable ["ace_interact_menu_selfActions", []]);
        _found
    };
    private _ids = (actionIDs _object) select {(_object actionParams _x) # 2 isEqualTo _function};
    if (_ids isEqualTo []) exitWith {[]};
    private _action = _object actionParams (_ids # 0);
    [_ids # 0, _action # 7, _action # 3]
};

T_can = {
    params ["_object", "_function"];
    private _action = [_object, _function] call T_find;
    if (_action isEqualTo []) exitWith {false};
    if (T_ace && {!isNull objectParent player}) exitWith {
        [_object, player, _action # 6] call (_action # 4)
    };
    private _target = _object;
    private _originalTarget = _object;
    player call compile (_action # 1)
};

// Without ACE, and on foot, this runs the action itself, as a click in the menu does
T_run = {
    params ["_object", "_function"];
    private _action = [_object, _function] call T_find;
    if (_action isEqualTo []) exitWith {diag_log text format ["menu_test: no action %1", _function]};
    if (T_ace && {!isNull objectParent player}) then {
        [{params ["_args", "_code"]; _args call _code}, [[_object, player, _action # 6], _action # 3]] call CBA_fnc_directCall;
    } else {
        player action ["User", _object, _action # 0];
    };
};

T_wait = {
    params ["_condition", "_time"];
    private _end = time + _time;
    waitUntil {sleep 0.1; time > _end || _condition};
    call _condition
};

// Path of the turret, [] is the driver
T_seat = {
    params ["_path"];
    waitUntil {
        moveOut player;
        sleep 0.3;
        if (_path isEqualTo []) then {player moveInDriver T_vehicle} else {player moveInTurret [T_vehicle, _path]};
        sleep 0.3;
        vehicle player isEqualTo T_vehicle
    };
};

T_finish = {
    private _failed = T_results select {!(_x # 1)};
    private _text = format ["menu_test: %1 of %2 passed, %3", count T_results - count _failed, count T_results, ["without ACE", "with ACE"] select T_ace];
    diag_log text _text;
    hint ([_text] + (_failed apply {"FAILED: " + _x # 0}) joinString "\n");
};

[] spawn {
    waitUntil {!isNull player && time > 1};
    T_vehicle = createVehicle ["kolmibrem_brem1", [2000, 2000, 0], [], 0, "CAN_COLLIDE"];
    T_vehicle setDir 0;
    player allowDamage false;
    sleep 2;

    T_get = {
        params ["_name", "_default"];
        T_vehicle getVariable ["kolmibrem_recovery_" + _name, _default]
    };
    T_place = {
        params ["_class", "_position", "_direction"];
        private _object = createVehicle [_class, _position, [], 0, "CAN_COLLIDE"];
        _object setDir _direction;
        sleep 2;
        _object
    };
    private _crew = ["hoistUp", "hoistDown", "hoistStop", "hook", "unhook", "winchIn", "winchOut", "winchStop", "craneOn", "craneHeavy", "craneOff", "turnLeft", "turnRight", "turnStop", "boomUp", "boomDown", "boomStop", "spadeDown", "spadeUp"];
    private _both = ["hitch", "unhitch", "winchDetach"];

    private _entries = (actionIDs T_vehicle) apply {(T_vehicle actionParams _x) # 2};
    if (T_ace) then {
        ["with ACE the action menu holds only what is done on foot", _entries arrayIntersect _crew isEqualTo [] && _both - _entries isEqualTo []] call T_check;
    } else {
        ["without ACE everything is in the action menu, once", count _entries == 24 && (_crew + _both) - _entries isEqualTo []] call T_check;
    };
    ["what lets a load go stands at the end of the menu", (["unhook", "unhitch", "winchDetach"] arrayIntersect _entries) findIf {(([T_vehicle, _x] call T_find) # 2) >= 0} == -1] call T_check;
    ["on foot no crane and no spade", (_crew arrayIntersect _entries) findIf {[T_vehicle, _x] call T_can} == -1] call T_check;

    {
        _x params ["_seat", "_path"];
        [_path] call T_seat;
        if (T_ace) then {
            [_seat + ": nothing twice", (actionIDs T_vehicle) findIf {
                private _target = T_vehicle;
                private _originalTarget = T_vehicle;
                player call compile ((T_vehicle actionParams _x) # 7)
            } == -1] call T_check;
        };
        [T_vehicle, "spadeDown"] call T_run;
        [_seat + ": lowers the spade", [{["spade", 0] call T_get == 1}, 3] call T_wait && {[T_vehicle, "spadeUp"] call T_can}] call T_check;
        [T_vehicle, "spadeUp"] call T_run;
        [_seat + ": raises the spade", [{["spade", 0] call T_get == 0}, 3] call T_wait] call T_check;
    } forEach [["driver", []], ["commander", [0]], ["mechanic", [1]]];

    // Crane
    ["folded, the crane does not turn", !([T_vehicle, "turnLeft"] call T_can) && !([T_vehicle, "boomUp"] call T_can)] call T_check;
    [T_vehicle, "craneOn"] call T_run;
    ["crane in normal mode", [{["mode", 0] call T_get == 1}, 3] call T_wait && {[{T_vehicle animationSourcePhase "boom" > 0.6}, 30] call T_wait}] call T_check;
    T_target = {(["hoist", [0, 0, 0, 0]] call T_get) # 2};
    [T_vehicle, "hoistDown"] call T_run;
    ["lowers the hook", [{call T_target > 6}, 3] call T_wait] call T_check;
    [T_vehicle, "hoistStop"] call T_run;
    ["stops the hook", [{call T_target < 6}, 3] call T_wait] call T_check;
    [T_vehicle, "hoistUp"] call T_run;
    ["raises the hook", [{call T_target < 0.5}, 3] call T_wait] call T_check;

    // Turning and the boom, each way. Left is the negative direction
    T_turn = {T_vehicle animationSourcePhase "crane_turn"};
    T_boom = {T_vehicle animationSourcePhase "boom"};
    [T_vehicle, "turnLeft"] call T_run;
    ["turns the crane to the left", [{call T_turn < -0.05}, 8] call T_wait] call T_check;
    [T_vehicle, "turnStop"] call T_run;
    sleep 0.5;
    ["stops the crane", {private _phase = call T_turn; sleep 1; abs (call T_turn - _phase) < 0.001}] call {params ["_name", "_code"]; [_name, call _code] call T_check};
    [T_vehicle, "turnRight"] call T_run;
    ["turns the crane to the right", [{call T_turn > 0.25}, 30] call T_wait] call T_check;
    [T_vehicle, "turnStop"] call T_run;
    [T_vehicle, "boomDown"] call T_run;
    ["lowers the boom, but not onto the roof", [{call T_boom < 0.42}, 8] call T_wait && {sleep 2; call T_boom > 0.39}] call T_check;
    [T_vehicle, "boomUp"] call T_run;
    ["raises the boom", [{call T_boom > 0.6}, 8] call T_wait] call T_check;
    [T_vehicle, "boomStop"] call T_run;
    sleep 1;
    ["the keys turn the crane", {
        private _key = ["kolmipilot's BREM-1", "kolmibrem_recovery_keyRight"] call CBA_fnc_getKeybind;
        private _phase = call T_turn;
        [] call (_key # 3);
        private _turned = [{call T_turn > _phase + 0.01}, 5] call T_wait;
        [] call (_key # 4);
        _turned
    }] call {params ["_name", "_code"]; [_name, call _code] call T_check};
    sleep 1;

    private _tip = T_vehicle modelToWorld (T_vehicle selectionPosition ["boom_tip", "Memory"]);
    T_load = ["O_Quadbike_01_F", [_tip # 0, _tip # 1, 0], 0] call T_place;
    [T_vehicle, "hook"] call T_run;
    ["hooks a load up", [{(["load", objNull] call T_get) isEqualTo T_load}, 3] call T_wait] call T_check;
    ["the key lifts the load", {
        private _key = ["kolmipilot's BREM-1", "kolmibrem_recovery_keyUp"] call CBA_fnc_getKeybind;
        [] call (_key # 3);
        private _lifted = [{getPosATL T_load # 2 > 0.6}, 10] call T_wait;
        [] call (_key # 4);
        _lifted
    }] call {params ["_name", "_code"]; [_name, call _code] call T_check};
    ["no letting go high above the ground", [{getPosATL T_load # 2 > 1.1}, 1] call {
        [T_vehicle, "hoistUp"] call T_run;
        [{getPosATL T_load # 2 > 1.1}, 10] call T_wait && !([T_vehicle, "unhook"] call T_can)
    }] call T_check;
    private _place = getPosATL T_load;
    [T_vehicle, "turnRight"] call T_run;
    ["the load turns with the crane", [{T_load distance2D _place > 1.5}, 8] call T_wait && {isTouchingGround T_load isEqualTo false}] call T_check;
    [T_vehicle, "turnStop"] call T_run;
    [T_vehicle, "hoistDown"] call T_run;
    [{[T_vehicle, "unhook"] call T_can}, 15] call T_wait;
    [T_vehicle, "unhook"] call T_run;
    ["lets the load go", [{isNull (["load", objNull] call T_get)}, 3] call T_wait] call T_check;
    deleteVehicle T_load;
    [T_vehicle, "craneOff"] call T_run;
    ["folds the crane", [{["mode", 0] call T_get == 0}, 3] call T_wait && {[{abs (call T_turn) < 0.01 && call T_boom < 0.02}, 60] call T_wait}] call T_check;
    [T_vehicle, "craneHeavy"] call T_run;
    ["crane in heavy mode", [{["mode", 0] call T_get == 2}, 3] call T_wait] call T_check;
    sleep 2;
    [T_vehicle, "craneOff"] call T_run;
    [{["mode", 0] call T_get == 0 && T_vehicle animationSourcePhase "boom" < 0.02}, 30] call T_wait;

    // Winch, taken and attached on foot
    moveOut player;
    sleep 1;
    T_load = ["O_MRAP_02_F", T_vehicle modelToWorld [0, 20, 0] select [0, 2], 0] call T_place;
    private _side = T_vehicle modelToWorld [0, 6.5, 0];
    player setPosATL [_side # 0, _side # 1, 0];
    sleep 1;
    [T_vehicle, "winchTake"] call T_run;
    ["takes the cable", [{(["winch", objNull] call T_get) isEqualTo player}, 3] call T_wait] call T_check;
    [T_vehicle, "winchDrop"] call T_run;
    ["puts the cable back", [{isNull (["winch", objNull] call T_get)}, 3] call T_wait] call T_check;
    [T_vehicle, "winchTake"] call T_run;
    [{(["winch", objNull] call T_get) isEqualTo player}, 3] call T_wait;
    player setPosATL ((T_load modelToWorld [0, -5.5, 0]) select [0, 2]) + [0];
    player setDir (player getDir T_load);
    sleep 1.5;
    [{!isNull ([player] call kolmibrem_recovery_fnc_getAimedLoad)}, 5] call T_wait; // The entry shows only then
    private _attach = (actionIDs player) select {(player actionParams _x) # 0 isEqualTo localize "STR_KOLMIBREM_Recovery_WinchAttach"};
    player action ["User", player, _attach param [0, -1]];
    ["attaches the cable to a vehicle", [{(["winch", objNull] call T_get) isEqualTo T_load}, 3] call T_wait] call T_check;
    ["on foot the cable can be detached there", [T_vehicle, "winchDetach"] call T_can] call T_check;

    [[]] call T_seat;
    [T_vehicle, "winchIn"] call T_run;
    private _start = T_vehicle distance T_load;
    ["pulls the vehicle in", [{T_vehicle distance T_load < 19}, 15] call T_wait] call T_check;
    [T_vehicle, "winchStop"] call T_run;
    T_length = {(["winchLength", [0, 0, 0, 0]] call T_get) # 2};
    ["stops the winch", [{call T_length > 3.5}, 3] call T_wait] call T_check;
    [T_vehicle, "winchOut"] call T_run;
    ["lets the cable out", [{call T_length > 30}, 3] call T_wait] call T_check;
    [T_vehicle, "winchDetach"] call T_run;
    ["detaches the cable from inside", [{isNull (["winch", objNull] call T_get)}, 3] call T_wait] call T_check;
    deleteVehicle T_load;

    // Tow bar, from inside and on foot
    T_load = ["O_MRAP_02_F", T_vehicle modelToWorld [0, -10, 0] select [0, 2], 0] call T_place;
    [T_vehicle, "hitch"] call T_run;
    ["hitches a vehicle from inside", [{(["tow", objNull] call T_get) isEqualTo T_load}, 3] call T_wait] call T_check;
    [{[T_vehicle, "unhitch"] call T_can}, 5] call T_wait;
    [T_vehicle, "unhitch"] call T_run;
    ["unhitches it from inside", [{isNull (["tow", objNull] call T_get)}, 3] call T_wait] call T_check;
    moveOut player;
    sleep 0.5;
    private _rear = T_vehicle modelToWorld [2, -5.5, 0];
    player setPosATL [_rear # 0, _rear # 1, 0];
    sleep 2;
    [T_vehicle, "hitch"] call T_run;
    ["hitches it on foot", [{(["tow", objNull] call T_get) isEqualTo T_load}, 3] call T_wait] call T_check;
    [{[T_vehicle, "unhitch"] call T_can}, 5] call T_wait;
    [T_vehicle, "unhitch"] call T_run;
    ["unhitches it on foot", [{isNull (["tow", objNull] call T_get)}, 3] call T_wait] call T_check;
    deleteVehicle T_load;

    // Repair vehicle: with ACE only through ACE, without it like the repair trucks of the game
    T_load = ["O_MBT_02_cannon_F", T_vehicle modelToWorld [8, 0, 0] select [0, 2], 0] call T_place;
    if (T_ace) then {
        ["repair vehicle of ACE, not of the game", [T_vehicle] call ace_repair_fnc_isRepairVehicle && getRepairCargo T_vehicle == 0] call T_check;
    } else {
        T_load setHitPointDamage ["HitLTrack", 1];
        T_load setHitPointDamage ["HitEngine", 0.8];
        player moveInDriver T_load;
        sleep 1;
        T_load action ["Repair", T_vehicle];
        ["repairs a tank next to it", [{T_load getHitPointDamage "HitLTrack" == 0 && T_load getHitPointDamage "HitEngine" == 0}, 30] call T_wait] call T_check;
    };

    call T_finish;
};
