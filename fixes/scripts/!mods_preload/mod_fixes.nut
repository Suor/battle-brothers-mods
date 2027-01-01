local def = ::HackFixes <- {
    ID = "mod_fixes"
    Name = "Hackflow's Fixes"
    Version = "0.5.0"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/1397"
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/fixes"
        tagPrefix = "fixes-"
    }

    Corpses = []
    Items = []

    // stdlib is optional
    Text = {
        negative = @(_v) "std" in getroottable() ? ::std.Text.negative(_v)
            : ::Const.UI.getColorized(_v + "", ::Const.UI.Color.NegativeValue)
    }

    // entity IDs don't survive a load
    function broUID(_bro) {
        local flags = _bro.getFlags();
        if (!flags.has("fx_UID")) {
            ::World.Statistics.getFlags().increment("fx_LastUID");
            flags.set("fx_UID", ::World.Statistics.getFlags().getAsInt("fx_LastUID"));
        }
        return flags.get("fx_UID");
    }

    // is a function the game's own, neither wrapped nor replaced
    function isVanilla(_func, _file) {
        local infos = _func.getinfos();
        if (infos.native) return false;
        // The game's own files may be named in full, with backslashes
        local src = split(infos.src, "/\\"), file = split(_file, "/");
        while (file.len() > 0 && src.len() > 0 && src.top() == file.top()) {
            src.pop();
            file.pop();
        }
        return file.len() == 0;
    }
}
local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.queue(">mod_msu", function () {
    ::include("fixes/rosetta_ru");

    if (::Hooks.hasMod("mod_msu")) {
        def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);

        local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
        def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
        if ("GitHubTags" in msd) {
            def.msu.Registry.addModSource(msd.GitHubTags, upd.github, {Prefix = upd.tagPrefix});
            def.msu.Registry.setUpdateSource(msd.GitHubTags);
        }
    }

    // Includes
    // TODO: include heal_repair fixes

    // Show enemies immediately after game load.
    // Contributed by Darxo, refined by Enduriel.
    mod.hook("scripts/states/world_state", function (q) {
        // Not onShow: it doesn't come on a load from a running campaign, the map is shown already
        q.loadCampaign = @(__original) function (_campaignFileName) {
            __original(_campaignFileName);
            ::World.setPlayerPos(this.getPlayer().getPos())
            ::World.setPlayerVisionRadius(this.getPlayer().getVisionRadius())
        }
    })

    // Esc in a character screen popup closes only the popup
    ::Hooks.registerJS("ui/mods/fixes/character_screen.js");

    // Buttons in a level up show no tooltip, it covers the rows above
    ::Hooks.registerJS("ui/mods/fixes/level_up.js");

    // A refused repair in a shop doesn't throw in the page
    ::Hooks.registerJS("ui/mods/fixes/town_shop.js");

    // An item sold or taken while dragged isn't dropped after that
    ::Hooks.registerJS("ui/mods/fixes/item_drop.js");

    // The wheel moves lists and texts by rows, not pages
    ::Hooks.registerJS("ui/mods/fixes/list_scroll.js");

    // A tooltip hides as its list scrolls, comes back as the mouse moves
    ::Hooks.registerLateJS("ui/mods/fixes/scroll_tooltip.js");

    // Bros listed in a building show their tooltip, as in the roster
    ::Hooks.registerLateJS("ui/mods/fixes/bro_lists.js");

    // A tall tooltip is placed again once its images load, to fit the window
    if (::Hooks.hasMod("mod_nested_tooltips")) ::Hooks.registerJS("ui/mods/fixes/tooltip.js");

    // Sickness heals as a temporary injury does, so the roster tooltip tells when, as for one
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.getRosterTooltip = @(__original) function () {
            local ret = __original();
            local sick = this.getSkills().getSkillByID("injury.sickness");
            if (sick == null || sick.isType(::Const.SkillType.TemporaryInjury)) return ret;
            local ht = sick.getHealingTime();
            foreach (line in ret)
                if (line.id == 90 && line.text == sick.getName())
                    line.text = ht.Min != ht.Max ? format("%s (%i-%i days)", line.text, ht.Min, ht.Max)
                        : ht.Min > 1 ? format("%s (%i days)", line.text, ht.Min) : format("%s (%i day)", line.text, ht.Min);
            return ret;
        }
    })

    // A movement callback scheduled by handleInvoluntaryMovement gets only the tag
    mod.hook("scripts/skills/actives/hook", function (q) {
        q.onHookingComplete = @(__original) function (_entity, _tag = null) {
            if (_tag == null) _entity.Actor.setDirty(true);
            else __original(_entity, _tag);
        }
    })
})

foreach (fix in ["ammo_short", "new_campaign", "tab_keys", "despawn_homeless", "armor_fatigue",
    "arena_collar", "free_perks", "restore_dropped", "no_camps", "event_leavers", "camera_focus",
    "camera_level", "blocked_tiles_key", "shift_focus", "space_continues", "space_results",
    "esc_cancel", "log_key", "contract_parties", "offhand_split", "taunt_icon", "find_event",
    "legendary_places", "fast_skills", "fast_combat_end", "fast_allies", "fast_overlay",
    "fast_load", "fast_worldgen", "fast_ambush_spots", "fast_opportunity", "fast_parties"])
    ::include("fixes/" + fix);
