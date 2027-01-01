# Guide: BREM-1

## Controls

The crew finds everything in the **ACE self interaction menu**, or in the **action menu** of the game (mouse wheel) without ACE. Any crew member can work the crane, blade, winch and tow bar.

| Key | Does |
|---|---|
| Page Up, hold | Raise the hook. With the crane folded: pull the winch in |
| Page Down, hold | Lower the hook. With the crane folded: let the winch out |
| Home, hold | Turn the crane left |
| End, hold | Turn the crane right |
| Insert, hold | Raise the boom |
| Delete, hold | Lower the boom |
| Ctrl and mouse wheel | Move the hook in small steps |

The six keys can be changed under Options, Controls, Configure Addons, *kolmipilot's BREM-1*.

## Crane

| Mode | Load | Driving |
|---|---|---|
| **Crane: normal mode** | Up to 12 t | Yes, up to 12 km/h with a load |
| **Crane: heavy mode** | Up to 19 t | No, the vehicle is held by its blade |
| **Crane: fold** | None | Yes |

1. Stop next to the load, with the load on the left side or behind the vehicle. The hook reaches about 4 m from the foot of the crane.
2. Choose a mode and wait until the boom is up.
3. Turn the crane with **Home** and **End** until the hook is over the load. A lower boom reaches further, a higher one lifts higher.
4. Choose **Crane: hook up the load**. A message shows the weight, or that it is too heavy for this mode.
5. Raise the load and turn the crane. The load turns with it. If it catches on the vehicle or on something else, the crane stops: raise the load or turn back.
6. Lower it to the ground and choose **Crane: unhook the load**. This works only close to the ground.

From the menu, **turn left**, **turn right**, **raise the boom** and **lower the boom** keep moving until you choose the matching stop. The crane turns one full circle to each side and only with the boom up, so that the boom does not go through the roof. **Crane: fold** turns it back and lays it down by itself.

A heavily damaged boom does not work until it is repaired.

## Blade

**Lower the blade** puts it just above the ground, and the vehicle can still drive. In heavy mode it goes into the ground by itself.

## Main winch

1. On foot, go to the front of the vehicle and choose **Take the winch cable**.
2. Walk to the vehicle you want to recover, look at it and choose **Attach the winch cable**. The cable is 200 m long.
3. From inside, choose **Winch: pull in**, or hold Page Up with the crane folded.
4. **Winch: detach the cable** works from inside, at the winch, and at the load.

## Towing

1. Stop with the rear within 12 m of the vehicle.
2. Choose **Tow: hitch to the rear**, from inside or on foot at the rear. The vehicle is drawn to the tow bar.
3. Drive. Speed is limited to 30 km/h.
4. Stop and choose **Tow: unhitch**.

You can winch a vehicle in and then hitch it. The winch lets go by itself.

## Commander

The NSVT fires only while the commander is **turned out**. The smoke launchers also work from inside.

## Settings

Under Options, Addon Options. All of them are global and are set by the server or the mission.

| Setting | Variable | Default |
|---|---|---|
| Load in normal mode (t) | `kolmibrem_recovery_maxLoad` | 12 |
| Load in heavy mode (t) | `kolmibrem_recovery_maxLoadHeavy` | 19 |
| Speed with a load on the crane (km/h) | `kolmibrem_recovery_craneSpeed` | 12 |
| Towing speed (km/h) | `kolmibrem_recovery_towSpeed` | 30 |
| Winch speed (m/s) | `kolmibrem_recovery_winchSpeed` | 0.6 |
| Length of the winch cable (m) | `kolmibrem_recovery_winchReach` | 200 |

## For mission makers

| Class | Vehicle |
|---|---|
| `kolmibrem_brem1` | BREM-1, green |
| `kolmibrem_brem1_camo` | BREM-1, three-colour camouflage |

The paint can also be chosen in the vehicle's appearance in Eden, or by script:

```sqf
[_vehicle, ["Camo", 1]] call BIS_fnc_initVehicle; // or "Green"
```

| Variable of the vehicle | Meaning. Public, do not write |
|---|---|
| `kolmibrem_recovery_mode` | Crane: 0 folded, 1 normal, 2 heavy |
| `kolmibrem_recovery_load` | Vehicle on the crane, or `objNull` |
| `kolmibrem_recovery_winch` | What the winch cable is attached to. While somebody carries the cable, that soldier |
| `kolmibrem_recovery_tow` | Towed vehicle, or `objNull` |

## Known limits

- Tested on a local server without players and in single player, but not yet with several players.
- Tanks are too heavy for the crane, as for the real one. Winch or tow them, or raise the limit in the settings.
- Heavy mode on slopes, and driving over rough ground with a load on the crane, have not been tested.
- Loads are moved by scripts and not by the ropes of the engine, because those turned vehicles over.
