#define COMPONENT vehicle
#define COMPONENT_BEAUTIFIED Vehicle
#include "\z\kolmibrem\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#include "\z\kolmibrem\addons\main\script_macros.hpp"

// Damage by projectiles, see fnc_applyHit
#define AMMO_OTHER 0 // The game decides
#define AMMO_SHAPED 1 // Rocket or shell with a shaped charge
#define AMMO_KINETIC 2 // Bullet, shell, or the jet of a shaped charge
#define AMMO_IGNORED 3
#define AMMO_MINE 4 // Anti-tank mine
#define STEEL_PER_CALIBER 0.015 // Millimetres of steel for each m/s, as in the game
#define SHAPED_MIN_DEPTH 250 // Millimetres. An RPG-7 goes through 300, an NLAW 400, a Titan 900
#define JET_MIN_SPEED 300 // m/s
#define JET_TIME 0.5 // Seconds within which a jet belongs to the rocket that has just hit
#define MIN_DEPTH 50 // Millimetres. .50 cal goes through 34 and does nothing, 30 mm AP through 70
#define PART_DEPTH 570 // Millimetres left behind the plate that break a part at once
#define WHOLE_DEPTH 495 // Millimetres left behind the plate that destroy the vehicle at once
#define WHOLE_POWER 1.86 // Weak hits count for less
#define PART_BROKEN 0.89
#define WOUND_DISTANCE 2.2 // Metres from the place of the hit within which it reaches a crew member
#define WOUND_MAX 0.6 // Of a hit that breaks a part at once
#define MINE_MIN_HIT 1000
#define MINE_MAX_HIT 4000 // Bigger ones are bombs
#define MINE_MAX_RANGE 3 // Metres. The blast of a satchel charge reaches 5
#define MINE_TIME 0.5 // Seconds
#define MINE_HULL_MIN 0.2 // Damage of one mine to a hull that it reaches, at least and at most
#define MINE_HULL 0.3
#define MINE_WHOLE 0.25 // Of the whole vehicle
#define PARTS "hithull", "hitengine", "hitfuel", "hitltrack", "hitrtrack", "hitturret", "hitboom"

// Caps of the smoke launchers
#define CAPS_INTERVAL 2 // Seconds between two looks at the smoke launchers while tubes are empty
#define CAPS_DISTANCE 300 // Metres from the camera within which the caps are seen flying
#define CAPS_LIFETIME 8 // Seconds until the caps on the ground disappear
#define CAP_RADIUS 0.034 // Metres
