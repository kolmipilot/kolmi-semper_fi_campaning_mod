#include "..\script_component.hpp"
/*
 * Author: D.Anderson
 * Moidfied by: kolmipilot
 * Executed locally on each player when respawned
 * Initiates Custom Wave Respawn System.
 *
 * Arguments:
 * 0: player <OBJECT>
 * 1: didJIP <BOOL>
 *
 * Return Value:
 * Nothing
 *
 * Public: No?
 */

/*
 * Restore Loadout, Send state upd
 */
params ["_unit", "_corpse"];
private _uid = getPlayerUID _unit;
private _playerVariable = format ["dAn_Respawn_%1", _uid];
private _playerData = missionNamespace getVariable _playerVariable;
if (isNil "_playerData") then {
    _playerData = [_unit] call FUNC(registerPlayer);
};

private _respawnTickets = ((_playerData select 1) - 1) max 0;
_playerData set [1, _respawnTickets];
_playerData set [5, true];
// Server has to know the new state, it is used when player disconnects
missionNamespace setVariable [_playerVariable, _playerData, true];

[{
    params ["_unit", "_playerLoadout"];
    if (_playerLoadout isNotEqualTo []) then {
        [_unit, _playerLoadout] call CBA_fnc_setLoadout;
    };
}, [_unit, _playerData select 2]] call CBA_fnc_execNextFrame;

private _msg = format ["[DEBUG] Player %1 respawned, UID: %2, Tickets Updated to: %3", name _unit, _uid, _respawnTickets];
// _msg remoteExec ["systemChat", 0];
_msg remoteExec ["diag_log", 2];
