# GX Drones Compat

Compatibility for [GX - Drones](https://steamcommunity.com/sharedfiles/filedetails/?id=3460981677). Loaded only if GX - Drones is present.

Replaces the HE warhead of the Hunter-SP with HEAT (Titan / Javelin class penetrator) that keeps a smaller blast and fragmentation effect against infantry. Works for every way of launching it: launcher, THeMIS, editor and Zeus.

- `CfgAmmo.hpp` - warhead (blast) and penetrator values
- `functions/fnc_detonateHeat.sqf` - replaces `GX_fnc_drone_payload` for the Hunter-SP and aims the jet
