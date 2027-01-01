// One battle of the stand: our grown company under Autopilot New against a party the game rolled
::Seconds <- {};
::Sim <- {
    Knobs = {}, MaxRounds = 50, Deaths = [],
    Factions = {BanditRaiders = "Bandits", BanditBoss = "Bandits", Thugs = "Bandits",
        BanditRoamers = "Bandits", BanditDefenders = "Bandits", Barbarians = "Barbarians",
        OrcRaiders = "Orcs", GoblinRaiders = "Goblins",
        Zombies = "Zombies", ZombiesAndGhosts = "Zombies", Necromancer = "Zombies",
        Ghosts = "Zombies", UndeadArmy = "Undead",
        Vampires = "Undead", RF_DraugrBarrows = "Undead", Direwolves = "Beasts", Unhold = "Beasts",
        Spiders = "Beasts", Ghouls = "Beasts", Alps = "Beasts", Schrats = "Beasts",
        NomadRaiders = "OrientalBandits", BanditCamp = "Bandits", BanditRuins = "Bandits",
        BanditHideout = "Bandits", Noble = "NobleHouse"},
    // As bandits' lairs of the world map have it: what is built there, its walls
    Camps = {
        BanditCamp = [["tactical.human_camp", null], "Palisade"],
        BanditRuins = [["tactical.ruins", "tactical.human_camp"], "WallsAndPalisade"],
        BanditHideout = [["tactical.human_camp", null], "None"]
    },
    function camp(_p, _party) {
        local lair = this.Camps[_party], place = clone ::Const.Tactical.LocationTemplate;
        place.Template = clone lair[0];
        place.Fortification = ::Const.Tactical.FortificationType[lair[1]];
        place.CutDownTrees = true;
        place.OwnedByFaction = _p.Entities[0].Faction;
        _p.LocationTemplate = place;
        _p.IsAttackingLocation = true;
        _p.CombatID = "LocationBattle";
    },
    function party(_b) {
        // Each battle rolls its party by itself: the roll of resources moves wins a lot
        if (_b.party == "Thugs") return ::Tales.thugs(_b.res);
        ::Math.seedRandom(_b.seed);
        local type = ::Const.FactionType[this.Factions[_b.party]];
        // Who sits in any lair in the contract to drive brigands away
        local list = _b.party in this.Camps ? "BanditDefenders" : _b.party;
        local owner = ::World.FactionManager.getFactionOfType(type), faction = owner.getID();
        // Nobles are friends of a new company
        if (_b.party == "Noble") owner.setIsTemporaryEnemy(true);
        for (local i = 0; i < 100; i++) {
            local into = [];
            ::Const.World.Common.addUnitsToCombat(into, ::Const.World.Spawn[list], _b.res,
                faction);
            local has = function (_who) {
                foreach (u in into) if (u.Script.find(_who) != null) return true;
                return false;
            };
            if ("with" in _b && !has(_b["with"])) continue;
            if ("without" in _b && has(_b["without"])) continue;
            if ("many" in _b && into.len() < _b.many) continue;
            return into;
        }
        throw "no such party: " + _b.id + " of " + _b.res;
    },
    // Knobs are paths from the root: "Autopilot.HoldRounds" = 0
    function setKnobs(_knobs) {
        foreach (path, value in _knobs) {
            local at = getroottable(), keys = split(path, ".");
            foreach (k in keys.slice(0, keys.len() - 1)) at = at[k];
            // Weights holds only those changed
            local isWeight = "Weights" in ::Autopilot && at == ::Autopilot.Weights;
            if (!isWeight && !(keys.top() in at)) throw "no knob " + path;
            at[keys.top()] <- value;
        }
    },
    // So many of those behind have a dog, polearms first
    Dogs = 0, Dog = "wardog", DogsMode = "atwill",
    function dogs() {
        if (this.Dogs == 0) return;
        ::APT.setting("dogsMode", this.DogsMode);
        local men = ::World.getPlayerRoster().getAll();
        men = men.slice(::Math.max(0, men.len() - 5));
        for (local i = 0; i < this.Dogs; i++)
            ::Tales.equip(men[i], "scripts/items/accessory/" + this.Dog + "_item");
    },
    // So many of those behind have a tamed beast, one of Accessory Companions' TypeList, grown to a
    // level. Its own quirks are rolled, so they go by the battle's seed
    Beasts = 0, Beast = "Spider", BeastLevel = 5,
    function beasts() {
        if (this.Beasts == 0) return;
        ::APT.setting("dogsMode", this.DogsMode);
        local men = ::World.getPlayerRoster().getAll();
        men = men.slice(::Math.max(0, men.len() - 5));
        for (local i = 0; i < this.Beasts; i++) {
            local item = ::new("scripts/items/accessory/wardog_item");
            item.setType(::Const.Companions.TypeList[this.Beast]);
            item.setXP(::Const.LevelXP[this.BeastLevel - 1]);
            item.updateLevel();
            ::Tales.equip(men[i], item);
        }
    },
    // So many have a whip in the bag: one-handed too, so no blow or shield is lost to it. Each
    // company has both men
    Whips = 0,
    function whips() {
        foreach (b in ::World.getPlayerRoster().getAll()) {
            local i = ["dodge 4", "nimble 7"].find(b.getName());
            if (i != null && i < this.Whips)
                b.getItems().addToBag(::new("scripts/items/weapons/battle_whip"));
        }
    },
    // Who of ::Seconds a grown company has in place of its second polearm: "sergeant", "bard" or
    // "none". By default a sergeant from level 11 on
    Second = "", Hands = {sergeant = ["tools/player_banner"],
        bard = ["weapons/lute", "+weapons/arming_sword"]},
    function second(_b) {
        local n = [7, 11, 15].find(_b.level);
        local who = this.Second != "" ? this.Second : _b.level >= 11 ? "sergeant" : "none";
        if (who == "none" || n == null) return;
        local c = _b.company % ::Men.len(), aside = _b.part == "check" ? ::Men.len() : 0;
        local man = ::Seconds[who][c + aside][n], worn = ::Grow.Worn.light[n];
        man.items <- ["armor/" + worn[0], "helmets/" + worn[1]];
        man.items.extend(this.Hands[who]);
        ::Men[c][n].back12 = ::Trees[c + "|back12"] = man;
    },
    // Another make-up of a grown company, a letter is big for the first: S 4 shooters or 2,
    // P 4 polearms or 2, D heavy armor to 3 shields and a two-hander or to 1 and 3, T the two
    // toughest at the ends of the front or amid it, F shooters at the ends of the second row or
    // amid it. The front is the rest of twelve, heavy sets are always 4
    Mix = "",
    function mixed(_letter) {
        return this.Mix.find(_letter) != null;
    },
    function mix(_b) {
        local n = [7, 11, 15].find(_b.level);
        if (this.Mix == "" || n == null) return;
        local c = _b.company % ::Men.len(), next = (c + 1) % ::Men.len();
        // Company has too few of these
        foreach (role in ["twohand2", "nimble6"]) {
            ::Men[c][n]["next_" + role] <- ::Men[next][n][role];
            ::Trees[c + "|next_" + role] <- ::Trees[next + "|" + role];
        }
        local back = ["bow14", "xbow17"], poles = ["back11", "back12"];
        if (this.mixed("S")) back.extend(["bow16", "thrower10"]);
        if (this.mixed("P")) poles.extend(["back13", "back15"]);
        local front = this.mixed("D") ? ["shield1", "twohand2", "shield3", "shield8"]
            : ["shield1", "twohand2", "twohand5", "next_twohand2"];
        front.extend(["nimble6", "nimble7", "dodge4", "next_nimble6"]
            .slice(0, 8 - back.len() - poles.len()));
        // Polearms side by side or as many on both sides: pikes and billhooks go by turns
        local half = back.len() / 2, row = [], from = (9 - back.len() - poles.len()) / 2;
        if (this.mixed("F")) {
            from = 0;
            row.extend(back.slice(0, half));
            row.resize((9 - poles.len()) / 2);
            row.extend(poles);
            row.resize(9 - half);
            row.extend(back.slice(half));
        } else {
            row.extend(poles.slice(0, poles.len() / 2));
            row.extend(back);
            row.extend(poles.slice(poles.len() / 2));
        }
        local line = [];
        foreach (i, who in front) line.push([who, (9 - front.len()) / 2 + i]);
        foreach (i, who in row) if (who != null) line.push([who, 9 + from + i]);
        ::SimMen.Line = line;
    },
    // Average blows to fell him, by hitpoints and armor alone
    function toughness(_b) {
        local P = ::Const.BodyPart, chance = 65 - _b.getCurrentProperties().getMeleeDefense();
        return (_b.getHitpointsMax() + 0.25 * _b.getArmorMax(P.Head)
            + 0.75 * _b.getArmorMax(P.Body)) / ::Math.maxf(5, ::Math.minf(95, chance));
    },
    function placeTough(_b) {
        if (this.Mix == "" || [7, 11, 15].find(_b.level) == null) return;
        local front = ::World.getPlayerRoster().getAll()
            .filter(@(_, b) b.getPlaceInFormation() < 9);
        local from = (9 - front.len()) / 2, tough = clone front;
        tough.sort(@(a, b) ::Sim.toughness(b) <=> ::Sim.toughness(a));
        local two = tough.slice(0, 2), rest = front.filter(@(_, b) two.find(b) == null);
        local half = rest.len() / 2, row = [];
        if (this.mixed("T")) {
            row.push(two[0]);
            row.extend(rest);
            row.push(two[1]);
        } else {
            row.extend(rest.slice(0, half));
            row.extend(two);
            row.extend(rest.slice(half));
        }
        foreach (i, b in row) b.setPlaceInFormation(from + i);
    },
    // [men, sums of their hitpoints and of their armor in %] of ours, then of theirs
    function sides() {
        local ours = [0, 0, 0], theirs = [0, 0, 0], P = ::Const.BodyPart;
        foreach (i, all in ::Tactical.Entities.getAllInstances()) foreach (e in all) {
            if (!e.isAlive() || e.isNonCombatant()) continue;
            local side = i == ::Const.Faction.Player ? ours
                : e.isAlliedWithPlayer() ? null : theirs;
            if (side == null) continue;
            side[0]++;
            side[1] += ::Math.round(100 * e.getHitpointsPct());
            local max = e.getArmorMax(P.Head) + e.getArmorMax(P.Body);
            local armor = e.getArmor(P.Head) + e.getArmor(P.Body);
            side[2] += max > 0 ? ::Math.round(100.0 * armor / max) : 100;
        }
        ours.extend(theirs);
        return ours;
    },
    // Who of ours fell, by whom, by what and when
    function watch(_b) {
        local die = _b.onDeath, role = split(_b.getName(), " ")[0];
        _b.onDeath <- function (_killer, _skill, _tile, _fatality) {
            ::Sim.Deaths.push(::Tales.join(":", [role, _killer == null ? "-" : _killer.ClassName,
                _skill == null ? "-" : _skill.ClassName, ::Time.getRound()]));
            return die.call(this, _killer, _skill, _tile, _fatality);
        };
    },
    function battle(t, _b) {
        this.setKnobs(this.Knobs);
        ::Math.seedRandom(_b.seed + 1);
        // Seeded by the clock otherwise, a mod may draw from it
        ::std.rng.reset(_b.seed + 1);
        this.second(_b);
        this.mix(_b);
        ::SimMen.company(_b);
        this.placeTough(_b);
        this.Deaths = [];
        foreach (b in ::World.getPlayerRoster().getAll()) this.watch(b);
        local units = this.party(_b);
        // After the foes: a dog draws rolls as it's made
        this.dogs();
        this.beasts();
        this.whips();
        local st = {track = [], late = false, round = 0, end = null, begun = false};
        local pilot = ::APT.pilot({});
        t.state.sim <- {st = st, size = ::World.getPlayerRoster().getSize(), pilot = pilot.st,
            total = units.len(), errors = [], names = {}};
        foreach (u in units) {
            local n = split(u.Script, "/").top();
            t.state.sim.names[n] <- n in t.state.sim.names ? t.state.sim.names[n] + 1 : 1;
        }
        t.state.sim.restore <- ::Tales.catchErrors(t.state.sim.errors);
        local wait = t.battle({entities = units, faction = this.Factions[_b.party],
            terrain = "tactical." + _b.land, seed = _b.seed,
            enemyAttacks = _b.by == "theirs",
            setup = _b.party in this.Camps ? @(_p) ::Sim.camp(_p, _b.party) : null,
            maxFrames = 200000, player = function () {
                if (!::Tales.inBattle()) return;
                // The same men, foes and map, other rolls. Not after the loading screen: it goes
                // by real time, foes may act under it
                if (!st.begun) {
                    st.begun = true;
                    // First: Measure looks for the attack a few frames up
                    ::Sim.Intent.begin();
                    ::Sim.Measure.begin();
                    if ("Trace" in ::Sim) ::Sim.Trace.begin(_b);
                    ::Math.seedRandom(_b.seed + 7919 * (1 + _b.rep));
                }
                if (::LoadingScreen.isVisible()) return;
                if (::Time.getRound() != st.round) {
                    st.round = ::Time.getRound();
                    st.track.push(::Sim.sides());
                    if (st.round > ::Sim.MaxRounds && !st.late) {
                        st.late = true;
                        st.left <- ::Tales.survivors();
                        ::Tales.killAll();
                    }
                }
                pilot.fn();
            }});
        // The player isn't asked once a battle is over
        local check = wait.check;
        wait.check = function (w) {
            if (st.end == null && !st.late && ::Tales.inBattle()
                && ::Tactical.State.isBattleEnded()) {
                st.end = ::Sim.sides();
                st.cost <- ::Sim.Measure.cost();
            }
            return check.call(this, w);
        };
        return wait;
    },
    function report(t, _b) {
        local s = t.state.sim, live = s.st.late ? s.st.left : t.result.survivors;
        s.restore();
        local errors = ::Tales.withoutRfAI(s.errors);
        local first = errors.len() ? errors[0].tostring() : "";
        t.probe("SIM", ::Tales.join("|", [_b.id, _b.rep, live.player, live.enemies, s.total,
            s.st.round, s.st.late ? 1 : 0, s.pilot.stuck.len(), errors.len(),
            ::Tales.join(";", s.st.track.map(@(x) ::Tales.join(",", x))),
            s.st.end == null ? "" : ::Tales.join(",", s.st.end),
            ::Tales.repr(s.names), ::Tales.join(" ", this.Deaths), s.size,
            ::Tales.join(",", ::Sim.Measure.Risk.map(@(x) ::format("%.3f", x))),
            "cost" in s.st ? ::Tales.join(",", s.st.cost) : "",
            // Fell but lived, with a permanent injury
            ::World.getPlayerRoster().getSize() - live.player,
            ::Tales.join(",", ::Sim.Measure.Lives.map(@(x) ::format("%.2f", x))),
            ::Sim.Intent.row(),
            first.slice(0, ::Math.min(150, first.len()))]));
    }
};
