<!-- markdownlint-disable MD033 -->

<p align="center">
    <img src="./logo_kolmibrem_ca.png" width="320" alt="Logo">
</p>

<h1 align="center">kolmipilot's BREM-1</h1>
<p align="center">
    <a href="https://github.com/kolmipilot/kolmibrem/releases/latest">
        <img src="https://img.shields.io/badge/Version-TMP_VERSION-blue?style=flat-square" alt="kolmipilot's BREM-1 Version">
    </a>
    <a href="https://github.com/kolmipilot/kolmibrem/issues">
        <img src="https://img.shields.io/github/issues-raw/kolmipilot/kolmibrem.svg?style=flat-square&label=Issues" alt="kolmipilot's BREM-1 Issues">
    </a>
    <a href="https://github.com/kolmipilot/kolmibrem/blob/main/LICENSE.md">
        <img src="https://files.bistudio.com/public/05cc43a8-c3a7-4355-b138-1a6b5a557da8-1" alt="kolmipilot's BREM-1 License">
    </a>
    <br>
    <img src="https://img.shields.io/github/actions/workflow/status/kolmipilot/kolmibrem/hemtt.yml?style=flat-square&label=HEMTT" alt="HEMTT check">
    <img src="https://img.shields.io/github/actions/workflow/status/kolmipilot/kolmibrem/style-check.yml?style=flat-square&label=Validate" alt="Validate tools">
</p>

<p align="center">
    <b>Requires <a href="https://github.com/CBATeam/CBA_A3/releases/latest">CBA A3</a></b>. Works with and without <a href="https://github.com/acemod/ACE3/releases/latest">ACE3</a>
</p>

**kolmipilot's BREM-1** adds the BREM-1 to Arma 3, the armoured recovery vehicle on the T-72 chassis that lifts, winches, tows and repairs damaged vehicles, for OPFOR. The model is made from scratch. Get it on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3868170441).

The vehicle is also part of [kolmipilot's Combat Engineering Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3865304707), a pack of four vehicles. You need either the pack or this mod, not both.

## Features

* **Crane:** Turns left and right a full circle, raises and lowers its boom and its hook. The load turns with it.
* **Two modes:** Up to 12 t while the vehicle can drive, up to 19 t with the blade down.
* **Main winch:** Take the cable on foot, attach it to a vehicle up to 200 m away and pull it in.
* **Towing:** Hitch a vehicle to the tow bar at the rear and drive off with it.
* **Blade:** Goes down at the front and holds the vehicle in place for heavy loads.
* **Repair:** Counts as a repair vehicle, with and without ACE. With ACE it carries spare tracks and wheels.
* **Crew of three:** Driver, commander with a 12.7 mm NSVT and smoke launchers, and mechanic, together in one modelled cabin with Russian labels.
* **Paint:** Green and three-colour camouflage.

## Quick start

1. Place **BREM-1** in Eden or Zeus under OPFOR, CSAT, Tanks.
2. To tow a wreck, stop with the rear within 12 m of it and choose **Tow: hitch to the rear** in the ACE self interaction, or in the action menu (mouse wheel) if you play without ACE.
3. To lift a vehicle, choose **Crane: normal mode**, turn the crane with Home and End until the hook is over it, choose **Crane: hook up the load** and hold Page Up.

The [guide](./docs/GUIDE.md) explains every function.

## Known limits

* Tested on a local server without players and in single player, but not yet with several players.
* Tanks are too heavy for the crane, as for the real one. Winch or tow them, or raise the limit in the settings.
* Heavy mode on slopes, and driving over rough ground with a load on the crane, have not been tested.
* Loads are moved by scripts and not by the ropes of the engine, because those turned vehicles over.

## Building

Install [HEMTT](https://hemtt.dev/installation/index.html) and Arma 3 Tools, then run these commands in the project folder:

```powershell
hemtt check
hemtt build
```

`hemtt check` validates the project. `hemtt build` creates a local test build in `.hemttout/build`.

The vehicle model is not in this repository because of its size. It is only in the release packages on GitHub and Steam.

## Requirements

* **Arma 3:** 2.20 or later, or newer if you use an ACE3 version that asks for it
* **CBA A3:** 3.19.0 or later
* **ACE3:** optional. With it, the functions are in its interaction menu, and its repair and cargo systems work with the vehicle

Everyone on a server needs the mod, and so does the server. The release contains the server key in `keys`.

## Documentation

* [Guide](./docs/GUIDE.md) - How to use the vehicle, settings, and notes for mission makers
* [Changelog](./CHANGELOG.md)
* [Specification](./SPECIFICATION.md) and [open work](./TODO.md)
* For developers: [HEMTT](./docs/skills/hemtt/skill.md), [Arma 3](./docs/skills/arma3/skill.md), [CBA](./docs/skills/cba/skill.md), [ACE3](./docs/skills/ace/skill.md), [template and tools](./docs/TEMPLATE-GUIDE.md)

## Contributing

See the [Contributing Setup & Guidelines](./.github/CONTRIBUTING.md).

## Credits

The model and textures are kolmipilot's own work.

Based on A3_Mod_Template by WOJTEK885. Includes header files from [CBA_A3](https://github.com/CBATeam/CBA_A3) and development tools derived from [ACE3](https://github.com/acemod/ACE3).

## License

kolmipilot's BREM-1 is licensed under [APL-ND](./LICENSE.md). Some files come from other projects and keep their own licenses, see [Third-party notices](./THIRD-PARTY-NOTICES.md).
