local mod = ::Bard.mh;

mod.hook("scripts/skills/backgrounds/minstrel_background", function (q) {
    q.create = @(__original) function () {
        __original();
        this.m.Name = "Bard";
        this.m.Icon = "bard/background_bard.png";
    }
});

// The stun attacks and songs others give the lute, Play takes their place
local Replaced = ["actives.knock_out", "actives.strike_down", "actives.hd_battle_song"];

mod.hook("scripts/items/weapons/lute", function (q) {
    q.onEquip = @(__original) function () {
        __original();
        local hasBash = false;
        foreach (s in clone this.m.SkillPtrs) {
            if (Replaced.find(s.getID()) != null) this.removeSkill(s);
            if (s.getID() == "actives.bash") hasBash = true;
        }
        if (!hasBash) this.addSkill(::new("scripts/skills/actives/bash"));
        this.addSkill(::new("scripts/skills/actives/bard_play_skill"));
    }
});
