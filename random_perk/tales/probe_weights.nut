// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_random_perk@dev mod_msu
// needs: ui

// How varied the offers and the careers are: recruits play out their picks many times over, with
// the group bonus as is, halved and off. Reforged's trees differ by background: `-r mod_reforged`.
local groups = {
    weak = ["beggar", "daytaler", "farmhand", "miller", "vagabond", "apprentice", "poacher",
        "refugee"]
    strong = ["sellsword", "hedge_knight", "adventurous_noble", "retired_soldier", "squire",
        "swordmaster", "deserter", "wildman"]
    potential = ["beggar", "refugee", "cripple", "slave_barbarian"]
    xbe_weak = ["cobbler", "drifter", "cook", "barkeep", "carpenter", "leper", "painter",
        "gardener"]
    xbe_strong = ["lancer", "paladin_commander", "master_archer", "myrmidon", "champion",
        "bounty_hunter", "bodyguard", "folk_hero"]
};
// Trees are random, so several recruits of each background
local recruits = 3, runs = 10;

local simulate = @"(function (bro, tree, picks, runs) {
    var perks = [].concat.apply([], tree.map(function (row, i) {
        return row.map(function (p) {
            return {ID: p.ID, PerkGroupIDs: p.PerkGroupIDs, Row: i, Had: p.Had, Unlocked: false} }) }));
    var proto = CharacterScreenPerksModule.prototype;
    var m = {mPerkTree: [perks], mDataSource: {getSelectedBrother: function () { return bro }}};
    var weigh = function (p) { return proto.getRandomPerkWeight.call(m, p) };
    perks.forEach(function (p) { p.Base = weigh(p) });
    var armor = ['perk.nimble', 'perk.battle_forged', 'perk.rf_poise'];
    var fresh = ['perk.rf_promised_potential', 'perk.rf_discovered_talent', 'perk.rf_rising_star'];
    var isMaster = function (p) { return p.ID.indexOf('perk.rf_swordmaster_') == 0 };
    var career = function (top, row) {
        perks.forEach(function (p) { p.Unlocked = p.Had });
        var last = [], before = [], picked = [];
        for (var n = 0; n < picks; ++n) {
            var taken = perks.filter(function (p) { return p.Unlocked });
            // Reforged allows one of these
            var hasArmor = tree.reforged && taken.some(function (p) { return armor.indexOf(p.ID) >= 0 });
            var hasMaster = taken.some(isMaster);
            var pool = perks.filter(function (p) {
                return !p.Unlocked && p.Row <= n && !(hasArmor && armor.indexOf(p.ID) >= 0)
                    && !(hasMaster && isMaster(p)) && !(n && fresh.indexOf(p.ID) >= 0) });
            if (!pool.length) break;
            var weights = {}, total = 0, syn = 0, synCount = 0, squares = 0;
            pool.forEach(function (p) {
                var w = weigh(p);
                p.Syn = w > p.Base + 0.001;
                w /= last.indexOf(p) >= 0 ? 3 : before.indexOf(p) >= 0 ? 2 : 1;
                weights[p.ID] = w;
                total += w;
                squares += w * w;
                if (p.Syn) { syn += w; ++synCount }
            });
            var offer = RandomPerk.sample(pool.map(function (p) { return {Perk: p} }),
                Math.min(3, pool.length), weights).map(function (c) { return c.Perk });
            var s = row(n);
            // The last one is how many equally likely perks would be as varied
            [1, pool.length, synCount, syn / total,
                offer.every(function (p) { return p.Syn }) ? 1 : 0,
                offer.some(function (p) { return p.Syn }) ? 0 : 1,
                total * total / squares].forEach(function (x, i) { s[i] += x });
            var pick = offer[Math.floor(Math.random() * offer.length)];
            if (top) offer.forEach(function (p) { if (weights[p.ID] > weights[pick.ID]) pick = p });
            pick.Unlocked = true;
            picked.push(pick.ID);
            before = last;
            last = offer.filter(function (p) { return p != pick });
        }
        return picked;
    };
    var modes = {asis: [1, 2, 2], half: [0.5, 1, 2], off: [0, 0, 0]};
    var was = [RandomPerk.GroupBonus, RandomPerk.MaxBonus, RandomPerk.MaxOpposition];
    var set = function (v) {
        RandomPerk.GroupBonus = v[0]; RandomPerk.MaxBonus = v[1]; RandomPerk.MaxOpposition = v[2] };
    Object.keys(modes).forEach(function (mode) {
        set(modes[mode]);
        ['random', 'top'].forEach(function (policy) {
            var key = mode + ' ' + policy, all = rpStats[key] = rpStats[key] || {Rows: [], Same: []};
            var careers = [];
            for (var r = 0; r < runs; ++r) careers.push(career(policy == 'top', function (n) {
                return all.Rows[n] = all.Rows[n] || [0, 0, 0, 0, 0, 0, 0] }));
            // Perks two careers of a bro share
            careers.forEach(function (a, i) { careers.slice(i + 1).forEach(function (b) {
                all.Same.push(a.filter(function (id) { return b.indexOf(id) >= 0 }).length / a.length) }) });
        });
    });
    set(was);
    return perks.length;
})";

