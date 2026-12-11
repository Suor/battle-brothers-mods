local def = ::HackFixes <- {
    ID = "mod_fixes"
    Name = "Hackflow's Fixes"
    Version = "0.5.0"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/..."
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/fixes"
        tagPrefix = "fixes-"
    }

    Corpses = []
    Items = []
}
local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.queue(">mod_msu", function () {
    ::include("fixes/rosetta_ru");

    if (::Hooks.hasMod("mod_msu")) {
        def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);

        local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
        // def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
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
        q.onShow = @(__original) function () {
            __original();
            ::World.setPlayerPos(this.getPlayer().getPos())
            ::World.setPlayerVisionRadius(this.getPlayer().getVisionRadius())
        }
    })

    // Esc in a character screen popup closes only the popup
    ::Hooks.registerJS("ui/mods/fixes/character_screen.js");

    // A refused repair in a shop doesn't throw in the page
    ::Hooks.registerJS("ui/mods/fixes/town_shop.js");

    // A tall tooltip is placed again once its images load, to fit the window
    if (::Hooks.hasMod("mod_nested_tooltips")) ::Hooks.registerJS("ui/mods/fixes/tooltip.js");

    // A movement callback scheduled by handleInvoluntaryMovement gets only the tag
    mod.hook("scripts/skills/actives/hook", function (q) {
        q.onHookingComplete = @(__original) function (_entity, _tag = null) {
            if (_tag == null) _entity.Actor.setDirty(true);
            else __original(_entity, _tag);
        }
    })
})

foreach (fix in ["ammo_short", "new_campaign", "tab_keys", "despawn_homeless", "armor_fatigue", "reforged_shields",
    "arena_collar", "free_perks"]) ::include("fixes/" + fix);
