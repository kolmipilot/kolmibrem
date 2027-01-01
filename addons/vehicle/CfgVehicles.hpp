class CfgVehicles {
    class LandVehicle;
    class Tank: LandVehicle {
        class NewTurret;
        class HitPoints;
    };
    class Tank_F: Tank {
        class HitPoints: HitPoints {
            class HitHull;
            class HitEngine;
            class HitFuel;
            class HitLTrack;
            class HitRTrack;
        };
    };

    class kolmibrem_brem1: Tank_F {
        author = AUTHOR;
        displayName = CSTRING(BREM1);
        scope = 2;
        scopeCurator = 2;
        side = 0;
        faction = "OPF_F";
        crew = "O_crew_F";
        typicalCargo[] = {"O_crew_F"};
        vehicleClass = "Support";
        editorSubcategory = "EdSubcat_Tanks";
        model = QPATHTOF(data\kolmibrem_brem1.p3d);
        editorPreview = QPATHTOF(data\preview_brem1.jpg);
        hiddenSelections[] = {"camo_hull", "camo_super", "camo_crane", "camo_gear"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\brem_hull_co.paa), QPATHTOF(data\brem_super_co.paa), QPATHTOF(data\brem_crane_co.paa), QPATHTOF(data\brem_gear_co.paa)};
        hiddenSelectionsMaterials[] = {QPATHTOF(data\brem_hull.rvmat), QPATHTOF(data\brem_super.rvmat), QPATHTOF(data\brem_crane.rvmat), QPATHTOF(data\brem_gear.rvmat)};
        class TextureSources {
            class Green {
                displayName = CSTRING(Green);
                author = AUTHOR;
                textures[] = {QPATHTOF(data\brem_hull_co.paa), QPATHTOF(data\brem_super_co.paa), QPATHTOF(data\brem_crane_co.paa), QPATHTOF(data\brem_gear_co.paa)};
                materials[] = {QPATHTOF(data\brem_hull.rvmat), QPATHTOF(data\brem_super.rvmat), QPATHTOF(data\brem_crane.rvmat), QPATHTOF(data\brem_gear.rvmat)};
                factions[] = {};
            };
            class Camo: Green {
                displayName = CSTRING(Camo);
                textures[] = {QPATHTOF(data\brem_hull_camo_co.paa), QPATHTOF(data\brem_super_camo_co.paa), QPATHTOF(data\brem_crane_camo_co.paa), QPATHTOF(data\brem_gear_co.paa)};
            };
        };
        textureList[] = {"Green", 1};
        reversed = 0; // The model is built facing +Z; the engine default turns it around

        // Crew. All three sit in one open room, the crew view LOD of the pilot. Turned out they look at the outer LODs
        hasDriver = 1;
        hideProxyInCombat = 1;
        forceHideDriver = 0;
        canHideDriver = -1;
        driverAction = "commander_mbt3_out";
        driverInAction = "Driver_MBT_02_F_in"; // Hands on the two steering levers
        driverLeftHandAnimName = "";
        driverRightHandAnimName = "";
        driverForceOptics = 0;
        viewDriverInExternal = 0;
        LODDriverTurnedIn = 1100;
        LODDriverTurnedOut = 0;
        LODDriverOpticsIn = 0;
        animationSourceHatch = "hatchDriver";
        driverCompartments = "Compartment1";
        getInAction = "GetInLow";
        getOutAction = "GetOutLow";
        memoryPointDriverOptics = "driverview";
        driverOpticsModel = "\A3\weapons_f\reticle\Optics_Driver_01_F";
        memoryPointsGetInDriver = "pos driver";
        memoryPointsGetInDriverDir = "pos driver dir";
        transportSoldier = 0;
        getInRadius = 3.5;
        class ViewPilot {
            initAngleX = -8;
            minAngleX = -65;
            maxAngleX = 85;
            initAngleY = 0;
            minAngleY = -150;
            maxAngleY = 150;
            initFov = 0.95;
            minFov = 0.25;
            maxFov = 1.25;
            minMoveX = -0.075; // Without these limits free look slides the head through the cabin
            maxMoveX = 0.075;
            minMoveY = -0.075;
            maxMoveY = 0.075;
            minMoveZ = -0.075;
            maxMoveZ = 0.1;
        };
        // ACE get-in points at the hatches instead of at the seats. Must repeat the model path exactly
        ace_quickmount_seatPositions[] = {QPATHTOF(data\kolmibrem_brem1.p3d), {
            {{}, "_target selectionPosition ['hatch_driver', 'Memory']"},
            {{-1}, "_target selectionPosition ['hatch_driver', 'Memory']"},
            {{0}, "_target selectionPosition ['hatch_commander', 'Memory']"},
            {{1}, "_target selectionPosition ['hatch_mechanic', 'Memory']"}
        }};

        // Repair vehicle: with ACE through ACE, without it like the repair trucks of the game. XEH_postInit turns the other one off
        ace_repair_canRepair = 1;
        transportRepair = 200000000;
        ace_cargo_hasCargo = 1;
        ace_cargo_space = 12;
        class ace_cargo {
            class cargo {
                CARGO_XX(ACE_Track,2);
                CARGO_XX(ACE_Wheel,3);
            };
        };

        // Protection
        armor = 700;
        armorStructural = 4;
        damageResistance = 0.02;
        crewVulnerable = 0;
        crewExplosionProtection = 0.9999; // As in the tanks of the game. Tank_F has 0.9995, with which a mine kills the crew

        // Steel in millimetres: front, side, rear, top. What is left of a hit behind the plate does the damage, see fnc_applyHit
        GVAR(plates)[] = {200, 80, 45, 30}; // The hull of the T-72
        GVAR(zones)[] = {{"boom", "HitBoom", {60, 40, 40, 40}}, {"crane", "HitBoom", {60, 40, 40, 40}}}; // Component of the fire geometry, hit point, plates
        GVAR(engineEnd) = -0.7; // The engine compartment reaches from the rear to here
        GVAR(trackTop) = 1.1;
        ace_cookoff_cookoffSelections[] = {"hatch_commander", "hatch_driver", "hatch_mechanic"};

        // Driving
        simulation = "tankX";
        maxSpeed = 60;
        enginePower = 618; // V-84MS, 840 hp
        peakTorque = 3334;
        idleRpm = 800;
        redRpm = 2300;
        maxOmega = 240.86; // redRpm in rad/s
        minOmega = 83.78; // idleRpm in rad/s
        torqueCurve[] = {{0, 0.6}, {0.3, 0.9}, {0.5, 1}, {0.7, 0.9}, {0.9, 0.7}, {1, 0.4}};
        engineMOI = 6;
        clutchStrength = 180;
        thrustDelay = 0.2;
        brakeIdleSpeed = 1.78;
        dampingRateFullThrottle = 0.3;
        dampingRateZeroThrottleClutchEngaged = 5;
        dampingRateZeroThrottleClutchDisengaged = 0.5;
        tankTurnForce = 520000;
        latency = 0.1;
        engineLosses = 25;
        transmissionLosses = 15;
        fuelCapacity = 65; // As for the tanks in the game; not litres
        ace_refuel_fuelCapacity = 1200; // Litres
        waterLeakiness = 10;
        maxFordingDepth = 1.2;
        class complexGearbox {
            GearboxRatios[] = {"R2", -2.0, "R1", -4.4, "N", 0, "D1", 4.4, "D2", 2.5, "D3", 1.35, "D4", 0.6};
            TransmissionRatios[] = {"High", 10};
            gearBoxMode = "auto";
            moveOffGear = 1;
            driveString = "D";
            neutralString = "N";
            reverseString = "R";
            gearUpMaxCoef = 0.95;
            gearDownMaxCoef = 0.85;
            gearUpMinCoef = 0.65;
            gearDownMinCoef = 0.55;
            transmissionDelay = 0.1;
        };
        numberPhysicalWheels = 12; // Tank_F assumes 16
        wheelCircumference = 2.83; // 2 * pi * 0.45 m, with the track
        class Wheels {
            class Left1 {
                boneName = "damper_l1"; // Damper bone, not the visual wheel bone
                center = "wheel_1_1_axis";
                boundary = "wheel_1_1_bound";
                side = "left";
                steering = 0;
                suspForceAppPointOffset = "wheel_1_1_axis";
                tireForceAppPointOffset = "wheel_1_1_axis";
                suspTravelDirection[] = {0, -1, 0};
                width = 0.58;
                mass = 120;
                MOI = 50;
                dampingRate = 0.1;
                dampingRateInAir = 8000;
                maxBrakeTorque = 22000;
                maxHandBrakeTorque = 45000;
                maxCompression = 0.12; // Keep equal to offset1 in model.cfg
                maxDroop = 0.12; // Keep equal to -offset0 in model.cfg
                sprungMass = 3420; // 41000 kg / 12 wheels
                springStrength = 279600; // sprungMass * 9.81 / maxDroop
                springDamperRate = 43300; // About 0.7 of critical damping
                longitudinalStiffnessPerUnitGravity = 100000;
                latStiffX = 25;
                latStiffY = 280;
                frictionVsSlipGraph[] = {{0, 1}, {0.5, 1}, {1, 1}};
            };
            class Left2: Left1 {
                boneName = "damper_l2";
                center = "wheel_1_2_axis";
                boundary = "wheel_1_2_bound";
                suspForceAppPointOffset = "wheel_1_2_axis";
                tireForceAppPointOffset = "wheel_1_2_axis";
            };
            class Left3: Left1 {
                boneName = "damper_l3";
                center = "wheel_1_3_axis";
                boundary = "wheel_1_3_bound";
                suspForceAppPointOffset = "wheel_1_3_axis";
                tireForceAppPointOffset = "wheel_1_3_axis";
            };
            class Left4: Left1 {
                boneName = "damper_l4";
                center = "wheel_1_4_axis";
                boundary = "wheel_1_4_bound";
                suspForceAppPointOffset = "wheel_1_4_axis";
                tireForceAppPointOffset = "wheel_1_4_axis";
            };
            class Left5: Left1 {
                boneName = "damper_l5";
                center = "wheel_1_5_axis";
                boundary = "wheel_1_5_bound";
                suspForceAppPointOffset = "wheel_1_5_axis";
                tireForceAppPointOffset = "wheel_1_5_axis";
            };
            class Left6: Left1 {
                boneName = "damper_l6";
                center = "wheel_1_6_axis";
                boundary = "wheel_1_6_bound";
                suspForceAppPointOffset = "wheel_1_6_axis";
                tireForceAppPointOffset = "wheel_1_6_axis";
            };
            class Right1: Left1 {
                boneName = "damper_r1";
                center = "wheel_2_1_axis";
                boundary = "wheel_2_1_bound";
                suspForceAppPointOffset = "wheel_2_1_axis";
                tireForceAppPointOffset = "wheel_2_1_axis";
                side = "right";
            };
            class Right2: Left1 {
                boneName = "damper_r2";
                center = "wheel_2_2_axis";
                boundary = "wheel_2_2_bound";
                suspForceAppPointOffset = "wheel_2_2_axis";
                tireForceAppPointOffset = "wheel_2_2_axis";
                side = "right";
            };
            class Right3: Left1 {
                boneName = "damper_r3";
                center = "wheel_2_3_axis";
                boundary = "wheel_2_3_bound";
                suspForceAppPointOffset = "wheel_2_3_axis";
                tireForceAppPointOffset = "wheel_2_3_axis";
                side = "right";
            };
            class Right4: Left1 {
                boneName = "damper_r4";
                center = "wheel_2_4_axis";
                boundary = "wheel_2_4_bound";
                suspForceAppPointOffset = "wheel_2_4_axis";
                tireForceAppPointOffset = "wheel_2_4_axis";
                side = "right";
            };
            class Right5: Left1 {
                boneName = "damper_r5";
                center = "wheel_2_5_axis";
                boundary = "wheel_2_5_bound";
                suspForceAppPointOffset = "wheel_2_5_axis";
                tireForceAppPointOffset = "wheel_2_5_axis";
                side = "right";
            };
            class Right6: Left1 {
                boneName = "damper_r6";
                center = "wheel_2_6_axis";
                boundary = "wheel_2_6_bound";
                suspForceAppPointOffset = "wheel_2_6_axis";
                tireForceAppPointOffset = "wheel_2_6_axis";
                side = "right";
            };
        };

        // Effects
        // The track textures move with the vehicle. One texture repeat is 8 shoes, 1.096 m
        selectionLeftOffset = "PasOffsetL";
        selectionRightOffset = "PasOffsetP";
        tracksSpeed = 2.17; // 1 moves the texture at 0.46 of the ground speed

        memoryPointTrack1L = "track_ll";
        memoryPointTrack1R = "track_lr";
        memoryPointTrack2L = "track_rl";
        memoryPointTrack2R = "track_rr";
        memoryPointSupply = "supply";
        class Exhausts {
            class Exhaust1 {
                position = "exhaust";
                direction = "exhaust_dir";
                effect = "ExhaustEffectTankBack";
            };
        };
        class Reflectors {
            class Left {
                color[] = {1900, 1800, 1700};
                ambient[] = {5, 5, 5};
                position = "light_l";
                direction = "light_l_dir";
                hitpoint = "light_l";
                selection = "light_l";
                size = 1;
                innerAngle = 90;
                outerAngle = 165;
                coneFadeCoef = 10;
                intensity = 1;
                useFlare = 1;
                dayLight = 0;
                flareSize = 1;
                class Attenuation {
                    start = 1;
                    constant = 0;
                    linear = 0;
                    quadratic = 0.25;
                    hardLimitStart = 60;
                    hardLimitEnd = 90;
                };
            };
            class Right: Left {
                position = "light_r";
                direction = "light_r_dir";
                hitpoint = "light_r";
                selection = "light_r";
            };
        };
        aggregateReflectors[] = {{"Left", "Right"}};

        // Tank_F has no engine or track sounds of its own. These are the ones of the Slammer, from A3_Sounds_F
        soundGetIn[] = {"A3\Sounds_F_EPB\Tracked\noises\get_in_out.wss", 0.56234133, 1};
        soundGetOut[] = {"A3\Sounds_F_EPB\Tracked\noises\get_in_out.wss", 0.56234133, 1, 20};
        soundEngineOnInt[] = {"A3\Sounds_F\vehicles2\armor\MBT_01\MBT_01_Engine_Int_Start.wss", 0.56234133, 1};
        soundEngineOffInt[] = {"A3\Sounds_F\vehicles2\armor\MBT_01\MBT_01_Engine_Int_Stop.wss", 0.56234133, 1};
        soundEngineOnExt[] = {"A3\Sounds_F\vehicles2\armor\MBT_01\MBT_01_Engine_Ext_Start.wss", 6.3095737, 1, 100};
        soundEngineOffExt[] = {"A3\Sounds_F\vehicles2\armor\MBT_01\MBT_01_Engine_Ext_Stop.wss", 6.3095737, 1, 100};
        class Sounds {
            soundSetsInt[] = {
                "MBT_01_Engine_RPM0_INT_SoundSet",
                "MBT_01_Engine_RPM1_INT_SoundSet",
                "MBT_01_Engine_RPM2_INT_SoundSet",
                "MBT_01_Engine_RPM3_INT_SoundSet",
                "MBT_01_Engine_RPM4_INT_SoundSet",
                "MBT_01_Engine_RPM5_INT_SoundSet",
                "MBT_01_Engine_RPM6_INT_SoundSet",
                "MBT_01_Engine_INT_Burst_SoundSet",
                "MBT_01_Tracks_01_INT_SoundSet",
                "MBT_01_Tracks_02_INT_SoundSet",
                "MBT_01_Tracks_03_INT_SoundSet",
                "MBT_01_Tracks_04_INT_SoundSet",
                "MBT_01_Tracks_05_INT_SoundSet",
                "MBT_01_Tracks_06_INT_SoundSet",
                "MBT_01_Interior_Tone_Engine_Off_SoundSet",
                "MBT_01_Interior_Tone_Engine_On_SoundSet",
                "MBT_01_Rattling_INT_SoundSet",
                "MBT_01_Rain_INT_SoundSet",
                "MBT_01_Tracks_Brake_Hard_INT_SoundSet",
                "MBT_01_Tracks_Brake_Soft_INT_SoundSet",
                "MBT_01_Tracks_Turn_Hard_INT_SoundSet",
                "MBT_01_Tracks_Turn_Soft_INT_SoundSet",
                "MBT_01_Drive_Water_INT_SoundSet",
                "MBT_01_Drive_Dirt_INT_SoundSet",
                "Tracks_Movement_Dirt_Int_01_SoundSet",
                "Tracks_Surface_Soft_Int_SoundSet",
                "Tracks_Surface_Sand_Int_SoundSet",
                "Tracks_Surface_Squeaks_Soft_Int_SoundSet",
                "Tracks_Surface_Squeaks_Hard_Int_SoundSet",
                "Tanks_Material_Strain_Int_SoundSet",
                "Tank_General_Collision_Int_SoundSet"
            };
            soundSetsExt[] = {
                "MBT_01_Engine_RPM0_EXT_SoundSet",
                "MBT_01_Engine_RPM1_EXT_SoundSet",
                "MBT_01_Engine_RPM2_EXT_SoundSet",
                "MBT_01_Engine_RPM3_EXT_SoundSet",
                "MBT_01_Engine_RPM4_EXT_SoundSet",
                "MBT_01_Engine_RPM5_EXT_SoundSet",
                "MBT_01_Engine_RPM6_EXT_SoundSet",
                "MBT_01_Engine_EXT_Burst_SoundSet",
                "MBT_01_Tracks_01_EXT_SoundSet",
                "MBT_01_Tracks_02_EXT_SoundSet",
                "MBT_01_Tracks_03_EXT_SoundSet",
                "MBT_01_Tracks_04_EXT_SoundSet",
                "MBT_01_Tracks_05_EXT_SoundSet",
                "MBT_01_Tracks_06_EXT_SoundSet",
                "MBT_01_Rain_EXT_SoundSet",
                "MBT_01_Tracks_Brake_Hard_EXT_SoundSet",
                "MBT_01_Tracks_Brake_Soft_EXT_SoundSet",
                "MBT_01_Tracks_Turn_Hard_EXT_SoundSet",
                "MBT_01_Tracks_Turn_Soft_EXT_SoundSet",
                "MBT_01_Drive_Water_EXT_SoundSet",
                "MBT_01_Drive_Dirt_EXT_SoundSet",
                "Tracks_Movement_Dirt_Ext_01_SoundSet",
                "Tracks_Surface_Soft_Ext_SoundSet",
                "Tracks_Surface_Sand_Ext_SoundSet",
                "Tracks_Surface_Squeaks_Soft_Ext_SoundSet",
                "Tracks_Surface_Squeaks_Hard_Ext_SoundSet",
                "Tank_General_Collision_SoundShader"
            };
        };

        class HitPoints: HitPoints {
            class HitHull: HitHull {
                name = "hit_hull";
                visual = "-";
                armor = 1.15;
                radius = 0.4;
                passThrough = 1;
                explosionShielding = 0.2;
                minimalHit = 0.18; // Keeps 30 mm rounds from wearing it down
            };
            class HitEngine: HitEngine {
                name = "hit_engine";
                visual = "-";
                armor = 0.65;
                radius = 0.35;
                passThrough = 1;
                explosionShielding = 0.2;
                minimalHit = 0.24;
            };
            class HitFuel: HitFuel {
                name = "hit_fuel";
                visual = "-";
            };
            class HitLTrack: HitLTrack {
                name = "hit_ltrack";
                visual = "-";
                armor = 0.6;
                radius = 0.4;
                passThrough = 0;
                explosionShielding = 1.4;
                minimalHit = 0.08;
            };
            class HitRTrack: HitRTrack {
                name = "hit_rtrack";
                visual = "-";
                armor = 0.6;
                radius = 0.4;
                passThrough = 0;
                explosionShielding = 1.4;
                minimalHit = 0.08;
            };
            class HitBoom { // From 0.9 on the recovery addon does not move the boom any more
                name = "hit_boom";
                material = -1;
                visual = "-";
                armor = 0.35;
                radius = 0.35;
                passThrough = 0;
                explosionShielding = 1;
                minimalHit = 0.1;
            };
        };

        class Turrets {
            class CommanderTurret: NewTurret {
                gunnerName = CSTRING(Commander);
                body = "commander_turret";
                gun = "commander_gun";
                animationSourceBody = "commander_turret";
                animationSourceGun = "commander_gun";
                animationSourceHatch = "hatchCommander";
                proxyType = "CPCommander";
                proxyIndex = 1;
                primaryGunner = 1;
                primaryObserver = 1;
                commanding = 2;
                weapons[] = {"HMG_NSVT", "SmokeLauncher"};
                magazines[] = {
                    "150Rnd_127x108_Ball", "150Rnd_127x108_Ball", "150Rnd_127x108_Ball", "150Rnd_127x108_Ball", "150Rnd_127x108_Ball", "50Rnd_127x108_Ball",
                    "SmokeLauncherMag", "SmokeLauncherMag"
                };
                memoryPointGun = "usti hlavne";
                gunBeg = "usti hlavne"; // Muzzle
                gunEnd = "konec hlavne"; // Receiver
                selectionFireAnim = "zasleh"; // Muzzle flash proxy, hidden unless firing
                soundServo[] = {"A3\Sounds_F\vehicles\armor\noises\servo_armor_comm.wss", 0.56234133, 1, 30};
                soundServoVertical[] = {"A3\Sounds_F\vehicles\armor\noises\servo_armor_comm.wss", 0.56234133, 1, 30};
                minElev = -5;
                maxElev = 75;
                initElev = 0;
                maxHorizontalRotSpeed = 1.2; // By hand
                maxVerticalRotSpeed = 1.2;
                minTurn = -360; // The gun and the commander turn together round the cupola
                maxTurn = 360;
                initTurn = 0;
                stabilizedInAxes = 0;
                memoryPointsGetInGunner = "pos commander";
                memoryPointsGetInGunnerDir = "pos commander dir";
                memoryPointGunnerOptics = "commanderview";
                gunnerOpticsModel = ""; // Inside he has only the vision blocks, no sight view
                memoryPointGunnerOutOptics = "gunnerview"; // Over the sights of the NSVT
                gunnerOutOpticsModel = "\A3\weapons_f\reticle\optics_empty"; // Must not be empty, or there is no sight view
                gunnerOutForceOptics = 0;
                gunnerForceOptics = 0;
                forceHideGunner = 0;
                canHideGunner = -1; // With 0 the game treats him as always turned out
                viewGunnerInExternal = 0;
                inGunnerMayFire = 1; // For the smoke launchers. fnc_holdFire keeps the NSVT quiet
                outGunnerMayFire = 1;
                gunnerAction = "gunner_offroad01"; // Stands with the hands at the grips of the NSVT
                gunnerLeftHandAnimName = "commander_gun"; // Hands follow the elevation of the gun
                gunnerRightHandAnimName = "commander_gun";
                gunnerInAction = "Commander_MBT_01_cannon_F_in";
                gunnerGetInAction = "GetInLow";
                gunnerGetOutAction = "GetOutLow";
                gunnerCompartments = "Compartment1";
                LODTurnedIn = 1100;
                LODTurnedOut = 0;
                LODOpticsIn = 0;
                turretInfoType = ""; // Iron sights
                class HitPoints { // Complete: naming NewTurret's own class here would replace NewTurret for all tanks
                    class HitTurret {
                        name = "hit_turret";
                        material = -1;
                        visual = "-";
                        armor = 0.8;
                        radius = 0.3;
                        passThrough = 0;
                        explosionShielding = 0.2;
                        minimalHit = 0.14;
                        isTurret = 1;
                    };
                    class HitGun {
                        name = "hit_gun";
                        material = -1;
                        visual = "-";
                        armor = 0.3;
                        radius = 0.2;
                        passThrough = 0;
                        explosionShielding = 1;
                        minimalHit = 0.1;
                        isGun = 1;
                    };
                };
                class ViewGunner {
                    initAngleX = -8;
                    minAngleX = -65;
                    maxAngleX = 85;
                    initAngleY = 0;
                    minAngleY = -150;
                    maxAngleY = 150;
                    initFov = 0.95;
                    minFov = 0.25;
                    maxFov = 1.25;
                    minMoveX = -0.075; // Without these limits free look slides the head through the cabin
                    maxMoveX = 0.075;
                    minMoveY = -0.075;
                    maxMoveY = 0.075;
                    minMoveZ = -0.075;
                    maxMoveZ = 0.1;
                };
                class ViewOptics {
                    initAngleX = 0;
                    minAngleX = -30;
                    maxAngleX = 30;
                    initAngleY = 0;
                    minAngleY = -100;
                    maxAngleY = 100;
                    initFov = 0.7;
                    minFov = 0.1;
                    maxFov = 0.9;
                    visionMode[] = {"Normal", "NVG"};
                    minMoveX = 0;
                    maxMoveX = 0;
                    minMoveY = 0;
                    maxMoveY = 0;
                    minMoveZ = 0;
                    maxMoveZ = 0;
                };
            };
            // Sits beside the driver and works the crane, the winch and the blade
            class MechanicTurret: NewTurret {
                gunnerName = CSTRING(Mechanic);
                body = "mechanic_turret";
                gun = "mechanic_gun";
                animationSourceBody = "mechanic_turret";
                animationSourceGun = "mechanic_gun";
                animationSourceHatch = "hatchMechanic";
                proxyType = "CPGunner";
                proxyIndex = 1;
                primaryGunner = 0;
                primaryObserver = 0;
                commanding = 1;
                weapons[] = {};
                magazines[] = {};
                soundServo[] = {};
                soundServoVertical[] = {};
                minElev = -30;
                maxElev = 40;
                initElev = 0;
                minTurn = -100;
                maxTurn = 100;
                initTurn = 0;
                memoryPointsGetInGunner = "pos mechanic";
                memoryPointsGetInGunnerDir = "pos mechanic dir";
                memoryPointGunnerOptics = "mechanicview";
                gunBeg = "hatch_mechanic";
                gunnerOpticsModel = "\A3\weapons_f\reticle\Optics_Driver_01_F";
                gunnerForceOptics = 0;
                forceHideGunner = 0;
                canHideGunner = -1;
                viewGunnerInExternal = 0;
                gunnerAction = "commander_mbt3_out";
                gunnerInAction = "Gunner_MBT_01_cannon_F_in"; // Hands on the levers
                gunnerGetInAction = "GetInLow";
                gunnerGetOutAction = "GetOutLow";
                gunnerCompartments = "Compartment1";
                LODTurnedIn = 1100;
                LODTurnedOut = 0;
                LODOpticsIn = 0;
                turretInfoType = "";
                class HitPoints {};
                class ViewGunner {
                    initAngleX = -8;
                    minAngleX = -65;
                    maxAngleX = 85;
                    initAngleY = 0;
                    minAngleY = -150;
                    maxAngleY = 150;
                    initFov = 0.95;
                    minFov = 0.25;
                    maxFov = 1.25;
                    minMoveX = -0.075; // Without these limits free look slides the head through the cabin
                    maxMoveX = 0.075;
                    minMoveY = -0.075;
                    maxMoveY = 0.075;
                    minMoveZ = -0.075;
                    maxMoveZ = 0.1;
                };
                class ViewOptics {
                    initAngleX = 0;
                    minAngleX = -30;
                    maxAngleX = 30;
                    initAngleY = 0;
                    minAngleY = -100;
                    maxAngleY = 100;
                    initFov = 0.7;
                    minFov = 0.1;
                    maxFov = 0.9;
                    visionMode[] = {"Normal", "NVG"};
                    minMoveX = 0;
                    maxMoveX = 0;
                    minMoveY = 0;
                    maxMoveY = 0;
                    minMoveZ = 0;
                    maxMoveZ = 0;
                };
            };
        };

        // The tubes are fixed to the hull and fire forward: two salvos of two
        smokeLauncherGrenadeCount = 2;
        smokeLauncherVelocity = 14;
        smokeLauncherOnTurret = 0;
        smokeLauncherAngle = 90;
        GVAR(smokeCaps)[] = {"smoke_salvo_1", "smoke_salvo_2"}; // Animation sources in the order of the salvos: 1 hides the caps
        GVAR(smokeTubes)[] = { // Tubes of each salvo. The memory points <name>_a and <name>_b are the mouth and a point in front of it
            {"smoke_tube_1_1", "smoke_tube_1_2"},
            {"smoke_tube_2_1", "smoke_tube_2_2"}
        };
        GVAR(smokeCapModel) = QPATHTOF(data\brem_smoke_cap.p3d); // Flies away when a tube fires

        EGVAR(recovery,enabled) = 1; // Read by the recovery addon, which uses the animation sources and memory points of the model

        class AnimationSources {
            class boom {
                source = "user";
                animPeriod = 6; // The recovery addon moves it at half the speed with a load
                initPhase = 0;
                sound = "ServoRampSound_2";
                soundPosition = "boom_axis";
            };
            class crane_turn { // 1 is a full turn to the right, -1 a full turn to the left
                source = "user";
                animPeriod = 20; // 18 degrees per second, half of it with a load. The recovery addon sets the phase itself while somebody turns the crane
                initPhase = 0;
            };
            class spade {
                source = "user";
                animPeriod = 3;
                initPhase = 0;
                sound = "ServoRampSound_2";
                soundPosition = "spade_axis";
            };
            class HitLTrack_src { // Takes a destroyed track off its wheels in data\model.cfg
                source = "Hit";
                hitpoint = "HitLTrack";
                raw = 1;
            };
            class HitRTrack_src: HitLTrack_src {
                hitpoint = "HitRTrack";
            };
            class smoke_salvo_1 {
                source = "user";
                animPeriod = 0.001;
                initPhase = 0;
            };
            class smoke_salvo_2: smoke_salvo_1 {};
            class tow_bar { // 1 hides the stowed tow bar while it is in use
                source = "user";
                animPeriod = 0.001;
                initPhase = 0;
            };
        };
    };

    class kolmibrem_brem1_camo: kolmibrem_brem1 {
        author = AUTHOR;
        displayName = CSTRING(BREM1_Camo);
        editorPreview = QPATHTOF(data\preview_brem1_camo.jpg);
        hiddenSelectionsTextures[] = {QPATHTOF(data\brem_hull_camo_co.paa), QPATHTOF(data\brem_super_camo_co.paa), QPATHTOF(data\brem_crane_camo_co.paa), QPATHTOF(data\brem_gear_co.paa)};
        textureList[] = {"Camo", 1};
    };
};
