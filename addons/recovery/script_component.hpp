#define COMPONENT recovery
#define COMPONENT_BEAUTIFIED Recovery
#include "\z\kolmibrem\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#include "\z\kolmibrem\addons\main\script_macros.hpp"

// Crane modes, public variable of the vehicle
#define CRANE_OFF 0
#define CRANE_ON 1
#define CRANE_HEAVY 2

// Spade positions, public variable of the vehicle, and the phases of its animation source
#define SPADE_UP 0
#define SPADE_CARRY 1
#define SPADE_DUG 2
#define SPADE_PHASES [0, 0.599, 1]
#define SPADE_DEPTH 0.04 // Metres the cutting edge sinks into the ground
#define SPADE_REAR (-2.14) // Model position of the last road wheel. The vehicle tips up around it
#define SPADE_LIFT_MAX 0.45 // Metres the blade can push the bow up

#define BOOM_PHASE 0.615 // Working position, 40 degrees over its rest. 1 is 65 degrees
#define BOOM_LOW 0.48 // 31 degrees. Below this the crane does not turn, the boom would go through the cupolas and the machine gun
#define CRANE_LEFT (-1) // Phases of the animation source crane_turn: one full turn to each side
#define CRANE_RIGHT 1
#define CRANE_STOWED 0.002 // Phase from the rest within which the boom can come down
#define CRANE_ACTIONS ["craneOn", "craneHeavy", "craneOff", "hook", "unhook", "hoistUp", "hoistDown", "hoistStop", "turnLeft", "turnRight", "turnStop", "boomUp", "boomDown", "boomStop"]
#define FOLD_TIME 90 // Seconds the crane has at most to turn back before it folds
#define LOADED_SPEED 0.5 // The crane turns and lifts its boom this much slower with a load on the hook
#define BOOM_MAX_DAMAGE 0.9 // From here on the boom does not move

// All lengths change evenly from one value to another: [from, start time, to, metres per second]
#define HOIST_MIN 0.45 // Metres from the tip of the boom to the hook block
#define HOIST_REST 1.5
#define HOIST_MAX 7
#define HOIST_STEP 0.3 // For one notch of the mouse wheel
#define HOIST_SPEED 0.8 // Metres per second
#define HOIST_SPEED_HEAVY 0.4
#define HOOK_HEIGHT 0.95 // Height of the hook block
#define CAUGHT_LAG 1.2 // A load this many metres behind the hook hangs on something, and the crane stops turning
#define SLING_HEIGHT 0.35 // From the hook to the top of the load
#define HOOK_DISTANCE 5 // Metres between the hook and the load when it is hooked up

#define WINCH_MIN 3
#define WINCH_SPEED_OUT 1.5
#define LAST_PRIORITY -10 // Below every other entry of the action menu, so that no single click lets a load go
#define HAND_DISTANCE 4 // Metres to the winch, a load or the pintle for somebody on foot

#define BAR_LENGTH 2.6 // As modelled
#define TOW_DISTANCE 12 // Metres between the pintle and a vehicle that can be hitched
#define TOW_EASE 1.2 // Metres per second it is drawn to the bar
#define TOW_ANGLE 75 // Degrees between the two vehicles

#define DRIVE_GAIN 3 // Metres per second for each metre a load is away from its place
#define DRIVE_MAX 3 // Metres per second
#define BREAK_DISTANCE 5 // Metres off its place at which the connection breaks

#define VISUAL_DISTANCE 500 // Metres from the camera
#define WINCH_SEGMENTS 6 // Parts of the hanging winch cable
#define CABLE_MODEL QPATHTOF2(data\kolmibrem_cable.p3d)
#define HOOK_MODEL QPATHTOF2(data\kolmibrem_hook.p3d)
#define TOWBAR_MODEL QPATHTOF2(data\kolmibrem_towbar.p3d)
#define CABLE_REACH 64 // Metres the cable model can get long
