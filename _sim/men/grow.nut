// A man levelled by the Vibe's own cards: rolls, weights and offers are the game's, the pick is by role
::Grow <- {Company = 0, Level = 14};
::Grow.One <- {sword = "arming_sword", mace = "winged_mace", axe = "fighting_axe", cleaver = "military_cleaver",
    flail = "flail", hammer = "warhammer", spear = "fighting_spear"};
::Grow.Two <- {sword = "greatsword", axe = "greataxe", hammer = "two_handed_hammer", mace = "two_handed_mace"};
// Favor: Hitpoints Resolve Fatigue Initiative, Melee and Ranged Skill, Melee and Ranged Defense
::Grow.Roles <- {
    shield = {favor = "00+-+-+0", arms = "One", shield = true, heavy = true}
    twohand = {favor = "+0+-+-+-", arms = "Two", heavy = true}
    nimble = {favor = "+00-+-+-", arms = "One", shield = true}
    dodge = {favor = "000++-+-", arms = "One"}
    back = {favor = "+00-+-0-", arms = "Pole"}
    bow = {favor = "+00--+00", arms = "Bow", hands = "Shooters"}
    xbow = {favor = "+00--+00", arms = "Xbow", hands = "Shooters"}
    thrower = {favor = "0---++0-", arms = "Throw"}
};
// The best of Hires is taken, his main skill counts for Main others. A point of it is worth the
// same be it melee or ranged, though the latter grows faster
::Grow.Hires <- 8;
::Grow.Main <- 3.0;
::Grow.mainOf <- @(_role) ["bow", "xbow", "thrower"].find(_role) != null ? 5
    : _role == "sergeant" ? 1 : 4;
::Grow.Hands <- ["sellsword", "farmhand", "militia", "squire", "brawler", "retired_soldier", "caravan_hand",
    "lumberjack", "wildman", "bastard", "raider", "mason", "butcher", "miner", "hunter"];
::Grow.Shooters <- ["hunter", "poacher", "bowyer", "witchhunter", "militia", "beast_hunter", "sellsword"];
local good = {
    ["colossus"] = 2.5, ["gifted"] = 2.5, ["underdog"] = 2, ["killing_frenzy"] = 2, ["berserk"] = 2.5,
    ["fast_adaption"] = 1.5, ["pathfinder"] = 1.2, ["indomitable"] = 1.5, ["backstabber"] = 1.2, ["crippling_strikes"] = 1,
    ["fortified_mind"] = 1.2, ["steel_brow"] = 1, ["nine_lives"] = 2.3, ["hold_out"] = 0.8, ["overwhelm"] = 1.8,
    ["rf_survival_instinct"] = 1.5, ["rf_vigilant"] = 1, ["rf_fresh_and_furious"] = 1.5, ["battle_flow"] = 1.5, ["rf_double_strike"] = 1.5,
    ["rf_battle_fervor"] = 1.2, ["rf_vanquisher"] = 1, ["rf_small_target"] = 1, ["head_hunter"] = 1, ["coup_de_grace"] = 1
};
local heavy = {["battle_forged"] = 3.5, ["brawny"] = 1.8, ["rf_bulwark"] = 2, ["nimble"] = 0, ["dodge"] = 0.3};
local light = {["nimble"] = 3.5, ["dodge"] = 2.5, ["relentless"] = 1.5, ["rf_poise"] = 1.5, ["anticipation"] = 0.8, ["battle_forged"] = 0};
local shield = {["shield_expert"] = 2.5, ["rf_phalanx"] = 1.5, ["rf_exploit_opening"] = 1, ["rf_rebuke"] = 1, ["rf_line_breaker"] = 1};
local free = {["duelist"] = 2.5};
local thrown = {["rf_hybridization"] = 3, ["bullseye"] = 1, ["quick_hands"] = 1};
local shoots = {["bullseye"] = 2.5, ["rf_target_practice"] = 1.5, ["rf_marksmanship"] = 2, ["overwhelm"] = 2};

