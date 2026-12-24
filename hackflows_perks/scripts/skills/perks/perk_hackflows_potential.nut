this.perk_hackflows_potential <- ::inherit("scripts/skills/skill", {
    m = {
        Stage = 0
        WillSucceed = false
        Failed = false
        BaseChances = [80 60 50 0] // to grow from each stage, the last one doesn't
    },
    Stages = [
        {
            Level = 5
            SlaveLevel = 4
            function up(_this, _actor) {
                _actor.improveMood(0.5, "Promising Potential");
            }
        }
        {
            Level = 8
            SlaveLevel = 7
            function up(_this, _actor) {
                _actor.improveMood(0.5, "Rising Potential");
                if (::HackflowsPerks.isVanilla()) return _this.healOrRemoveBadTrait();
                local cured = _this.cureInjury();
                if (cured != null) return cured;
                return {
                    title = "Rising Potential grows and unlocks"
                    items = _this.addPerkTrees(["pgc.rf_weapon"], ["pg.rf_tactician"])
                };
            }
        }
        {
            Level = 11
            SlaveLevel = null
            function up(_this, _actor) {
                if (::HackflowsPerks.isVanilla()) {
                    _actor.m.PerkPoints++;
                    _actor.improveMood(1.0, "Realized Potential");
                    return;
                }
                _actor.resetPerks();
                _actor.m.PerkPoints++;
                _actor.improveMood(1.0, "Realized Potential");
                return {
                    title = "Realized Potential grows and unlocks"
                    items = _this.addPerkTrees(["pgc.rf_shared_1", "pgc.rf_weapon"],
                                               ["pg.rf_tactician"])
                };
            }
        }
    ]
    function create() {
        m.ID = "perk.hackflows.potential";
        setup();

        m.Type = ::Const.SkillType.Perk | this.Const.SkillType.StatusEffect;
        m.Order = ::Const.SkillOrder.Perk;
        if (::std.Util.isIn("IsRefundable", m)) m.IsRefundable = false;
    }

    function isHidden() {
        return m.Stage == 0;
    }

    function setup() {
        local suffix = "_" + m.Stage + (m.Failed ? "_fail" : "");
        m.ID = "perk.hackflows.potential" + suffix;

        local perk = ::Const.Perks.LookupMap[m.ID];
        m.Name = perk.Name;
        m.Description = perk.Fluff;
        m.Icon = perk.Icon;
        m.IconDisabled = perk.IconDisabled;
    }

    function getChance() {
        local chance = m.BaseChances[m.Stage];
        local skills = getContainer().getActor().getSkills();
        if (skills.hasSkill("trait.player")) chance += 10;
        if (skills.hasSkill("trait.lucky")) chance += 10;
        if (skills.hasSkill("trait.master")) chance += 10; // Elite Few - Master Bros mod
        if (skills.hasSkill("trait.immortal_warrior")) chance += 10; // Immortal Warriors mod
        return chance;
    }

    function getBonus() {
        local bonuses = ::HackflowsPerks.isVanilla() ? [0 2 5 10] : [0 3 7 12];
        return bonuses[m.Stage];
    }
    function getExtraWagePercent() {
        return m.Stage == 3 ? 100 :
               m.Stage == 2 ? 50 : 0;
    }

    function isHidden() {
        return getBonus() == 0;
    }

    // What Rising Potential cured, kept in flags to not change the skill's save format
    function getCured() {
        local flags = getContainer().getActor().getFlags();
        if (!flags.has("hackflows.potential_cured")) return null;
        local name = flags.get("hackflows.potential_cured");
        return flags.get("hackflows.potential_cured_injury") ? "Cured " + name : "Got rid of " + name;
    }

    function getTooltip() {
        local ret = skill.getTooltip();
        local bonus = getBonus();
        if (bonus > 0) {
            ret.push({
                id = 6
                type = "text"
                icon = "ui/icons/ambition_tooltip.png"
                text = ::std.Text.positive("+" + bonus) + " to all attributes"
            })
        }
        local cured = getCured();
        if (cured != null) ret.push({id = 8, type = "text", icon = "ui/icons/special.png", text = cured});
        local wagePercent = getExtraWagePercent();
        if (wagePercent > 0) {
            ret.push({
                id = 7,
                type = "text",
                icon = "ui/icons/money.png",
                text = ::std.Text.negative("+" + wagePercent + "%") + " more daily wage"
            })
        }
        return ret;
    }

    function onUpdate(_properties) {
        local bonus = getBonus();
        if (bonus > 0) {
            _properties.Hitpoints += bonus;
            _properties.Stamina += bonus;
            _properties.Initiative += bonus;
            _properties.Bravery += bonus;
            _properties.MeleeSkill += bonus;
            _properties.RangedSkill += bonus;
            _properties.MeleeDefense += bonus;
            _properties.RangedDefense += bonus;
        }
        _properties.DailyWageMult *= 1 + 0.01 * getExtraWagePercent();
    }

    function onAdded() {
        // Patch old saves, TODO: remove in next release
        if (::std.Util.isIn("IsRefundable", m)) m.IsRefundable = false;

        if (!m.IsNew) return;

        m.WillSucceed = ::Math.rand(1, 100) <= getChance();

         // Catch up for previous levels, in case we migrate or otherwise not add on level 1
        _syncLevel();
    }

    // Requires MSU
    function onUpdateLevel() {
        _onUpdateLevel(getContainer().getActor().m.Level);
    }

    function _syncLevel() {
        local container = getContainer();
        if (::std.Util.isNull(container)) return;
        for (local level = 2; level <= container.getActor().m.Level; level++)
            _onUpdateLevel(level);
    }

    function _onUpdateLevel(_level) {
        if (!(m.Stage in Stages) || m.Failed) return;
        local stage = Stages[m.Stage];

        local actor = getContainer().getActor();
        local isSlave = ::World.Assets.getOrigin().getID() == "scenario.manhunters"
                        && actor.getBackground().getID() == "background.slave";

        if (_level == stage.Level || isSlave && _level == stage.SlaveLevel) {
            if (m.WillSucceed) {
                m.Stage++;
                m.WillSucceed = ::Math.rand(1, 100) <= getChance();
            } else {
                m.Failed = true;
            }

            // Update perk def in the tree
            local dynamic = !::HackflowsPerks.isVanilla();
            if (dynamic) actor.getPerkTree().removePerk(getID());
            setup();
            if (dynamic) actor.getPerkTree().addPerk(getID(), 1);

            local changes = [{
                id = getID()
                icon = getIcon()
                tooltip = getTooltip()
            }];
            local title = m.Name;
            local more = m.Failed ? null : stage.up(this, actor);
            if (more != null && more.items.len() > 0) {
                title = more.title;
                changes.extend(more.items);
            }
            // Show level up change
            actor.addLevelUpChanges(title, changes)
        }
    }

    function healOrRemoveBadTrait() {
        local cured = cureInjury();
        if (cured != null) return cured;
        local skills = getContainer();
        local bad = ::std.Player.BadTraitIds.filter(@(_, id) skills.hasSkill(id));
        if (bad.len() == 0) return null;
        local removed = skills.getSkillByID(bad[::Math.rand(0, bad.len() - 1)]);
        skills.remove(removed);
        return _cured(removed, false);
    }

    function cureInjury() {
        local removed = ::std.Player.removePermanentInjury(getContainer().getActor());
        return removed == null ? null : _cured(removed, true);
    }

    function _cured(_skill, _injury) {
        local flags = getContainer().getActor().getFlags();
        flags.set("hackflows.potential_cured_injury", _injury);
        flags.set("hackflows.potential_cured", _skill.getName());
        local fixes = "Rising Potential grows and fixes";
        local removes = "Rising Potential grows and removes";
        return {
            title = _injury ? fixes : removes
            items = [{
                id = _skill.getID()
                icon = _skill.getIcon()
                tooltip = _skill.getTooltip()
                removed = true
            }]
        };
    }

    function addPerkTrees(_categories, _exclude = []) {
        local actor = getContainer().getActor();
        local perkTree = actor.getPerkTree();
        local added = [];

        foreach (categoryID in _categories) {
            // COPYPASTA FROM reforged/scripts/skills/perks/perk_rf_realized_potential
            local newPerkGroup = ::DynamicPerks.PerkGroupCategories.findById(categoryID)
                .getWeightedRandomPerkGroup(perkTree, @(_pgID) _exclude.find(_pgID) == null);
            // DynamicPerks gives an ID of no group when none is left
            local group = ::DynamicPerks.PerkGroups.findById(newPerkGroup);
            if (group != null) {
                perkTree.addPerkGroup(newPerkGroup);
                added.push({
                    id = newPerkGroup
                    icon = group.getIcon()
                    tooltip = group.getTooltip()
                    removed = false
                });
            }
            // local category = ::DynamicPerks.PerkGroupCategories.findById(categoryID);
            // foreach (groupID in category.getGroups()) {
            //     if (perkTree.hasPerkGroup(groupID)) _exclude.push(groupID);
            // }
            // local newPerkGroup = category.getRandomGroup(exclude);
            // if (newPerkGroup != null) perkTree.addPerkGroup(newPerkGroup);
        }

        // COPYPASTA FROM reforged/scripts/skills/perks/perk_rf_realized_potential
        // Adjust bro's perk tree so that no row is longer than 13 perks (so that it fits in the UI properly)
        foreach (i, row in perkTree.getTree())
        {
            if (row.len() <= 13)
                continue;

            for (local i = row.len() - 1; i > 12; i--)
            {
                local id = row[i].ID;
                local tier = i + 1;
                perkTree.removePerk(id);
                if (tier != 7) perkTree.addPerk(id, tier + 1);
            }
        }
        return added;
    }

    function onSerialize(_out) {
        skill.onSerialize(_out);
        _out.writeU8(m.Stage);
        _out.writeBool(m.WillSucceed);
        _out.writeBool(m.Failed);
    }

    function onDeserialize(_in) {
        skill.onDeserialize(_in);
        m.Stage = _in.readU8();
        m.WillSucceed = _in.readBool();
        m.Failed = _in.readBool();
        setup();
    }
})
