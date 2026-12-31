local def = ::Autopilot <- {
    ID = "mod_autopilot_new"
    Name = "Autopilot New"
    Version = "3.3.1"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/675"
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/autopilot"
        tagPrefix = "autopilot-new-"
    }
    function isUnderAIControl(_actor) {return "_autopilot" in _actor.m}
    // The player's companion handed to its own AI, see actor.setAIAgent()
    function isOnOwnAI(_actor) {return "autopilot_PlayerAgent" in _actor.m}
    // Our AI fixes go to our bros always, to everyone else by the setting
    function fixesAI(_actor) {return isUnderAIControl(_actor) || conf("enemyFixes")}
    quickSwitch = true
    // Staying power below which a bro doesn't approach enemies, 0 turns this off
    CarefulBelow = 0.35
    // How much things matter to bros: 0 is off, 0.5 - a half. By name of a part of the engage AI,
    // by ID of a behavior, say Rally, or "hit" for the chances to hit they count on.
    // Read each time a bro thinks
    Weights = {}
    // A bro's own weights, they go over the common ones, asked as autopilot takes him
    WeightsOf = @(_bro) null
    function weightsFor(_entity) {
        local own = weightsOwn(_entity);
        if (own == null) return Weights;
        local all = clone Weights;
        foreach (name, w in own) all[name] <- w;
        return all;
    }
    function weight(_entity, _name) {
        local own = weightsOwn(_entity);
        if (own != null && _name in own) return own[_name];
        return _name in Weights ? Weights[_name] : 1;
    }
    function weightsOwn(_entity) {
        if (!("_autopilot" in _entity.m && "weights" in _entity.m._autopilot)) return null;
        return _entity.m._autopilot.weights;
    }
    // Log what decided each walk, by parts
    LogEngage = false
    // Rounds the company waits out of reach for foes to come under its first blow, 0 turns off
    // the care not to walk under theirs
    HoldRounds = 2
}

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("mod_msu >= 1.6.0", "stdlib >= 2.5");
mod.conflictWith("mod_autopilot");
// msu patches skill.use() in a way that reintroduces broken weapon bug, wrapping that
// mod_reforged has a couple of tweaks taken from here, which we need to undo
// mod_sellswords overwrites ai_break_free.onEvaluate()
// mod_fantasybro adds riffle shot to a wrong behavior, we want to move that
mod.queue(">mod_msu", ">mod_reforged", ">mod_legends", ">mod_sellswords", ">mod_fantasybro", function () {
    def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);
    def.conf <- function (name) {
        return def.msu.ModSettings.getSetting(name).getValue();
    }

    local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
    def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
    def.msu.Registry.addModSource(msd.GitHubTags, upd.github, {Prefix = upd.tagPrefix});
    def.msu.Registry.setUpdateSource(msd.GitHubTags);

    // Settings
    local page = def.msu.ModSettings.addPage("Autopilot");

    page.addElement(::MSU.Class.BooleanSetting("player", true, "Auto Player Characters",
            "Uncheck this for autopilot mode to skip Player Characters"));
    page.addElement(::MSU.Class.SettingsSpacer("playerSpacer", "35rem", "4rem"));
    page.addElement(::MSU.Class.BooleanSetting("freewake", true, "Auto break free and wake up",
            "Break free out of nets and webs and wake up allies"));
    page.addElement(::MSU.Class.BooleanSetting("reload", true, "Auto reload",
            "Reload crossbows and firearms"));
    page.addElement(::MSU.Class.BooleanSetting("recover", true, "Auto recover",
            "Use Recover at the end of turn when fatigued"));

    page.addElement(::MSU.Class.SettingsDivider("behaviorsDiv"));
    page.addElement(::MSU.Class.SettingsTitle("behaviorsTitle", "Behaviors"));

    ::include("autopilot/slider_setting");
    page.addElement(::Autopilot.SliderSetting("dogsMode", "atwill",
            ["never", "chase", "defensive", "atwill"], ["never", "chase", "defensive", "at will"],
            "Let The Dogs Out",
            "How eagerly to unleash dogs in autopilot mode:"
            + "\n\n[color=#222222]never[/color] - keep them leashed"
            + "\n[color=#1e468f]chase[/color] - only to run down fleeing foes"
            + "\n[color=#1e861e]defensive[/color] - when outnumbered or wounded"
            + "\n[color=#8f1e1e]at will[/color] - for use and fun"));
    page.addElement(::MSU.Class.BooleanSetting("playSafe", true, "Play Safe",
            "Badly wounded bros don't approach enemies while others are fit to fight"));
    page.addElement(::MSU.Class.BooleanSetting("bandages", true, "Use Bandages",
            "Use bandages on yourself and allies"));
    page.addElement(::MSU.Class.BooleanSetting("nets", true, "Throw Nets",
            "Use Throwing Nets when in autopilot mode"));
    page.addElement(::MSU.Class.BooleanSetting("bombs", false, "Throw Bombs",
            "Throw bombs and flasks, taking them out of the bag if needed"));
    page.addElement(::MSU.Class.BooleanSetting("poisons", false, "Use Poisons",
            "Coat weapons with poison"));
    local legends = ::Hooks.hasMod("mod_legends");
    local throwBackup = page.addElement(::MSU.Class.BooleanSetting("throwBackup", legends,
            "Throw Backup Weapons", "Throw backup axes, spears and daggers in autopilot mode"));
    if (!legends) throwBackup.lock("Requires Legends");
    // page.addElement(::MSU.Class.SettingsDivider("autoDiv"));

    page.addElement(::MSU.Class.SettingsDivider("systemDiv"));
    page.addElement(::MSU.Class.BooleanSetting("verbose", false, "Verbose AI",
            "Show AI debugging for auto bros"));
    page.addElement(::MSU.Class.BooleanSetting("enemyFixes", true, "Fix enemy AI bugs",
            "Fix the game's AI bugs for enemies too, e.g. shooters ignoring taunt"));

    foreach (file in ::IO.enumerateFiles("autopilot/hooks")) ::include(file);
    ::include("autopilot/beasts");
    ::include("autopilot/better_attack_default");
    ::include("autopilot/helpers");
    ::include("autopilot/better_behavior");
    ::include("autopilot/recover");
    ::include("autopilot/better_raise_undead");
    ::include("autopilot/fixes");
    ::include("autopilot/first_blow");
    ::include("autopilot/orders");
    ::include("autopilot/verbose");
    ::Hooks.registerJS("ui/mods/autopilot_new.js");
    ::Hooks.registerCSS("ui/mods/autopilot_new.css");
    ::include("autopilot/rosetta_ru");

    // ::include("autopilot/debug");

    // Allow player AI to break free from webs & nets
    mod.hook("scripts/ai/tactical/behaviors/ai_break_free", function (q) {
        q.onEvaluate = @(__original) function (_entity) {
            if (!def.isUnderAIControl(_entity)) return __original(_entity);

            local prevControlled = _entity.m.IsControlledByPlayer;
            _entity.m.IsControlledByPlayer = false;
            local ret = __original(_entity);
            _entity.m.IsControlledByPlayer = prevControlled;
            return ret;
        }
    })

    // Prevent dup quick switch buttons
    // Do not need to schedule after legends for this because compat defs are included at load time
    if ("Legends" in getroottable() && "Compat" in ::Legends && "Integrated" in ::Legends.Compat
            && ::Legends.Compat.Integrated.find("mod_quickly_swap_items") != null) {
        def.quickSwitch = false;
    }
    if (::Hooks.hasMod("mod_quickly_swap_items")) def.quickSwitch = false;
    // Extra Keybinds has its own item swap (f1-f4), don't duplicate buttons/hotkeys
    if (::Hooks.hasMod("mod_extra_keybinds")) def.quickSwitch = false;
})

