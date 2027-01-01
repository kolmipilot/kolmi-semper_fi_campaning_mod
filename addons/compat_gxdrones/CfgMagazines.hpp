#define HEAT_DESCRIPTION(LAUNCHER) QUOTE(Deployable UAV loitering munition with HEAT payload and secondary fragmentation effect<br/>Deployment Methods: LAUNCHER)

class CfgMagazines {
    class VehicleMagazine;
    class GX_1RND_HUNTER_SP_HE_VEHICLE: VehicleMagazine {
        displayName = "Hunter-SP (HEAT)";
        displayNameShort = "HEAT";
        descriptionShort = HEAT_DESCRIPTION(Hunter-SP Launcher);
    };
    class GX_1RND_HUNTER_SP_HE: GX_1RND_HUNTER_SP_HE_VEHICLE {
        displayName = "Hunter-SP (HEAT)";
        displayNameShort = "HEAT";
        descriptionShort = HEAT_DESCRIPTION(Hunter-SP Launcher);
    };
    class GX_14RND_HUNTER_SP_HE_VEHICLE: VehicleMagazine {
        displayName = "Hunter-SP (HEAT)";
        displayNameShort = "HEAT";
        descriptionShort = HEAT_DESCRIPTION(THeMIS Hunter-SP Launcher);
    };
};
