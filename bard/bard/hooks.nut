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

// The weapon's one lists damage
::Bard.getInstrumentTooltip <- function (_item, _hands) {
    return [
        {id = 1, type = "title", text = _item.getName()}
        {id = 2, type = "description", text = _item.getDescription()}
        {id = 3, type = "image", image = _item.getIconLarge(), isLarge = true}
        {id = 66, type = "text", text = _item.getValueString()}
        {id = 64, type = "text", text = _hands}
        {id = 8, type = "text", icon = "ui/icons/fatigue.png",
            text = "Maximum Fatigue " + ::std.Text.negative(_item.m.StaminaModifier)}
    ];
}

::Bard.dressNorthern <- function (_bro) {
    local items = _bro.getItems();
    local gear = ["tools/bard_horn"];
    if (::Const.DLC.Wildmen) {
        gear.push("weapons/barbarians/" + ::std.Rand.choice(["antler_cleaver", "claw_club"]));
        gear.push("armor/barbarians/" + ::std.Rand.choice(["thick_furs_armor",
            "animal_hide_armor"]));
        local hat = ::std.Rand.choice([null, "leather_headband", "bear_headpiece"]);
        if (hat != null) gear.push("helmets/barbarians/" + hat);
        foreach (slot in ["Head", "Body"]) {
            local item = items.getItemAtSlot(::Const.ItemSlot[slot]);
            if (item != null) items.unequip(item);
        }
    }
    local lute = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
    if (lute != null) items.unequip(lute);
    foreach (item in gear) items.equip(::new("scripts/items/" + item));
    _bro.getBackground().adjustHiringCostBasedOnEquipment();
}

mod.hook("scripts/entity/world/settlement", function (q) {
    q.m.IsBardNorthern <- false;

    q.updateRoster = @(__original) function (_force = false) {
        __original(_force);
        if (!this.m.IsBardNorthern) return;
        foreach (bro in ::World.getRoster(this.getID()).getAll())
            if (bro.getBackground().getID() == "background.minstrel"
                && !bro.getSkills().hasSkill("actives.bard_horn")) ::Bard.dressNorthern(bro);
    }

    q.onUpdateShopList = @(__original) function (_id, _list) {
        local ret = __original(_id, _list);
        if (this.m.IsBardNorthern && _id == "building.marketplace")
            _list.push({R = 75, P = 1.0, S = "tools/bard_horn"});
        return ret;
    }
});

// A hit in a frenzy leaves an injury, he only doesn't feel it yet
mod.hook("scripts/entity/tactical/actor", function (q) {
    q.onDamageReceived = @(__original) function (_attacker, _skill, _hitInfo) {
        local frenzy = this.getSkills().getSkillByID("effects.bard_frenzy");
        if (frenzy == null) return __original(_attacker, _skill, _hitInfo);
        frenzy.m.HitFrame = ::Time.getFrame();
        local ret = __original(_attacker, _skill, _hitInfo);
        frenzy.m.HitFrame = null;
        if (this.isAlive()) this.getSkills().update();
        return ret;
    }
});
mod.hook("scripts/skills/skill_container", function (q) {
    q.add = @(__original) function (_skill, _order = 0) {
        if (_skill.isType(::Const.SkillType.TemporaryInjury)) {
            local frenzy = this.getSkillByID("effects.bard_frenzy");
            // Some take hitpoints as they are added
            if (frenzy != null && frenzy.m.HitFrame != null) {
                frenzy.m.HitFrame = null;
                this.update();
            }
        }
        return __original(_skill, _order);
    }
});

foreach (size in ["small", "medium", "large"])
    foreach (land in ["tundra", "snow"])
        foreach (kind in ["village", "fort"])
            mod.hook("scripts/entity/world/settlements/" + size + "_" + land + "_" + kind,
                function (q) {
                    q.create = @(__original) function () {
                        __original();
                        this.m.IsBardNorthern = true;
                    }
                });
