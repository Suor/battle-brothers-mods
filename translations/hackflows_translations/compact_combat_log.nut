// The mod finds the game's lines by their English words and shows its own numbers in place of
// those found. Here the Russian lines come to it as such English ones, they never get shown.
if (!::Hooks.hasMod("mod_compact_combat_log") || ::Rosetta.active != "ru") return;

local CL = ::CompactLog;

local function has(_line, _phrases) {
    foreach (p in _phrases) if (_line.find(p) != null) return true;
    return false;
}

local sendDamage = CL.sendDamage;
CL.sendDamage = function (_entity, _attacker, _skill, _hitInfo, _before, _lines, _eventID,
                          _data = null) {
    local name = ::Const.UI.getColorizedEntityName(_entity), item = _before.Item;
    local lines = _lines.map(function (line) {
        if (line.find(name) == null) return line;
        if (has(line, [" лишая сознания ", " потеряв сознание"])) return name + " is struck down";
        if (has(line, [" убивает противника ", " погиб."])) return name + " has died";
        if (line.find(" получает [") == null) return line;
        return item != null && has(line, [" приходит в негодность"])
                && line.find(item.getName()) != null
            ? name + "'s " + item.getName() + " is hit for [b][/b] damage and has been destroyed!"
            : name + " is hit for [b]";
    });
    sendDamage(_entity, _attacker, _skill, _hitInfo, _before, lines, _eventID, _data);
}

local sendShieldHit = CL.sendShieldHit;
CL.sendShieldHit = function (_info, _shield, _conditionBefore, _lines, _eventID) {
    // With no shield it shows the lines as they are
    local lines = _shield == null ? _lines
        : _lines.map(@(line) has(line, ["щит", "Щит"]) ? "'s shield" : line);
    sendShieldHit(_info, _shield, _conditionBefore, lines, _eventID);
}

local callCapturing = CL.callCapturing;
CL.callCapturing = function (_env, _function, _args) {
    local ret = callCapturing(_env, _function, _args);
    ret.Lines = ret.Lines.map(@(line) line.find(" появляется на поле боя!") != null
        ? " discovered!" : line);
    return ret;
}