::Grow.perkValue <- function (_id, _r, _weapon) {
    local name = _id.slice(5), ret = name in good ? good[name] : 0.3;
    local fits = [clone (("heavy" in _r) ? heavy : light)];
    if ("shield" in _r) fits.push(shield);
    if ("arms" in _r && _r.arms == "One" && !("shield" in _r)) fits.push(free);
    if ("arms" in _r && _r.arms == "Throw") fits.push(thrown);
    if ("hands" in _r) fits.push(shoots);
    foreach (t in fits) if (name in t) ret = t[name];
    if (_weapon != null) {
        if (_id == "perk.mastery." + _weapon) return 4;
        if (name.find("mastery.") == 0) return -1;  // of no use to him
        local def = ::Const.Perks.findById(_id);
        if ("PerkGroupIDs" in def && def.PerkGroupIDs.find("pg.rf_" + _weapon) != null) ret = ::Math.maxf(ret, 2);
    } else if (name.find("mastery") == 0) ret = 0.1;
    return ret;
};
local W = "scripts/items/weapons/";
local function strip(_b) {
    local items = _b.getItems();
    foreach (s in ["Mainhand", "Offhand", "Body", "Head", "Ammo", "Bag"])
        foreach (i in clone items.getAllItemsAtSlot(::Const.ItemSlot[s])) {
            if (s == "Bag") items.removeFromBag(i); else items.unequip(i);
        }
}
::Grow.strip <- strip;
::Grow.Worn <- {  // by level: up to 7, up to 11, later
    heavy = [["mail_hauberk", "nasal_helmet_with_mail"], ["reinforced_mail_hauberk", "nasal_helmet_with_mail"],
        ["coat_of_plates", "full_helm"]]
    light = [["padded_leather", "mail_coif"], ["leather_lamellar", "closed_mail_coif"], ["leather_lamellar", "closed_mail_coif"]]
};
::Grow.Shot <- {Bow = [["hunting_bow", "war_bow", "war_bow"], "ammo/quiver_of_arrows"],
    Xbow = [["crossbow", "heavy_crossbow", "heavy_crossbow"], "ammo/quiver_of_bolts"]};
