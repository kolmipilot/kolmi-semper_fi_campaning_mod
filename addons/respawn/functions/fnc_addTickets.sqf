#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Changes players respawn tickets. Can be used to add or remove tickets from players.
 * Must run on server. Dead player gets respawn time recalculated.
 *
 * Arguments:
 * player - string
 * tickets - integer (can be negative to remove tickets)
 *
 * Return Value:
 * Nothing
 *
 * ["nick", 2] remoteExecCall ["kolmiSFCM_respawn_fnc_addTickets", 2];
 * Public: Yes/No ?
 */


params ["_player", "_tickets"];

if (!isServer) exitWith {};

private _index = allPlayers findIf {(name _x) == _player};
if (_index == -1) exitWith {
    diag_log format ["[RESPAWN] (Server) WARNING: addTickets - player %1 not found", _player];
};
private _unit = allPlayers select _index;

private _uid = getPlayerUID _unit;
private _playerVariable = format ["dAn_Respawn_%1", _uid];
private _playerData = missionNamespace getVariable _playerVariable;
if (isNil "_playerData") then {
    _playerData = [_unit] call FUNC(registerPlayer);
};

private _respawnTickets = ((_playerData select 1) + _tickets) max 0;
_playerData set [1, _respawnTickets];
// Client keeps its own copy of the data, it has to be broadcasted
missionNamespace setVariable [_playerVariable, _playerData, true];

// Player already waiting for respawn - recalculate his wave
if (!alive _unit) then {
    [_unit, _respawnTickets] remoteExecCall [QFUNC(setWaveRespawnTime), _unit];
};

diag_log format ["[RESPAWN] (Server) INFO: UID: %1, %2 tickets set to %3", _uid, name _unit, _respawnTickets];
