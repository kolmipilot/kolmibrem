---
title: Specification
status: draft 1, awaiting review
updated: 2027-01-01
tags: [kolmibrem, specification]
---

# kolmipilot's BREM-1: Specification

This draft becomes the project's source of truth once kolmipilot approves it. Tasks are in [[TODO]].

| Mark | Meaning |
|---|---|
| **[Fact]** | Checked against a source in section 7. |
| **[Decided]** | Asked for by kolmipilot, with the date. |
| **[Proposed]** | Chosen while building, not decided until kolmipilot agrees. |

## 1. Goal

**[Decided] 2027-01-01, requirements of kolmipilot:**

- **R1.** BREM-1 armoured recovery vehicle for OPFOR, as a mod of its own and later in the pack of the engineering vehicles.
- **R2.** Model, textures, damage model, ACE support, icon and template as in the other vehicle mods.
- **R3.** A working crane that also turns left and right.
- **R4.** Works with and without ACE.

## 2. The real vehicle

| Item | Value | Mark |
|---|---|---|
| Chassis | T-72 | [Fact] S1 |
| Crew | 3 | [Fact] S1 |
| Combat weight | 41 t | [Fact] S1 |
| Engine | V-84MS diesel, 840 hp | [Fact] S1 |
| Road speed, range, ford | 60 km/h, 700 km, 1.2 m | [Fact] S1 |
| Armament | One 12.7 mm NSVT, 840 rounds | [Fact] S1 |
| Crane | 12 t, outreach 4.4 m, turns 360 degrees, 3 t at the longest outreach, 19 t with pulleys | [Fact] S1 |
| Main winch | 25 t, 100 t with pulleys, 200 m of cable | [Fact] S1 |
| Blade | 3.1 m wide, at the front | [Fact] S1 |

## 3. Model

**[Proposed]** Everything is modelled from scratch. Two paints: green and three-colour camouflage. Selections `camo_hull`, `camo_super`, `camo_crane` and `camo_gear`. The labels in the cabin are Russian.

**Seats and windows.** The driver sits in the centre line. The window is at roof level on the top edge of the glacis, as on the real vehicle. The windows of commander and mechanic are about 0.25 m above the roof, so both look over the driver. Every window must show the horizon and the ground ahead, and nothing may stand where the legs and the hands of the crew are.

## 4. Architecture

Prefix `z\kolmibrem`, HEMTT and CBA, laid out like the Hercules mod, from which the recovery code was taken over.

| Addon | Responsibility |
|---|---|
| `main` | Macros, versions, dependency checks. |
| `common` | Helpers shared by the systems. |
| `recovery` | Towing, winch, crane and blade. |
| `vehicle` | Vehicle config, model, textures, crew. |

`vehicle` depends on `recovery`, and `recovery` on `common`. The server decides and checks requests, players who join late see the right state, tunable values are CBA settings, and all player-facing text is in `stringtable.xml` in English and Polish.

## 5. How the recovery equipment works

All **[Proposed]**. The numbers are at the top of `addons/recovery/script_component.hpp` or CBA settings. Scripts steer the loads, because ropes of the engine turned vehicles over in the Hercules mod. Cables, hook and tow bar are only drawn on each client.

| Part | Behaviour |
|---|---|
| Crane, turning | Animation source `crane_turn`, -1 is a full circle to the left and 1 to the right, 18 degrees per second, 9 with a load, so from the rest to the front it takes 10 seconds (kolmipilot, 2027-01-01: the first version with 30 seconds was far too slow). Only with the boom up, above phase 0.48. |
| Crane, boom | Animation source `boom`, 0 folded, 0.615 working position (40 degrees), 1 is 65 degrees. While the crane is on it goes down only to 0.48. |
| Crane, folding | Turns back first, then lays the boom down. |
| Crane, normal mode | Up to 12 t (setting). Speed limit 12 km/h with a load (setting). |
| Crane, heavy mode | The blade goes into the ground and the vehicle is held in place. Up to 19 t (setting). |
| Load | Turns with the crane. A long vehicle hangs across the boom. If it falls more than 1.2 m behind the hook, the crane stops turning. Can be unhooked only near the ground. |
| Main winch | Somebody on foot takes the cable at the front and attaches it to a vehicle. The crew winds it in or out. 200 m of cable (setting). |
| Towing | A vehicle up to 12 m behind is drawn to a tow bar at the rear, then follows like a trailer. Speed limit 30 km/h (setting). |
| Controls | ACE self interaction, or action menu without ACE. Keys to hold: Page Up and Page Down, Home and End, Insert and Delete. Ctrl and mouse wheel in small steps. |

**Protection.** Taken over from the Hercules: the depth that a round goes through is compared with the plate that was hit, the part that is hit takes the damage, and every hit adds to one sum for the whole vehicle. The same with and without ACE. Checked by `damage_test`.

## 6. Open questions

| # | Question | Draft assumes |
|---|---|---|
| Q1 | May the crane lift tanks? | No, as the real one. The limit is a setting, up to 100 t |

## 7. Sources

- S1: [Wikipedia (Russian), BREM-1](https://ru.wikipedia.org/wiki/%D0%91%D0%A0%D0%AD%D0%9C-1)
