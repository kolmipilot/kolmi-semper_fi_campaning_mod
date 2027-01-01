class CfgAmmo {
    // Shaped charge jet, same class as the vanilla Titan / Javelin top attack penetrator
    class ammo_Penetrator_Base;
    class GVAR(penetrator_heat): ammo_Penetrator_Base {
        warheadName = "TandemHEAT";
        caliber = 60; // ~900 mm RHA at 1000 m/s
        hit = 780;
    };

    // Warhead body: blast and fragments against infantry, releases the jet along its own direction
    class GX_HUNTER_SP_EXPLOSIVE;
    class GVAR(warhead_heat): GX_HUNTER_SP_EXPLOSIVE {
        warheadName = "HE"; // Only the blast, armour is defeated by the penetrator
        hit = 150;
        indirectHit = 40; // GX original: 67
        indirectHitRange = 6; // GX original: 8.8

        submunitionAmmo = QGVAR(penetrator_heat);
        submunitionDirectionType = "SubmunitionModelDirection";
        submunitionInitSpeed = 1000;
        submunitionParentSpeedCoef = 0;
        submunitionInitialOffset[] = {0, 0, 0};

        // ACE fragmentation, lighter casing than the GX HE warhead (2300 / 590)
        ace_frag_metal = 1200;
        ace_frag_charge = 590;
    };
};
