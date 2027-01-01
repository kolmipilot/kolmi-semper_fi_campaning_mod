#include "..\script_component.hpp"
/*
 * Author: D.Anderson
 * Moidfied by: kolmipilot
 * Executed locally on dead player. Sets respawn time to the next wave, or blocks respawn without tickets.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Tickets <NUMBER>
 *
 * Return Value:
 * Time to respawn <NUMBER>
 *
 * Public: No
 */

params ["_unit", "_tickets"];

private _startTime = missionNamespace getVariable ["dAn_Respawn_MissionStartTime", serverTime];
private _respawnInterval = (missionNamespace getVariable [QGVAR(Times), 60]) max 1;
private _elapsed = serverTime - _startTime;
private _waveNumber = floor (_elapsed / _respawnInterval) + 1;

private _toRespawn = if (_tickets > 0) then {
    (_waveNumber * _respawnInterval) - _elapsed
} else {
    1e10
};
setPlayerRespawnTime _toRespawn;

private _msg = format ["[RESPAWN] (Client) INFO: UID: %1, %2 Tickets: %3, Wave number: %4, Killed time: %5, Time to respawn: %6", getPlayerUID _unit, name _unit, _tickets, _waveNumber, _elapsed, _toRespawn];
if (missionNamespace getVariable ["dAn_debug", false]) then {
    _msg remoteExec ["systemChat", 0];
};
_msg remoteExec ["diag_log", 2];

_toRespawn