local function play(_t, _name, _prefix) {
    _t.js("window.rpStats = {}, true");
    local roster = ::World.getTemporaryRoster(), sizes = [], had = [];
    local picks = _name == "potential" ? 12 : 10;
    foreach (name in groups[_name]) for (local i = 0; i < recruits; i++) {
        local bro = roster.create("scripts/entity/tactical/player");
        bro.setStartValuesEx([_prefix + name + "_background"]);
        if (_name == "potential")
            bro.getSkills().add(::new("scripts/skills/perks/perk_rf_realized_potential"));
        local data = ::UIDataHelper.convertEntityToUIData(bro, null), rp = data.random_perk;
        local reforged = "perkTree" in data;
        local js = "[";
        foreach (row in reforged ? data.perkTree : ::Const.Perks.Perks) {
            js += "[";
            foreach (p in row) {
                local has = bro.hasPerk(p.ID);
                if (has) had.push(name + " " + p.ID);
                js += "{ID: '" + p.ID + "', Had: " + has;
                if (reforged) {
                    js += ", PerkGroupIDs: [";
                    foreach (g in p.PerkGroupIDs) js += "'" + g + "',";
                    js += "]";
                }
                js += "},";
            }
            js += "],";
        }
        js += "]";
        local wielded = "";
        foreach (w in rp.Wielded) wielded += "'" + w + "',";
        local state = "{random_perk: {Offer: '', Rejected: '', Special: false, Style: '" + rp.Style
            + "', Mods: [], Weapon: '" + rp.Weapon + "', Wielded: [" + wielded + "]}}";
        sizes.push(_t.js("(function () { var tree = " + js + "; tree.reforged = " + reforged
            + "; return " + simulate + "(" + state + ", tree, " + picks + ", " + runs + ") })()"));
        yield _t.frames(1);
    }
    roster.clear();
    sizes.sort();
    _t.probe("trees of " + _name, [sizes[0], sizes[sizes.len() / 2], sizes[sizes.len() - 1]]);
    _t.probe("had", had);
    foreach (mode in ["asis", "half", "off"]) foreach (policy in ["random", "top"]) {
        local all = "rpStats['" + mode + " " + policy + "']";
        _t.log(_name + " " + mode + " " + policy + ": same " + _t.js("Math.round(100 * " + all
            + ".Same.reduce(function (a, b) { return a + b }) / " + all + ".Same.length)") + "%");
        if (mode == "off") continue;
        // pick: pool, by build, % of weight, % all by build, % none by build, as varied as
        _t.log("  " + _t.js(all + ".Rows.map(function (s, n) { return [0, 3, 6, 9, 11].indexOf(n) < 0"
            + " ? '' : (n + 1) + ': ' + [s[1], s[2], 100 * s[3], 100 * s[4], 100 * s[5], s[6]]"
            + ".map(function (x) { return Math.round(x / s[0]) }).join(' ') }).filter(Boolean)"
            + ".join(' | ')"));
    }
}

foreach (name in ["weak", "strong", "potential", "xbe_weak", "xbe_strong"]) {
    local name = name;
    test("play " + name, function (t) {
        if (name == "potential" && !::Hooks.hasMod("mod_reforged")) return t.skip("no such perk");
        local xbe = name.find("xbe") == 0;
        if (xbe && !::Hooks.hasMod("mod_backgrounds_and_events")) return t.skip("no XBE");
        ::World.State.showCharacterScreen();
        yield t.untilJs("Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule.mPerkTree");
        local run = play(t, name, xbe ? "hackflows/" : "");
        while (run.getstatus() == "suspended") {
            local wait = resume run;
            if (run.getstatus() == "suspended") yield wait;
        }
    });
}
