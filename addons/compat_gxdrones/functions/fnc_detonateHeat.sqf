#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Detonates the HEAT warhead of a GX Hunter-SP.
 * GX_fnc_drone_payload does not control where the warhead points, which makes a shaped charge useless.
 * Here the jet follows the nose of the drone, or goes into the vehicle the drone is touching.
 *
 * Arguments:
 * 0: Drone <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

#define STANDOFF 0.5
#define RAY_BACK 1.5
#define NOSE_RANGE 4
#define CONTACT_RANGE 2.5
#define PARENTS_TIMEOUT 0.5

params ["_drone"];

// "Fired" runs on every machine and is followed by "Killed", the payload can only be used once
if (!local _drone || {!(_drone hasWeapon "GX_DRONE_PAYLOAD")}) exitWith {};
_drone removeWeapon "GX_DRONE_PAYLOAD";

// Read everything now, next frame the wreck has already bounced off the target
private _position = _drone modelToWorldWorld [0, 0, 0];
private _direction = vectorDir _drone;

// Starts behind the drone, because at high speed it can already be inside of the target
private _fnc_findVehicle = {
    params ["_rayDirection", "_range"];

    private _hits = lineIntersectsSurfaces [
        _position vectorDiff (_rayDirection vectorMultiply RAY_BACK),
        _position vectorAdd (_rayDirection vectorMultiply _range),
        _drone, objNull, true, 1, "FIRE", "GEOM"
    ];
    if (_hits isEqualTo []) exitWith {[]};

    (_hits select 0) params ["_hitPosition", "", "_object", "_parent"];
    if (isNull _object) then {_object = _parent};
    if (["LandVehicle", "Air", "Ship"] findIf {_object isKindOf _x} == -1) exitWith {[]};

    [_object, _hitPosition]
};

private _contact = [_direction, NOSE_RANGE] call _fnc_findVehicle;

// Nose points past the vehicle (glancing hit, GX autopilot), use the vehicle the drone is touching
if (_contact isEqualTo []) then {
    {
        private _toVehicle = _position vectorFromTo (aimPos _x);
        private _result = [_toVehicle, CONTACT_RANGE] call _fnc_findVehicle;
        if (_result isNotEqualTo [] && {(_result select 0) isEqualTo _x}) exitWith {
            _contact = _result;
            _direction = _toVehicle;
        };
    } forEach ((nearestObjects [ASLToAGL _position, ["LandVehicle", "Air", "Ship"], 15]) - [_drone]);
};

_contact params [["_target", objNull], ["_hitPosition", _position]];
if (!isNull _target) then {
    _position = _hitPosition vectorDiff (_direction vectorMultiply STANDOFF);
};

private _side = _direction vectorCrossProduct [0, 0, 1];
if (vectorMagnitude _side < 0.01) then {_side = [1, 0, 0]};
private _up = vectorNormalized (_side vectorCrossProduct _direction);

// Same order of fallbacks as GX, so that the operator gets the kill
private _operator = (UAVControl _drone) select 0;
if (isNull _operator) then {_operator = _drone getVariable ["GX_Drones_Deployer", objNull]};
if (isNull _operator && {hasInterface}) then {
    _operator = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", player];
};

// Target may move before the warhead goes off, keep the aim relative to it
private _aim = if (isNull _target) then {
    [_position, _direction, _up]
} else {
    [_target worldToModel ASLToAGL _position, _target vectorWorldToModel _direction, _target vectorWorldToModel _up]
};

// Other "Killed" event handlers of GX still need the drone in this frame
[{
    params ["_drone", "_operator", "_target", "_aim", "_position"];

    if (!isNull _operator && {getConnectedUAV _operator isEqualTo _drone}) then {
        _operator connectTerminalToUAV objNull;
    };
    deleteVehicleCrew _drone;
    deleteVehicle _drone;

    private _warhead = createVehicle [QGVAR(warhead_heat), ASLToAGL _position, [], 0, "CAN_COLLIDE"];
    _warhead setPosASL _position;
    if (!isNull _operator) then {
        [_warhead, [_operator, _operator]] remoteExec ["setShotParents", 2];
    };

    private _fnc_trigger = {
        params ["_drone", "_warhead", "_operator", "_target", "_aim"];
        _aim params ["_position", "_direction", "_up"];

        if (!isNull _target) then {
            _position = _target modelToWorldWorld _position;
            _direction = _target vectorModelToWorld _direction;
            _up = _target vectorModelToWorld _up;
        };

        _warhead setPosASL _position;
        _warhead setVectorDirAndUp [_direction, _up];
        triggerAmmo _warhead;
    };

    // Wait until the drone is gone, otherwise the jet hits its wreck
    [{
        params ["_drone", "_warhead", "_operator"];
        isNull _drone && {isNull _operator || {((getShotParents _warhead) param [1, objNull]) isEqualTo _operator}}
    }, _fnc_trigger, [_drone, _warhead, _operator, _target, _aim], PARENTS_TIMEOUT, _fnc_trigger] call CBA_fnc_waitUntilAndExecute;
}, [_drone, _operator, _target, _aim, _position]] call CBA_fnc_execNextFrame;
