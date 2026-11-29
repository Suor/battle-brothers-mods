local def = ::ImmortalWarriors <- {
    ID = "mod_immortal_warriors"
    Name = "Immortal Warriors"
    Version = "0.3.0"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/763"
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/immortal_warriors"
        tagPrefix = "immortal-"
    }
};
local Rand = ::std.Rand.using(::rng), Util = ::std.Util, Table = ::std.Table, Str = ::std.Str;
local Debug = ::std.Debug.with({prefix = "iw: "})//.noop();

::mods_registerMod(def.ID, def.Version, def.Name);
::mods_queue(def.ID, "mod_hooks(>=20), stdlib(>=2.5), mod_msu(>=1.6.0)", function () {
    def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);

    local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
    def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
    def.msu.Registry.addModSource(msd.GitHubTags, upd.github, {Prefix = upd.tagPrefix});
    def.msu.Registry.setUpdateSource(msd.GitHubTags);

    local page = def.msu.ModSettings.addPage("General");
    local function add(elem) {
        page.addElement(elem);
        elem.Data.NewCampaign <- true;
    }
    def.conf <- function(name) {
        return def.msu.ModSettings.getSetting(name).getValue();
    }

    add(::MSU.Class.RangeSetting("number", 3, 0, 7, 1, "Number of Immortals",
        "Start with this number of soul jars."));
    add(::MSU.Class.EnumSetting("retainLevels", "half", ["none" "half" "all"],
        "Retain Levels Upon Rebirth",
        "Retain some levels upon death and resurrection."));
    add(::MSU.Class.BooleanSetting("restoreBackground", false, "Restore Background Upon Rebirth",
        "The reborn immortal takes the background of his previous life."));
    add(::MSU.Class.BooleanSetting("restoreLooks", false, "Restore Looks Upon Rebirth",
        "The reborn immortal looks as he did in his previous life."));
    // add(::MSU.Class.SettingsSpacer("numberSpacer", "35rem", "8rem"));
    add(::MSU.Class.SettingsDivider("numberDiv"));

    // TODO: update bros immediately after settings change
    add(::MSU.Class.SettingsTitle("power", "Immortal Power"));
    add(::MSU.Class.RangeSetting("levels", 0, 0, 10, 1, "Extra Levels",
        "Give this number of levels."));
    add(::MSU.Class.RangeSetting("traits", 0, 0, 5, 1, "Extra Traits",
        "Give this number of good traits."));
    add(::MSU.Class.RangeSetting("talents", 0, 0, 5, 1, "Boost Talents",
        "Give or improve talents this number of times."));
    add(::MSU.Class.SettingsSpacer("talentsSpacer", "35rem", "8rem"));
    add(::MSU.Class.RangeSetting("ap", 0, 0, 6, 3, "Extra AP",
        "Give this number of extra action points. Added gradually on levels 3, 6 and 9."));
    add(::MSU.Class.RangeSetting("fatigueRecovery", 0, 0, 6, 1, "Extra Fatigue Recovery"));

    add(::MSU.Class.RangeSetting("skill", 0, 0, 20, 5, "Bonus Skill",
        "Give this amount of melee and ranged skill."));
    add(::MSU.Class.RangeSetting("defense", 0, 0, 20, 5, "Bonus Defense",
        "Give this amount of melee and ranged defense."));

    // add(::MSU.Class.SettingsTitle("resurrection", "Resurrection"));

    // Give jars on start
    ::mods_hookBaseClass("scenarios/world/starting_scenario", function (cls) {
        local onSpawnAssets = "onSpawnAssets" in cls
            ? cls.onSpawnAssets : cls.starting_scenario.onSpawnAssets;
        cls.onSpawnAssets <- function () {
            onSpawnAssets();

            local stash = this.World.Assets.getStash();
            for (local i = 0; i < def.conf("number"); i++) {
                local jar = ::new("scripts/items/special/immortal_soul_jar");
                jar.m.immortal_Index = i;
                stash.add(jar);
            }
        }
    })

    ::mods_hookExactClass("states/world_state", function (cls) {
        local startNewCampaign = cls.startNewCampaign;
        cls.startNewCampaign = function() {
            startNewCampaign();
            def._ImmortalInfo <- {};
        }

        local onSerialize = cls.onSerialize;
        cls.onSerialize = function(_out) {
            local packed = Util.pack(def._ImmortalInfo);
            this.m.Flags.set("ImmortalWarriors", packed);
            return onSerialize(_out);
        }

        local onDeserialize = cls.onDeserialize;
        cls.onDeserialize = function (_in) {
            onDeserialize(_in);

            local packed = this.m.Flags.get("ImmortalWarriors");
            def._ImmortalInfo <- packed ? Util.unpack(packed) : {};
            // We copy all non-filled fields here in case new ones appear
            foreach (_, info in def._ImmortalInfo) {
                Table.setDefaults(info, def.DefaultInfo);
            }
        }
    });

    ::mods_hookExactClass("entity/tactical/player", function (cls) {
        // TODO: serialize or flags
        cls.m.immortal_extraALUV <- 0;

        local fillAttributeLevelUpValues = cls.fillAttributeLevelUpValues;
        cls.fillAttributeLevelUpValues = function ( _amount, _maxOnly = false, _minOnly = false ) {
            fillAttributeLevelUpValues(_amount, _maxOnly, _minOnly);
            if (_maxOnly || _minOnly) this.m.immortal_extraALUV += _amount;
            // this.m.Flags.increment("immortal_minmax_ALUV", _amount);
        }

        local setAttributeLevelUpValues = cls.setAttributeLevelUpValues;
        cls.setAttributeLevelUpValues = function (_v) {
            setAttributeLevelUpValues(_v);
            this.m.immortal_extraALUV--;
            // if (this.m.Flags.getAsInt("immortal_minmax_ALUV") > 0)
            //     this.m.Flags.increment("immortal_minmax_ALUV", -1);
        }
    })

    ::include("scripts/i_immortal_warriors_levelup_changes");
    ::LevelUpChanges.onLevel(function (_player, _level) {
        if (!_player.getSkills().hasSkill("trait.immortal_warrior")) return;
        if (::Math.rand(1, 100) > 33) return;

        local injury = ::std.Player.removePermanentInjury(_player);
        if (!injury) return;

        _player.addLevelUpChanges("Immortal overcomes", [{
            id = injury.getID()
            icon = injury.getIcon()
            removed = true
            tooltip = injury.getTooltip()
        }])
    })

});

