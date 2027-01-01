#include "..\script_component.hpp"
/*
 * Author: D.Anderson
 * Moidfied by: kolmipilot
 * Executed locally on client when player JIPs (Joins In Progress).
 * Restores player position, direction, and loadout if they reconnected.
 * If player was dead on disconnect, force respawns them (with the next wave, if they have tickets left).
 * New players are registered in respawn system.
 *
 * Arguments:
 * 0: Player <OBJECT>
 *
 * Return Value:
 * Nothing
 *
 * Public: No
 */
params ["_player"];

private _uid = getPlayerUID _player;
private _playerData = missionNamespace getVariable (format ["dAn_Respawn_%1", _uid]);
private _msg = "";

// Empty loadout = placeholder created by server for a new JIP player, there is nothing to restore
if (isNil "_playerData" || {(_playerData select 2) isEqualTo []}) then {
    if (isNil "_playerData") then {
        [_player] call FUNC(registerPlayer);
    } else {
        [_player, _playerData select 1] call FUNC(registerPlayer);
    };
    _msg = format ["[RESPAWN] (Client) UID: %1, New Player detected...", _uid];
} else {
    if (_playerData select 5) then {
        // player was alive on disconnect
        _player setDir (_playerData select 4);
        _player setPosASL (_playerData select 3);
        [_player, (_playerData select 2)] call CBA_fnc_setLoadout;
    } else {
        // forceRespawn kills the player, so respawn time and tickets are handled as after normal death
        [{
            forceRespawn (_this select 0);
            deleteVehicle (_this select 0);
        }, [_player], 5] call CBA_fnc_waitAndExecute;
    };
    _msg = format ["[RESPAWN] (Client) UID: %1, Reconnected... %2", _uid, (_playerData select 0)];
};
// _msg remoteExec ["systemChat", 0];
_msg remoteExec ["diag_log", 2];
