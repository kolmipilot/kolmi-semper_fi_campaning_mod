#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Returns unit role (part of role description before @).
 * Units without role description use their class display name.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Role <STRING>
 *
 * Public: No
 */

params ["_unit"];

private _role = (roleDescription _unit splitString "@") param [0, ""];
if (_role == "") then {
    _role = getText (configOf _unit >> "displayName");
};

_role
