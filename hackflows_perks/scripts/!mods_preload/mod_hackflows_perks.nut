local def = ::HackflowsPerks <- {
    ID = "mod_hackflows_perks"
    Name = "Hackflow's Perks"
    Version = "1.6.3"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/673"
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/hackflows_perks"
        tagPrefix = "hackflows-perks-"
    }

    BoneInjuries = [
        "injury.broken_leg"
        "injury.broken_nose"
        "injury.broken_ribs"
        "injury.fractured_elbow"
        "injury.fractured_hand"
        "injury.fractured_ribs"
        "injury.fractured_skull"
        "injury.smashed_hand"
    ]
    function fleshOnBonesActive(_player) {
        local fleshOnTheBones = false;
        foreach (skill in _player.m.Skills.m.Skills) { // -> skills_container -> actual array
            if (skill.isGarbage()) continue;

            local id = skill.getID();
            if (id == "perk.hackflows.flesh_on_the_bones") fleshOnTheBones = true;
            if (this.BoneInjuries.find(id) != null) return false;
        }
        return fleshOnTheBones;
    }

    function isVanilla() {
        return !::Hooks.hasMod("mod_reforged") && !::Hooks.hasMod("mod_legends");
    }
    // Same as Reforged's Pauper perk group, Stupid Game extends it
    PauperBackgrounds = ["background.beggar" "background.cripple" "background.refugee" "background.slave_barbarian"
                         "background.hackflows_leper" "background.hackflows_drifter"]
    function isPauper(_bro) {
        return ::HackflowsPerks.PauperBackgrounds.find(_bro.getBackground().getID()) != null;
    }
    function getPotential(_bro) {
        foreach (skill in _bro.getSkills().m.Skills) {
            if (!skill.isGarbage() && skill.getID().find("perk.hackflows.potential_") == 0) return skill;
        }
        return null;
    }
    // Potential takes Student's place in a pauper's tree, shown at its current stage
    function addPotentialToTree(_bro, _data) {
        local potential = getPotential(_bro);
        if (potential == null && (_bro.m.PerkPointsSpent > 0 || !isPauper(_bro))) return;

        local perk = clone ::Const.Perks.LookupMap[potential != null ? potential.getID() : "perk.hackflows.potential_0"];
        if ("Rosetta" in getroottable()) perk.Name = ::Rosetta._(perk.Name);
        local tree = "customPerkTree" in _data ? _data.customPerkTree : ::Const.Perks.Perks.map(@(row) clone row);
        local row = tree[0], i = 0;
        while (i < row.len() && row[i].ID != "perk.student") i++;
        if (i < row.len()) row[i] = perk;
        else row.push(perk);
        _data.customPerkTree <- tree;
    }
}
local Str = ::std.Str, Text = ::std.Text;

