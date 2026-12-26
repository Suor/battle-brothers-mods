local mod = ::Bard.mh, Music = "perk.bard_music", Minstrel = "background.minstrel", Row = 3;
local good = ::std.Text.positive;

::Const.Perks.LookupMap[Music] <- {
    ID = Music
    Script = "scripts/skills/perks/perk_bard_music"
    Name = "Music"
    Tooltip = "Master the lute and the horn.\n\nThe songs give " + good("+" + ::Bard.Music.Resolve)
        + " Resolve instead of " + good("+" + ::Bard.Play.Resolve) + ".\n\nPlaying the lute"
        + " puts nobody to sleep.\n\nPlaying the horn costs " + good(::Bard.Music.HornCost)
        + " AP instead of 6."
    Icon = "bard/perk_music.png"
    IconDisabled = "bard/perk_music_sw.png"
    Row = Row
    Unlocks = Row
    PerkGroupIDs = []
};

// Another mod may leave a string there as a placeholder
if ("DynamicPerks" in getroottable() && typeof ::DynamicPerks != "string") {
    ::DynamicPerks.PerkGroups.add(::new("scripts/bard_pg"));
    mod.hook("scripts/skills/backgrounds/minstrel_background", function (q) {
        q.getPerkGroupMultiplier = @(__original) function (_groupID, _perkTree) {
            return _groupID == "pg.bard" ? -1 : __original(_groupID, _perkTree);
        }
    });
    // Trees are saved: a bard hired before the mod has none of it
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            if (this.getBackground().getID() == Minstrel && !this.getPerkTree().hasPerk(Music))
                this.getPerkTree().addPerkGroup("pg.bard");
        }
    });
} else {
    ::Hooks.registerJS("ui/mods/bard_perk_tree.js");
    mod.hook("scripts/ui/global/data_helper", function (q) {
        q.convertEntityToUIData = @(__original) function (_entity, _activeEntity) {
            local ret = __original(_entity, _activeEntity);
            if (_entity == null || !_entity.getSkills().hasSkill(Minstrel)) return ret;
            if (!("customPerkTree" in ret))
                ret.customPerkTree <- ::Const.Perks.Perks.map(@(row) clone row);
            local perk = clone ::Const.Perks.LookupMap[Music];
            if ("Rosetta" in getroottable()) perk.Name = ::Rosetta._(perk.Name);
            ret.customPerkTree[Row].push(perk);
            return ret;
        }
    });
}
