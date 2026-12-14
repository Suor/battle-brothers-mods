// Its bonuses live in the bro's flags, so the trait itself is never saved
this.sg_tempered_trait <- this.inherit("scripts/skills/traits/character_trait", {
    m = {
        New = []
        DamageReduction = 0.0
    }
    function create() {
        this.character_trait.create();
        this.m.ID = "trait.sg_tempered";
        this.m.Name = "Tempered";
        this.m.Icon = "ui/traits/sg_tempered.png";
        this.m.Description = "Things this character went through would have broken anyone else. They made him.";
        this.m.Order = ::Const.SkillOrder.Trait - 9;
        this.m.IsSerialized = false;
    }

    function getTooltip() {
        local ret = this.character_trait.getTooltip();
        local bro = this.getContainer().getActor(), flags = bro.getFlags(), sg = ::StupidGame;
        local new = this.m.New;
        local green = @(s) "[color=" + ::Const.UI.Color.PositiveValue + "]" + s + "[/color]";
        local function row(_icon, _text) {
            ret.push({id = 10 + ret.len(), type = "text", icon = "ui/icons/" + _icon + ".png", text = _text});
        }
        // A bonus is a line on what earned it, then a line per effect
        local function add(_key, _reason, _effects) {
            if (!sg.has(bro, _key)) return;
            row("ambition_tooltip", (new.find(_key) != null ? green("New! ") : "") + _reason);
            foreach (e in _effects) row(e[0], e[1]);
        }
        local function day(_key) {
            return " on day " + flags.get(sg.Flag + _key);
        }

        local rank = flags.getAsInt(sg.Flag + "Cultist");
        local cultist = [
            [["bravery", green("+5") + " Resolve"], ["morale", "No morale check upon allies dying"]],
            [["morale", "No morale check upon losing hitpoints"]],
            [["fatigue", green("+2") + " Fatigue Recovery per turn"]],
            [["health", green("+20") + " Hitpoints"]],
            [["melee_defense", green("+5") + " Melee Defense"], ["ranged_defense", green("+5") + " Ranged Defense"],
             ["morale", "Not affected by fresh injuries"]]
        ];
        if (rank >= 2) cultist[0][0] = ["bravery", green("+10") + " Resolve"];
        local cultistEffects = [];
        foreach (effects in cultist.slice(0, rank)) cultistEffects.extend(effects);
        local next = rank < sg.CultistMax ? format(", next rank for %d", 5 + rank) : "";
        add("Cultist", format("Killed %d+ in a single battle%s", 4 + rank, next), cultistEffects);
        add("Endurance", "Survived with no armor left and a quarter of health" + day("Endurance"),
            [["armor_body", "Gains 5% damage reduction with every hit taken, up to 25%"]]);
        add("Quickness", "Killed a hundred, two per battle",
            [["action_points", "Regains 1 Action Point upon killing an enemy on his turn"]]);
        add("Resolve", "Survived a battle where half the company fell" + day("Resolve"),
            [["morale", "Re-rolls every failed morale check"], ["level", "Got an extra level up"]]);
        add("Mad", "One of the last two standing" + day("Mad"),
            [["special", green("+5") + " to all attributes"], ["morale", "Immune to mental attacks"]]);
        add("TeamPlayer", "Killed two brothers in one battle" + day("TeamPlayer"),
            [["special", "50% lower chance to inflict friendly fire"]]);
        add("Finger", "Lost a finger" + day("Finger"), [["melee_defense", green("+5") + " Melee Defense"]]);
        add("Ear", "Lost an ear" + day("Ear"), [["ranged_defense", green("+5") + " Ranged Defense"]]);
        return ret;
    }

    function onUpdate( _properties ) {
        local bro = this.getContainer().getActor(), sg = ::StupidGame, p = _properties;
        local rank = bro.getFlags().getAsInt(sg.Flag + "Cultist");
        if (rank >= 1) {
            p.Bravery += rank >= 2 ? 10 : 5;
            p.IsAffectedByDyingAllies = false;
        }
        if (rank >= 2) p.IsAffectedByLosingHitpoints = false;
        if (rank >= 3) p.FatigueRecoveryRate += 2;
        if (rank >= 4) p.Hitpoints += 20;
        if (rank >= 5) {
            p.MeleeDefense += 5;
            p.RangedDefense += 5;
            p.IsAffectedByFreshInjuries = false;
        }

        if (sg.has(bro, "Endurance")) p.DamageReceivedTotalMult *= 1.0 - this.m.DamageReduction;
        if (sg.has(bro, "Resolve")) p.RerollMoraleChance = 100;
        if (sg.has(bro, "Mad")) {
            p.MoraleCheckBraveryMult[::Const.MoraleCheckType.MentalAttack] *= 1000.0;
            foreach (attr in ["Hitpoints" "Bravery" "Stamina" "Initiative"
                              "MeleeSkill" "RangedSkill" "MeleeDefense" "RangedDefense"])
                p[attr] += 5;
        }
        if (sg.has(bro, "Finger")) p.MeleeDefense += 5;
        if (sg.has(bro, "Ear")) p.RangedDefense += 5;
    }

    function onCombatStarted() {
        this.m.DamageReduction = 0.0;
        this.m.New = [];
    }
    function onCombatFinished() {
        this.m.DamageReduction = 0.0;
    }

    function onDamageReceived( _attacker, _damageHitpoints, _damageArmor ) {
        if (!::StupidGame.has(this.getContainer().getActor(), "Endurance")) return;
        if (_attacker != null && _attacker.getID() != this.getContainer().getActor().getID())
            this.m.DamageReduction = ::Math.minf(0.25, this.m.DamageReduction + 0.05);
    }

    function onTargetKilled( _targetEntity, _skill ) {
        local actor = this.getContainer().getActor();
        if (!::StupidGame.has(actor, "Quickness") || actor.isAlliedWith(_targetEntity)) return;
        if (actor.getActionPoints() == actor.getActionPointsMax()) return;

        local active = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (active != null && active.getID() == actor.getID()) {
            actor.setActionPoints(::Math.min(actor.getActionPointsMax(), actor.getActionPoints() + 1));
            actor.setDirty(true);
            this.spawnIcon("trait_icon_71", actor.getTile());
        }
    }

    function onAnySkillUsed( _skill, _targetEntity, _properties ) {
        local actor = this.getContainer().getActor();
        if (!::StupidGame.has(actor, "TeamPlayer")) return;
        if (_skill.isAttack() && _targetEntity != null && _targetEntity.getID() != actor.getID()
                && _targetEntity.getFaction() == actor.getFaction()) {
            _properties.MeleeSkillMult *= 0.5;
            _properties.RangedSkillMult *= 0.5;
        }
    }
})