// Settings
// NOTE: should I use script names instead of ids to distinguish gladiator stuff?
def.RetainTraits <- [
    "trait.player"
    "trait.glorious"
    "trait.pit_fighter"
    "trait.arena_fighter"
    "trait.arena_veteran"
    // HeroicScenarioPack
    "trait.dancer"
    "trait.deadlya"
    "trait.deadlyr"
    "trait.halfbreed"
    // North Expansion
    "trait.feral"
    "trait.destined"
    "trait.chosen"
    "trait.champion"
    "trait.duel_fighter"
    "trait.moonkissed"
    "trait.shieldmaster"
    "trait.skald"
    // "trait.thrall" // This one is too limiting
    // For this to work need direwolf
    //    items.equip(::new("scripts/items/accessory/direwolf_item"));
    "trait.wolfmaster"
]
def.RetainFlags <- [
    "ActiveMutations" // Anatomist potions, kept in sync with the effects we restore
    "ArenaFights"
    "ArenaFightsWon"
    // North Expansion
    "Nem_DuelFights"
    "Nem_DuelThralls"
    "Nem_DuelReavers"
    "Nem_DuelChosen"
    "Nem_DuelChampion"
    // Of Flesh and Faith Plus
    "CursedExplorersLegendaryLocations"
]


// The meat
def.DefaultInfo <- {
    Name = null
    Title = null
    Level = 0
    Battles = 0
    Kills = 0
    Deaths = 0
    Traits = null  // script names of def.RetainTraits the immortal had
    Potions = null // script names of anatomist potion effects
    Flags = null   // def.RetainFlags values
    Background = null  // script hash of the last background
    Looks = null       // the last body: its index and def.LookSprites
}
def.getImmortalInfo <- function (_i) {
    // if ("_ImmortalInfo" in mod) return null;
    local n = def.conf("number");
    if (_i >= n) throw "No info for immortal numero " + _i + ", only have " + n + " of them";

    if (!(_i in this._ImmortalInfo)) this._ImmortalInfo[_i] <- clone this.DefaultInfo;
    return this._ImmortalInfo[_i];
}

// Anatomist potions leave a permanent effect, the rest of them are drugs
local function isMutation(_skill) {
    local id = _skill.getID();
    return !_skill.m.IsRemovedAfterBattle
        && Str.startswith(id, "effects.") && Str.endswith(id, "_potion");
}
// "effects.hyena_potion" -> "isHyenaPotionAcquired"
local function acquiredFlag(_id) {
    local words = Str.split("_", Str.cutprefix(_id, "effects.")).map(@(w) Str.capitalize(w));
    return "is" + Str.join("", words) + "Acquired";
}

def.saveExtras <- function (_actor, _info) {
    _info.Traits = [];
    _info.Potions = [];
    foreach (skill in _actor.getSkills().m.Skills) {
        // Traits and effects are not data, we only remember how to make them anew,
        // same as a savegame does.
        local hash = skill.ClassNameHash;
        if (this.RetainTraits.find(skill.getID()) != null) _info.Traits.push(hash);
        else if (isMutation(skill)) _info.Potions.push(hash);
    }

    _info.Flags = {};
    local flags = _actor.getFlags();
    foreach (name in this.RetainFlags) {
        if (flags.has(name)) _info.Flags[name] <- flags.get(name);
    }

    // Kept whatever the settings are now, they might change by the rebirth
    _info.Background = _actor.getBackground().ClassNameHash;
    _info.Looks = {Body = _actor.m.Body, Sprites = {}};
    foreach (name in this.LookSprites) {
        local s = _actor.getSprite(name), c = s.Color;
        _info.Looks.Sprites[name] <- {
            Brush = s.HasBrush ? s.getBrush().Name : null
            Color = format("%02x%02x%02x%02x", c.R, c.G, c.B, c.A)
            Saturation = s.Saturation
            Visible = s.Visible
        };
    }
}