mod.queue(@() ::include("autopilot/can_equip"), ::Hooks.QueueBucket.First);
// In place of vanilla's, so before other mods wrap it. Legends has an evaluation of its own.
mod.queue(function () {
    if (::Hooks.hasMod("mod_legends")) return;
    ::include("autopilot/engage_melee");
    ::include("autopilot/engage_ranged");
}, ::Hooks.QueueBucket.Early);

// Reforged keeps a bro from his bow while a melee foe can reach him within a turn,
// and holding a sword the ranged agent neither walks up nor backs off: he idled to the end of battle.
// Its hook is in the normal bucket, so the early one sees the evaluation it wraps.
local vanillaSwitchToRanged;
mod.queue(function () {
    if (!::Hooks.hasMod("mod_reforged")) return;
    mod.hook("scripts/ai/tactical/behaviors/ai_switchto_ranged", function (q) {
        vanillaSwitchToRanged = q.onEvaluate;
    });
}, ::Hooks.QueueBucket.Early);
mod.queue(">mod_reforged", function () {
    mod.hook("scripts/ai/tactical/behaviors/ai_switchto_ranged", function (q) {
        if (::Hooks.hasMod("mod_reforged")) q.onEvaluate = @(__original) function (_entity) {
            // Nor has a thrower out of javelins a weapon to keep
            if (def.isUnderAIControl(_entity) && (_entity.m._autopilot.agent == "military_ranged"
                || _entity.m._autopilot.throwing
                    && _entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand) == null))
                return vanillaSwitchToRanged.call(this, _entity);
            return __original(_entity);
        }

        // Vanilla takes bows, crossbows and handgonnes for always usable, whatever is in the Ammo slot
        q.onEvaluate = @(__original) function (_entity) {
            if (!def.fixesAI(_entity)) return __original(_entity);
            local ours = def.isUnderAIControl(_entity);
            // Vanilla never switches away from a ranged weapon in hand; one that can't shoot is evaluated as no weapon
            local items = _entity.getItems(), hands = items.m.Items[::Const.ItemSlot.Mainhand];
            local hand = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
            // What shoots from the Ammo slot is left to vanilla for enemies
            local dead = ours ? !::Autopilot.hasAmmoFor(_entity, hand)
                : ::Autopilot.isThrownOut(hand);
            // Vanilla skips its check for a target in range when it finds Order.EngageRanged among
            // behavior IDs, which is AttackBow's. Only a weapon in hand is worth waiting with.
            local ID = ::Const.AI.Behavior.ID, bow = null;
            if (ours && hand != null && !dead && getAgent().getBehavior(ID.EngageRanged) == null)
                bow = getAgent().getBehavior(ID.AttackBow);
            if (dead) hands[0] = null;
            if (bow != null) bow.m.ID = -1;
            local score;
            try {
                score = __original(_entity);
            } catch (e) {
                if (dead) hands[0] = hand;
                if (bow != null) bow.m.ID = ID.AttackBow;
                throw e;
            }
            if (dead) hands[0] = hand;
            if (bow != null) bow.m.ID = ID.AttackBow;
            if (ours && m.WeaponToEquip != null
                && !(::Autopilot.hasAmmoFor(_entity, m.WeaponToEquip)
                    && ::Autopilot.canEquip(_entity, m.WeaponToEquip))) {
                m.WeaponToEquip = null;
                return 0;
            }
            return score;
        }
        q.selectBestRangedWeapon = @(__original) function (_weapons) {
            local actor = getAgent().getActor();
            if (!def.isUnderAIControl(actor)) return __original(_weapons);
            local armed = _weapons.filter(
                @(_, w) ::Autopilot.hasAmmoFor(actor, w) && ::Autopilot.canEquip(actor, w));
            return __original(armed.len() > 0 ? armed : _weapons);
        }
    });
});
