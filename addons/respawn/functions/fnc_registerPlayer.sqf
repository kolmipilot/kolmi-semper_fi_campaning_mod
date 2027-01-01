#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Creates player respawn record from the current state of the unit and broadcasts it.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Tickets <NUMBER> (default: value from respawn module)
 *
 * Return Value:
 * [name, tickets, loadout, positionASL, direction, alive] <ARRAY>
 *
 * Public: No
 */

params ["_unit", ["_tickets", missionNamespace getVariable [QGVAR(Tickets), 2]]];

private _playerData = [
    name _unit,                         // 0 - player name
    _tickets,                           // 1 - respawn tickets
    [_unit] call CBA_fnc_getLoadout,    // 2 - loadout
    getPosASL _unit,                    // 3 - position (ASL)
    getDir _unit,                       // 4 - direction
    alive _unit                         // 5 - alive state
];
missionNamespace setVariable [format ["dAn_Respawn_%1", getPlayerUID _unit], _playerData, true];

_playerData