def.LookSprites <- ["body", "injury_body", "tattoo_body", "head", "tattoo_head", "hair", "beard", "beard_top"];

def.restoreBackground <- function (_actor, _info) {
    if (_info.Background == null) return;
    local old = _actor.getBackground();
    if (old.ClassNameHash == _info.Background) return;
    local script = ::IO.scriptFilenameByHash(_info.Background);
    if (script == null) return; // The mod providing it is gone

    // As vanilla events swap one, see flagellant_vs_monk_event
    local bg = ::new(script);
    _actor.getSkills().removeByID(old.getID());
    _actor.getSkills().add(bg);
    _actor.m.Background = bg;
    _actor.m.Ethnicity = bg.getEthnicity();
    bg.buildDescription(true);

    // Dynamic Perks (Reforged) grow the perk tree out of the background
    if ("DynamicPerks" in getroottable()) {
        _actor.m.PerkTree = bg.createPerkTreeBlueprint();
        _actor.m.PerkTree.setActor(_actor);
        _actor.m.PerkTree.build();
    }
}

def.restoreLooks <- function (_actor, _info) {
    if (_info.Looks == null) return;
    local body = _info.Looks.Body;
    if (body < _actor.m.Bodies.len()) {
        _actor.m.Body = body;
        local app = _actor.getItems().getAppearance();
        app.Body = _actor.m.Bodies[body];
        app.Corpse = _actor.m.Bodies[body] + "_dead";
    }
    foreach (name, look in _info.Looks.Sprites) {
        local s = _actor.getSprite(name);
        if (look.Brush != null) s.setBrush(look.Brush);
        else s.resetBrush();
        s.Color = ::createColor(look.Color);
        s.Saturation = look.Saturation;
        if (name != "injury_body") s.Visible = look.Visible; // that one shows wounds, not looks
    }
    _actor.setDirty(true);
}

def.restoreExtras <- function (_actor, _info) {
    // Flags go first, arena and duel traits read them as they are added
    if (_info.Flags) foreach (name, value in _info.Flags) _actor.getFlags().set(name, value);

    local hashes = [];
    if (_info.Traits) hashes.extend(_info.Traits);
    if (_info.Potions) hashes.extend(_info.Potions);

    foreach (hash in hashes) {
        local script = ::IO.scriptFilenameByHash(hash);
        if (script == null) continue; // The mod providing it is gone

        // Duplicates are up to the skill container, it knows what stacks and what doesn't
        local skill = ::new(script);
        _actor.getSkills().add(skill);

        // The mutation is not lost, so the anatomist should not offer it again
        if (!isMutation(skill)) continue;
        local flag = acquiredFlag(skill.getID());
        if (::World.Statistics.getFlags().has(flag))
            ::World.Statistics.getFlags().set(flag, true);
    }
}

def.boostTalents <- function (_player, _num) {
    if (_num <= 0) return;

    Debug.log("talents before", _player.m.Talents);
    local talents = _player.m.Talents;
    local options = [0 1 2 3 4 5 6 7].filter(@(_, t) talents[t] < 3);

    for (local i = 0; i < _num; i++) {
        local o = Rand.index(options.len());
        local t = options[o];
        talents[t] = ::Math.max(talents[t] + 1, Rand.choice([1 2 3], [50 25 25]));
        if (talents[t] == 3) {
            options.remove(o);
            if (options.len() == 0) break;
        }
    }
    Debug.log("talents after", _player.m.Talents);

    // Since this.m.Attributes are already filled in according to old talents we need to reroll.
    // NOTE: there might be Gifted or Blue Vial rows, which we need to preserve.
    Debug.log("boostTalents before", _player.m.Attributes);
    local extras = _player.m.Attributes.map(@(v) v.slice(0, _player.m.immortal_extraALUV));
    Debug.log("extras before", extras);
    _player.m.Attributes.clear();
    _player.fillAttributeLevelUpValues(
        ::Const.XP.MaxLevelWithPerkpoints - _player.getLevel()
        + _player.m.LevelUps - _player.m.immortal_extraALUV
    );
    Debug.log("boostTalents rolled", _player.m.Attributes);
    for (local i = 0; i < ::Const.Attributes.COUNT; i++) {
        extras[i].extend(_player.m.Attributes[i]);
        _player.m.Attributes[i] = extras[i];
    }
    Debug.log("boostTalents after", _player.m.Attributes);
}