::include("hackflows_perks/rosetta_ru");

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("stdlib >= 2.0");
mod.queue(">mod_msu", ">mod_heal_repair_fix", ">mod_reforged", function () {
    if (::Hooks.hasMod("mod_msu")) {
        def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);

        local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
        def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
        if ("GitHubTags" in msd) {
            def.msu.Registry.addModSource(msd.GitHubTags, upd.github, {Prefix = upd.tagPrefix});
            def.msu.Registry.setUpdateSource(msd.GitHubTags);
        }
    }

    // Hooks for Flesh on the Bones perk
    mod.hook("scripts/entity/tactical/actor", function (q) {
        q.setHitpoints = @(__original) function (_h) {
            if (_h > this.m.Hitpoints && def.fleshOnBonesActive(this)) {
                local hp = this.m.Hitpoints, h = _h;
                _h += _h - ::Math.max(0, this.m.Hitpoints); // Double the addition
            }
            __original(_h);
        }
    })

    // Double Nine Lives too, it sets hitpoints directly so the above won't work.
    // Modular Vanilla changes that to .setHitpoints()
    if (!::Hooks.hasMod("mod_modular_vanilla")) {
        mod.hook("scripts/skills/perks/perk_nine_lives", function (q) {
            q.setSpent = @(__original) function (_f) {
                if (!_f || !def.fleshOnBonesActive(this.getContainer().getActor())) return __original(_f);

                local actor = this.getContainer().getActor();
                actor.m.Hitpoints = ::Math.min(actor.m.Hitpoints * 2, actor.getHitpointsMax());
                return __original(_f);
            }
        })
    }

    mod.hook("scripts/entity/tactical/player", function (q) {
        // These are not calculated correcly if Flesh on the Bones is in effect
        q.getDaysWounded = @(__original) function () {
            if (!def.fleshOnBonesActive(this)) return __original();

            local mult = ::World.Assets.m.HitpointsPerHourMult;
            ::World.Assets.m.HitpointsPerHourMult *= 2;
            local days = __original();
            ::World.Assets.m.HitpointsPerHourMult = mult;

            return days;
        }

        // This does not use .getDaysWounded() in vanilla code, so need to hook it too
        q.getRosterTooltip = @(__original) function () {
            local tooltip = __original();
            if (this.getHitpoints() >= this.getHitpointsMax()) return tooltip;
            if (!def.fleshOnBonesActive(this)) return tooltip;

            foreach (line in tooltip) {
                if ("icon" in line && line.icon == "ui/icons/days_wounded.png") {
                    local days = this.getDaysWounded();
                    line.text = format("Light Wounds (%i day%s)", days, Text.plural(days));
                }
            }
            return tooltip;
        }
    })

    // Injury hint thinks there is only one reason to ignore injuries.
    // This is not true even without this mod. Cultist prophet also ignores them.
    mod.hook("scripts/skills/injury/injury", function (q) {
        q.addTooltipHint = @(__original) function (_tooltip) {
            __original(_tooltip);
            if (!def.fleshOnBonesActive(this.getContainer().getActor())) return;

            foreach (line in _tooltip) {
                if (line.id == 7 && line.type == "text" && line.icon == "ui/icons/warning.png") {
                    line.text = "Will take effect only after combat ends due to the Flesh on the Bones effect";
                    break;
                }
            }
        }

        q.onAdded = @(__original) function () {
            __original();
            // All non-bone injuries heal 1 day faster with Flesh on the Bones
            if (m.IsNew && def.BoneInjuries.find(m.ID) == null
                    && getContainer().hasSkill("perk.hackflows.flesh_on_the_bones")) {
                addHealingTime(-1);
            }
        }
    })

    ::include("scripts/i_hackflows_perks_levelup_changes");

    // Add these perks to Reforged perk trees.
    // Do not use Stabilized: Reforged has its own medium armor perk.
    // Bloody Harvest is kind of superseded with Death Dealer, doesn't work with ranged though.
    // And Reforged has an unpolished version of Battle Flow.
    if (::Hooks.hasMod("mod_reforged")) {
        local groupToPerks = {
            "pg.rf_soldier":  [[0, "perk.hackflows.flesh_on_the_bones"]]
            "pg.rf_militia": [[0, "perk.hackflows.flesh_on_the_bones"]]
            "pg.rf_pauper": [[1, "perk.hackflows.flesh_on_the_bones"]]
            "pg.rf_vigorous": [[0, "perk.hackflows.flesh_on_the_bones"]]
            "pg.rf_agile": [[4, "perk.hackflows.balance"]]
            "pg.rf_power": [[5, "perk.hackflows.full_force"]]
            "pg.rf_medium_armor": [[4, "perk.hackflows.balance"]]
            "pg.rf_heavy_armor": [[5, "perk.hackflows.full_force"]] // ???
            "pg.rf_tough": [[4, "perk.hackflows.full_force"]]
        }

        local add = ::DynamicPerks.PerkGroups.add;
        ::DynamicPerks.PerkGroups.add = function (_perkGroup) {
            if (_perkGroup.getID() in groupToPerks) {
                local tree = _perkGroup.m.Tree;
                foreach (pair in groupToPerks[_perkGroup.getID()]) {
                    tree[pair[0]].push(pair[1])
                }
            }
            add(_perkGroup);
        }
    }

    if (!::Hooks.hasMod("mod_legends")) ::include("hackflows_perks/potential");
    if (def.isVanilla()) {
        mod.hook("scripts/ui/global/data_helper", function (q) {
            q.convertEntityToUIData = @(__original) function (_entity, _activeEntity) {
                local result = __original(_entity, _activeEntity);
                if (_entity != null && ::std.Util.isKindOf(_entity, "player")) def.addPotentialToTree(_entity, result);
                return result;
            }
        })
        ::Hooks.registerJS("ui/mods/hackflows_perks_tree.js");
        mod.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
            q.general_queryUIPerkTooltipData = @(__original) function (_entityId, _perkId) {
                local ret = __original(_entityId, _perkId);
                if (ret == null || _perkId.find("perk.hackflows.potential_") != 0) return ret;
                local potential = def.getPotential(::Tactical.getEntityByID(_entityId));
                if (potential == null || potential.getID() != _perkId) return ret;
                local cured = potential.getCured();
                if (cured == null) return ret;
                foreach (row in ret)
                    if (row.type == "description") row.text = def.potentialDesc(_perkId, [cured]);
                return ret;
            }
        })

        // Potential is not refundable, the potion keeps it at its stage
        mod.hook("scripts/items/misc/potion_of_oblivion_item", function (q) {
            q.onUse = @(__original) function (_actor, _item = null) {
                local potential = def.getPotential(_actor);
                local ret = __original(_actor, _item);
                if (potential == null) return ret;

                local kept = ::new("scripts/skills/perks/perk_hackflows_potential");
                kept.m.Stage = potential.m.Stage;
                kept.m.WillSucceed = potential.m.WillSucceed;
                kept.m.Failed = potential.m.Failed;
                kept.m.IsNew = false;
                kept.setup();
                _actor.getSkills().add(kept);
                _actor.m.PerkPoints--;
                _actor.m.PerkPointsSpent++;
                return ret;
            }
        })

        // MSU calls onUpdateLevel itself
        if (!::Hooks.hasMod("mod_msu")) {
            ::LevelUpChanges.onLevel(function (_bro, _level) {
                local potential = def.getPotential(_bro);
                if (potential != null) potential._onUpdateLevel(_level);
            });
        }
    }
})
