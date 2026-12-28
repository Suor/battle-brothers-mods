// Removals that are deaths, though vanilla adds no fallen for them
local LeftReasons = {
	["event.killer_vs_others"] = "Hanged for attempted murder",
}
// A bro an event sends away alive goes to the obituary too
local function addLeft(_bro) {
	local id = ::World.Events.m.ActiveEvent.getID();
	local reason = id in LeftReasons ? LeftReasons[id] : "Left the company";
	if ("Rosetta" in getroottable()) reason = ::Rosetta.translate(reason);
	local fallen = {
		Name = _bro.getName(),
		Time = ::World.getTime().Days,
		TimeWithCompany = ::Math.max(1, _bro.getDaysWithCompany()),
		Kills = _bro.getLifetimeStats().Kills,
		Battles = _bro.getLifetimeStats().Battles,
		// Stored translated as the game's own causes are, the obituary screen shows it verbatim
		KilledBy = reason,
		Expendable = _bro.getBackground().getID() == "background.slave"
	};
	// Legends' obituary columns: level, traits, perks
	if (::std.Util.isIn("finalizeFallen", _bro)) fallen = _bro.finalizeFallen(fallen);
	::World.Statistics.addFallen(fallen);
}

// The engine's roster is an instance and can't be patched. Adam's modhooks gives a table like this
// one, Modern Hooks alone gives the roster itself.
local function patchable(_roster) {
	if (typeof _roster != "instance") return _roster;
	local wrapper = {};
	foreach (name, _ in _roster.getclass()) {
		local member = _roster[name];
		wrapper[name] <- typeof member != "function" ? member : function (...) {
			vargv.insert(0, _roster);
			return member.acall(vargv);
		}
	}
	return wrapper;
}

local getPlayerRoster = ::World.getPlayerRoster;
::World.getPlayerRoster = function() {
	local playerRoster = patchable(getPlayerRoster());

	local remove = playerRoster.remove;
	playerRoster.remove = function(_player) {
		// vargv.insert(0, this);
		if (::FunFacts.LastFallen == null && _player.isAlive() && ::World.Events.hasActiveEvent())
			addLeft(_player);
		if (::FunFacts.LastFallen != null) {
			::FunFacts.LastFallen.FunFacts <- _player.m.FunFacts;
			::FunFacts.LastFallen = null;
		}
		local ret = remove(_player);
		// ::FunFacts.evaluateRanks();
		return ret;
	}

	// local create = playerRoster.create;
	// // _scriptName
	// playerRoster.create = function(...)
	// {
	// 	vargv.insert(0, this);
	// 	local ret = create.acall(vargv);
	// 	::FunFacts.evaluateRanks();
	// 	return ret;
	// }

	// local clear = playerRoster.clear;
	// playerRoster.clear = function(...)
	// {
	// 	vargv.insert(0, this);
	// 	local ret = clear.acall(vargv);
	// 	::FunFacts.evaluateRanks();
	// 	return ret;
	// }

	// local add = playerRoster.add;
	// // _player
	// playerRoster.add = function(...)
	// {
	// 	vargv.insert(0, this);
	// 	local ret = add.acall(vargv);
	// 	::FunFacts.evaluateRanks();
	// 	return ret;
	// }
	return playerRoster;
}
