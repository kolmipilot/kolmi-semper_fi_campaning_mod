class CfgVehicles {
    class Plane;
    class Plane_Base_F: Plane {
        class EventHandlers;
    };
    class GX_HUNTER_SP_UAV_BASE: Plane_Base_F {
        GX_DronePayload = QGVAR(warhead_heat);

        // Replaces the GX payload script, "postinit" of this class stays untouched
        class EventHandlers: EventHandlers {
            class GX_HUNTER_SP_CORE {
                Killed = QUOTE(_this call FUNC(detonateHeat));
                Fired = QUOTE(_this call FUNC(detonateHeat));
            };
        };
    };
};
