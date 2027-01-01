#include "..\script_component.hpp"
/*
 * Author: D.Anderson
 * Moidfied by: kolmipilot
 * Executed locally on Player Killed Event
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Nothing
 *
 * Public: No
 */

/*
 * Handle Tickets, Set respawn time, Send state upd > Killed at HH:MM
 */
params ["_unit", "_killer"];

[[west], [east, resistance, civilian]] call ace_spectator_fnc_updateSides;
[[1, 2], [0]] call ace_spectator_fnc_updateCameraModes;
[[-2, -1], [0, 1, 2, 3, 4, 5, 6, 7]] call ace_spectator_fnc_updateVisionModes;

private _playerVariable = format ["dAn_Respawn_%1", getPlayerUID _unit];
private _playerData = missionNamespace getVariable _playerVariable;
if (isNil "_playerData") then {
    _playerData = [_unit] call FUNC(registerPlayer);
};

_playerData set [5, false];
missionNamespace setVariable [_playerVariable, _playerData, true];

[_unit, _playerData select 1] call FUNC(setWaveRespawnTime);
