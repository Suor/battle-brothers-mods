::EliteFew <- {
    ID = "mod_elite_few"
    Name = "Elite Few - Master Bros"
    Version = "3.0.1"
};

// Replaces the original TheEliteFew and should load after any talent modifying mods
local mod = ::EliteFew.mh <- ::Hooks.register(::EliteFew.ID, ::EliteFew.Version, ::EliteFew.Name);
mod.require("mod_msu >= 1.9.0");
mod.conflictWith("TheEliteFewCore");
mod.queue(">mod_msu", ">mod_ultrabros", ">mod_bro_studio", ">mod_weightedTalents", ">mod_legends",
        function() {

    ::EliteFew.Mod <- ::MSU.Class.Mod(::EliteFew.ID, ::EliteFew.Version, ::EliteFew.Name);
    ::include("elite_few/rosetta_ru");

    local page = ::EliteFew.Mod.ModSettings.addPage("General");
    local function add(elem) {
        page.addElement(elem);
        elem.Data.NewCampaign <- true;
    }
    ::EliteFew.conf <- function(name) {
        return ::EliteFew.Mod.ModSettings.getSetting(name).getValue();
    }

    add(::MSU.Class.SliderSetting("multiplier", 1, ["none" 1 2 3 4 5 7 10 20 "all"], null, "Master chance",
        "Usual bro has a chance of N in 100 to become a master, " +
            "somewhat more for better backgrounds." +
        "\n\n[color=#222222]none[/color] - no new masters," +
        "\n[color=#1e861e]1[/color] is for a normal game," +
        "\n[color=#1e468f]2-5[/color] is skewing into fun > balance," +
        "\n[color=#8f1e1e]10-20[/color] is close to cheating, also makes normal bros barely useful," +
        "\n[color=#8f1e1e]all[/color] - all bros are masters, for testing or cheating."
    ));
    add(::MSU.Class.SliderSetting("eventMultiplier", 10, [1 2 3 5 7 10 15 20 "all"], null, "Event/contract chance",
        "Same as the master chance, but for bros got from an event or a contract." +
        "\n\n[color=#8f1e1e]all[/color] makes all event bros masters."
    ));
    // add(::MSU.Class.BooleanSetting("rangedBonus", true, "Higher chance for ranged bros", "..."))
    add(::MSU.Class.BooleanSetting("allowSlaves", false, "Allow slaves",
        "Slaves will never be masters unless this is set"));

    add(::MSU.Class.SettingsDivider("div1"));
    add(::MSU.Class.SettingsTitle("gameplayEffect", "Gameplay effects"))
    add(::MSU.Class.BooleanSetting("adjustStrength", true, "Adjust party strength",
        "Increase party strength if you have master bros." +
        " This affects enemy scaling, sending larger groups of enemies at you"
    ));
    add(::MSU.Class.BooleanSetting("excludeDubious", false, "Exclude dubious traits",
        "I.e. ones that not entirely negative like fat or impatient"));

    // A helper to wrap methods with unknown number of arguments, i.e. vanilla/legends distinction
    local function wrap(_func, _wrapper) {
        local function concat_call(func, args, vargs) {
            args.extend(vargs);  // Can modify it because we only pass anonymous arrays below
            return func.acall(args)
        }

        return function (...) {
            local self = this;
            local call = {
                super = @() concat_call(_func, [self], vargv)   // vargv from the func above
                func = @(...) concat_call(_func, [self], vargv) // lazy bindenv()
            }
            return concat_call(_wrapper, [this call], vargv);
        }
    }

    // A bro made by an event, contract or Legends encounter has a method of it on the stack.
    // Checked by `this`, not by a setScreen hook: Hardened reads setScreen's caller, and an error can't leave a flag on.
    local function inEventOrContract() {
        for (local i = 2, info = null; (info = ::getstackinfos(i)) != null; i++) {
            local self = "this" in info.locals ? info.locals["this"] : null;
            if (typeof self == "table" && (::isKindOf(self, "event") || ::isKindOf(self, "contract")
                    || ::isKindOf(self, "encounter")))
                return true;
        }
        return false;
    }

    // Our own generator to not move Math.rand's seed
    local seed = (::Time.getRealTimeF() * 1000).tointeger();
    local function roll(_min, _max) {
        seed = seed * 1103515245 + 12345;
        return _min + (seed >>> 16 & 0x7FFF) % (_max - _min + 1);
    }

    // Master rolling funcs
    local function isRangedBg(_background) {
        local c = _background.onChangeAttributes();
        local melee = c.MeleeSkill[0], ranged = c.RangedSkill[0];
        return ranged > 0 && ranged - melee >= 10;
    }

    local function rollMaster(_background) {
        local backgroundID = _background.getID();

        // MSU's dummy player for tooltips, Reforged makes one
        if (_background.ClassName == "msu_dummy_player_background") return false;
        if (backgroundID == "background.slave" && !::EliteFew.conf("allowSlaves")) return false;
        local multiplier = ::EliteFew.conf(inEventOrContract() ? "eventMultiplier" : "multiplier");
        if (multiplier == "none") return false;
        if (multiplier == "all") return true;
        local rangedbg = isRangedBg(_background) ? 20 : 0;
        local chances = Math.max(30, 100 - 2 * _background.m.DailyCost - rangedbg);
        local rolled = roll(1, chances);
        this.logInfo("ef: roll for " + backgroundID + " chances=" + chances
            + " roll=" + rolled + (rolled <= multiplier ? " MASTER" : ""));
        return rolled <= multiplier;
    }

    local isBackgroundUntalented = ::Hooks.hasMod("mod_legends")
        ? @(b) b.isBackgroundType(Const.BackgroundType.Untalented)
        : @(b) b.isUntalented()

    local function wrapTalents(_original) {
        return wrap(_original, function(call, _num=3, _force=false) {
            call.super();

            local background = this.getBackground();
            if (!this.getSkills().hasSkill("trait.master")) return;
            if (!_force && background != null && isBackgroundUntalented(background)) return;

            local talents = this.m.Talents;
            local excluded = background ? background.getExcludedTalents() : [];

            // Add a new talent
            local left = [0 1 2 3 4 5 6 7].filter(@(_, t) talents[t] == 0);
            local options = left.filter(@(_, t) excluded.find(t) == null);
            if (options.len() == 0) options = left;
            if (options.len() > 0) {
                local stat = options[roll(0, options.len() - 1)];
                talents[stat] = 1; // The particular value is rolled below
            }

            // Reroll stars with higher 2-3 star probability
            for (local stat = 0; stat < this.Const.Attributes.COUNT; stat++) {
                if (talents[stat] == 0) continue;

                local rolled = roll(1, 100);
                talents[stat] = rolled <= 10 ? 1 : rolled <= 60 ? 2 : 3;
            }
        })
    }
    // Ultra Bros replaces it in each new bro by Adam's modhooks, over any class hook
    if ("mods_hookNewObject" in getroottable()) {
        ::mods_hookNewObject("entity/tactical/player", function (o) {
            o.fillTalentValues = wrapTalents(o.fillTalentValues);
        });
    } else mod.hookTree("scripts/entity/tactical/player", function (q) {
        q.fillTalentValues = @(__original) wrapTalents(__original);
    });

    mod.hook("scripts/skills/backgrounds/character_background", function(q) {
        q.onUpdate = @(__original) function(_properties) {
            __original(_properties);

            // No easy access to DailyCost in traits, so we patch this
            local cont = this.getContainer(), actor = cont.getActor()
            if (this.m.DailyCost != 0 && !cont.hasSkill("trait.player")
                && cont.hasSkill("trait.master")
                // These three conditions will make extra wage only show after hired or tryout
                // The lest one is for starting bros )
                && (actor.m.HireTime > 0 || actor.m.IsTryoutDone || actor.m.PlaceInFormation < 255)
            ) {
                _properties.DailyWage += 9;
            }
        }

        local attrGaps = {
            Hitpoints = 10
            Bravery = 10
            Stamina = 10
            MeleeSkill = 10
            RangedSkill = 10
            MeleeDefense = 5
            RangedDefense = 5
            Initiative = 10
        };
        // For Legends
        local zombieGaps = clone attrGaps;
        zombieGaps.MeleeDefense = 0;
        zombieGaps.RangedDefense = 0;

        // buildAttributes() happens after background is added, so it's convenient to both roll
        // for master trait and hack buildAttributes() themselves.
        q.buildAttributes = @(__original) wrap(__original, function (call, _tag=null, _attrs=null) {
            // NOTE: the Legends _attrs param also contains ranges.
            //       Low and high bounds are always the same there though, so ignoring them is ok.
            local master = rollMaster(this);
            if (!master) return call.super();

            local trait = this.new("scripts/skills/traits/master_trait");
            this.getContainer().add(trait);
            // The master trait won't be queried for excluded so we copy those to the background
            this.m.Excluded.extend(trait.m.Excluded);

            // Patching this globally messes some mods like Background Attribute Ranges.
            // Will also break the isRangedBg() above.
            local gaps = _tag == "zombie" ? zombieGaps : attrGaps;
            local onChangeAttributes = this.onChangeAttributes;
            this.onChangeAttributes = function () {
                local c = onChangeAttributes();
                // Make low bound equal high
                foreach (attr, bonuses in c) bonuses[0] = gaps[attr] + bonuses[1];
                return c;
            }
            local ret = call.super();
            this.onChangeAttributes = onChangeAttributes;
            return ret;
        })
    });

    // Adjust player party strength (affects enemy scaling), to not make our life too easy
    mod.hook("scripts/entity/world/player_party", function (q) {
        q.updateStrength = @(__original) wrap(__original, function(call, ...) {
            call.super();
            if (!::EliteFew.conf("adjustStrength")) return;

            local roster = this.World.getPlayerRoster().getAll();

            local scaleMax = this.World.Assets.getBrothersScaleMax();
            if (roster.len() > scaleMax) {
                roster.sort(this.onLevelCompare);
                roster = roster.slice(0, scaleMax);
            }

            foreach (bro in roster) {
                if (bro.getSkills().hasSkill("trait.master")) {
                    // NOTE: Legends has formulas depending on difficulty, ignore that for now.
                    //       They also ignore .getBrothersScaleMax() from above.
                    local coef = Math.min(50, bro.getBackground().m.DailyCost * 0.5 + 25) / 100.0;
                    this.m.Strength += (bro.getLevel() - 1) * coef * 2.0;
                }
            }
        })
    });
});
