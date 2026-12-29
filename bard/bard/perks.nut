local mod = ::Bard.mh, Minstrel = "background.minstrel", Group = "pg.bard";
local good = ::std.Text.positive;
local perks = [];

local function addPerk(_perk) {
    _perk.Unlocks <- _perk.Row;
    _perk.PerkGroupIDs <- [];
    ::Const.Perks.LookupMap[_perk.ID] <- _perk;
    perks.push(_perk);
}

addPerk({
    ID = "perk.bard_music"
    Script = "scripts/skills/perks/perk_bard_music"
    Name = "Music"
    Tooltip = "Master the lute and the horn.\n\nThe songs give " + good("+" + ::Bard.Music.Resolve)
        + " Resolve instead of " + good("+" + ::Bard.Play.Resolve) + ".\n\nPlaying the lute"
        + " puts only enemies to sleep, never allies. Playing the horn costs "
        + good(::Bard.Music.HornCost)
        + " AP instead of 6."
        + (::Bard.HasDrum ? "\n\nBeating a drum relieves allies of " + good(::Bard.Music.DrumRelief)
            + " Fatigue instead of " + good(::Bard.Drum.FatigueRelief) + "." : "")
    Icon = "bard/perk_music.png"
    IconDisabled = "bard/perk_music_sw.png"
    Row = 3
});
addPerk({
    ID = "perk.bard_rousing"
    Script = "scripts/skills/perks/perk_bard_rousing"
    Name = "Rousing"
    Tooltip = "Learn a rousing song, for the lute or the horn. Allies near shake off everything"
        + " that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun."
        + "\n\nThey gain " + good("+" + ::Bard.Rousing.Initiative) + " Initiative for "
        + ::Bard.Rousing.Turns + " turns."
        + (::Bard.HasDrum ? "\n\nA drum gives as much Initiative, dulls the pain of injuries"
            + " and has a " + good(::Bard.Rousing.ShockChance + "%")
            + " chance to shellshock each enemy near." : "")
        + "\n\nOnly one song can be played a round."
    Icon = "bard/perk_rousing.png"
    IconDisabled = "bard/perk_rousing_sw.png"
    Row = 5
});

// Another mod may leave a string there as a placeholder
if ("DynamicPerks" in getroottable() && typeof ::DynamicPerks != "string") {
    ::DynamicPerks.PerkGroups.add(::new("scripts/bard_pg"));
    mod.hook("scripts/skills/backgrounds/minstrel_background", function (q) {
        q.getPerkGroupMultiplier = @(__original) function (_groupID, _perkTree) {
            return _groupID == Group ? -1 : __original(_groupID, _perkTree);
        }
    });
    // Trees are saved: a bard hired before the mod has none of it
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            local background = this.getBackground(); // A guest has none
            if (background == null || background.getID() != Minstrel) return;
            local tree = this.getPerkTree();
            foreach (perk in perks)
                if (!tree.hasPerk(perk.ID)) tree.addPerk(perk.ID, perk.Row + 1);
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
            foreach (def in perks) {
                local perk = clone def;
                if ("Rosetta" in getroottable()) perk.Name = ::Rosetta._(perk.Name);
                ret.customPerkTree[perk.Row].push(perk);
            }
            return ret;
        }
    });
}