::Grow.gear <- function (_b, _role, _w, _level) {
    local r = ::Grow.Roles[_role], arms = r.arms, i = _level <= 7 ? 0 : _level <= 11 ? 1 : 2;
    strip(_b);
    local worn = ::Grow.Worn["heavy" in r ? "heavy" : "light"][i];
    ::Tales.equip(_b, "scripts/items/armor/" + worn[0]);
    ::Tales.equip(_b, "scripts/items/helmets/" + worn[1]);
    if (arms in ::Grow.Shot) {
        ::Tales.equip(_b, W + ::Grow.Shot[arms][0][i]);
        ::Tales.equip(_b, "scripts/items/" + ::Grow.Shot[arms][1]);
        _b.getItems().addToBag(::new("scripts/items/" + ::Grow.Shot[arms][1]));
    }
    else ::Tales.equip(_b, W + (arms == "Throw" ? "javelin" : arms == "Pole" ? _w : ::Grow[arms][_w]));
    if ("shield" in r) ::Tales.equip(_b, "scripts/items/shields/kite_shield");
    if (arms == "Throw") _b.getItems().addToBag(::new(W + "javelin"));
    if (arms == "Throw" || arms in ::Grow.Shot) _b.getItems().addToBag(::new(W + "arming_sword"));
};
local Attributes = ["Hitpoints" "Bravery" "Stamina" "Initiative" "MeleeSkill" "RangedSkill" "MeleeDefense" "RangedDefense"];
local Typical = [3.0, 3.0, 3.0, 4.0, 2.0, 3.0, 2.0, 3.0];  // middle rolls
::Grow.Attributes <- Attributes;
::Grow.recruit <- function (_role, _place) {
    local r = ::Grow.Roles[_role], roster = ::World.getPlayerRoster(), best = null, top = null, bw = null;
    foreach (b in clone roster.getAll()) roster.remove(b);
    ::Math.seedRandom(::Grow.Company * 1009 + _place * 17 + 3);
    for (local i = 0; i < 200; i++) {
        local b = roster.create("scripts/entity/tactical/player");
        local from = ::Grow[::Grow.mainOf(_role) == 5 ? "Shooters" : "Hands"];
        b.setStartValuesEx([from[::Math.rand(0, from.len() - 1)] + "_background"]);
        local w = null, options = [];
        {
            local all = [];
            if (r.arms == "One" || r.arms == "Two") foreach (k, _ in ::Grow[r.arms]) all.push(k);
            else all.push({Pole = "polearm", Throw = "throwing", Bow = "bow", Xbow = "crossbow"}[r.arms]);
            all.sort(@(a, b) a <=> b);
            foreach (k in all) if (b.getPerkTree().hasPerk("perk.mastery." + k)) options.push(k);
            if (options.len() == 0 && i < 196) { roster.remove(b); continue; }
            w = options.len() ? options[::Math.rand(0, options.len() - 1)] : all[0];
        }
        local p = b.getBaseProperties(), score = 0.0;
        // A star is half a point a level more, for 14 levels
        foreach (j, a in Attributes) {
            local mult = j == ::Grow.mainOf(_role) ? ::Grow.Main
                : r.favor[j] == '+' ? 1.0 : r.favor[j] == '-' ? 0.1 : 0.4;
            local star = b.getTalents()[j];
            score += mult * (p[a] + 7.0 * star) / (j == ::Grow.mainOf(_role) ? 2.0 : Typical[j]);
        }
        if (best == null || score > top) {
            if (best != null) roster.remove(best);
            best = b; top = score; bw = w;
        } else roster.remove(b);
        ::Grow.Seen <- "Seen" in ::Grow ? ::Grow.Seen + 1 : 1;
        if (++::Grow.Fit >= ::Grow.Hires) break;
    }
    return {b = best, w = bw};
};
::Grow.Fit <- 0;
::Grow.dump <- function (_role, _place, _w, _b, _taken, _offers, _alts) {
    local p = _b.getBaseProperties(), stats = Attributes.map(@(a) p[a]), traits = [];
    foreach (s in _b.getSkills().m.Skills) if (s != null && s.getID().find("trait.") == 0) traits.push(s.ClassName);
    if (_w == null) _w = "-";
    ::logInfo("MAN|" + ::Tales.join("|", [::Grow.Company, _role, _place, _b.getPerkPointsSpent(), _w, _b.getBackground().ClassName,
        ::Tales.join(",", stats), ::Tales.join(",", traits), ::Tales.join(",", _taken), ::Tales.join(",", _alts), ::Tales.join(" ", _offers)]) + "|END");
    if (_taken.len() > 6) return;
    ::logInfo("TREE|" + ::Tales.join("|", [::Grow.Company, _role + _place, ::Tales.join(",", _b.getTalents()),
        ::Tales.join("/", _b.getPerkTree().getTree().map(@(row) ::Tales.join(",", row.map(@(p) p.ID.slice(5))))),
        ::Tales.join(",", _b.getPerkTree().m.PerkGroupIDs)]) + "|END");
};
local press = @(_t, _code) _t.js("$(document).trigger($.Event('keyup', {keyCode: " + _code + "})), true");
::Grow.man <- function (t, _role, _place) {
    ::Grow.Fit = 0;
    local x = ::Grow.recruit(_role, _place), b = x.b, w = x.w, r = ::Grow.Roles[_role], n = ::Grow.Level;
    b.setName(_role + " " + _place); b.setTitle("");
    b.setPlaceInFormation(_place);
    b.m.Level = n + 1; b.m.PerkPointsSpent = 0;
    ::Grow.gear(b, _role, w == "polearm" ? (_place % 2 ? "pike" : "billhook") : w, 11);
    return ::Grow.raise(t, b, r, w, n, @(i, taken, offers, alts) i == 5 || i == 9 || i == n - 1
        ? ::Grow.dump(_role, _place, w, b, taken, offers, alts) : null);
};
// n levels up by the cards, _each(i, taken, offers, alts) is called after each
::Grow.raise <- function (t, b, r, w, n, _each) {
    b.m.LevelUps = n; b.setPerkPoints(n);
    b.m.Attributes = []; b.fillAttributeLevelUpValues(n);
    b.getFlags().set("Vibe.Favor", r.favor);
    b.getSkills().update();
    ::World.State.showCharacterScreen();
    yield t.until(@(t) ::World.State.m.CharacterScreen.isVisible() && !::World.State.m.CharacterScreen.isAnimating(), 400, "the screen is open");
    t.js("RandomPerk.Tune.Duration = 300, RandomPerk.Tune.Pause = 0, $.velocity && ($.velocity.mock = true), true");
    local taken = [], offers = [], alts = [], vibeWeapon = w;
    for (local i = 0; i < n; i++) {
        press(t, 85);
        yield t.untilJs("$('.random-perk-card').length > 0", 1500);
        local ups = split(b.getFlags().get("Vibe.Ups"), ";").map(@(s) split(s, ",").map(@(a) a.tointeger()));
        local offer = b.getFlags().get("RandomPerk.Offer");
        local ids = split(split(offer, "|").top(), ",");
        local v = b.getAttributeLevelUpValues(), rolls = [v.hitpointsIncrease, v.braveryIncrease, v.fatigueIncrease, v.initiativeIncrease,
            v.meleeSkillIncrease, v.rangeSkillIncrease, v.meleeDefenseIncrease, v.rangeDefenseIncrease];
        local best = 0, top = -99.0, alt = null, altTop = -99.0;
        foreach (j, up in ups) {
            local value = ::Grow.perkValue(ids[j % ids.len()], r, vibeWeapon), s = value;
            if (value > altTop) { altTop = value; alt = ids[j % ids.len()].slice(5); }
            foreach (a in up) s += (r.favor[a] == '+' ? 1.0 : r.favor[a] == '-' ? 0.1 : 0.4) * rolls[a] / Typical[a];
            if (s > top) { top = s; best = j; }
        }
        taken.push(ids[best % ids.len()].slice(5));
        offers.push(::Tales.join("/", ids.map(@(s) s.slice(5))) + "=" + best);
        alts.push(alt == null ? "-" : alt);
        t.state.spent <- b.getPerkPointsSpent();
        t.state.id <- b.getID();
        press(t, 49 + best);
        yield t.until(@(t) ::Tales.byId(t.state.id).getPerkPointsSpent() > t.state.spent, 300, "picked");
        yield t.untilJs("$('.popup-dialog').length == 0", 300);
        if (_each != null) _each(i, taken, offers, alts);
    }
    ::World.State.m.CharacterScreen.hide();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isVisible() && !::World.State.m.CharacterScreen.isAnimating(), 400, "the screen is closed");
};
