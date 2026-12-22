local debug = false;

this.autopilot_summon_beast <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        PossibleSkills = [
            "actives.druid_summon_beast"
            "actives.spawn_spider" // NgGH's Spider Eggs
        ],
        Skill = null,
        TargetTile = null,
    },
    function create()
    {
        this.m.ID = this.Const.AI.Behavior.ID.AP_SummonBeast;
        this.m.Order = this.Const.AI.Behavior.Order.AP_SummonBeast;
        this.behavior.create();
    }

    function onEvaluate( _entity )
    {
        this.m.Skill = null;
        this.m.TargetTile = null;

        local score = ::Const.AI.Behavior.Score.AP_SummonBeast;
        score *= this.getProperties().BehaviorMult[this.m.ID];

        if (_entity.getActionPoints() < this.Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == this.Const.MoraleState.Fleeing) return 0;

        // selectSkill also checks AP, Fatigue and the skill's own isUsable (cooldown)
        this.m.Skill = this.selectSkill(this.m.PossibleSkills);
        if (this.m.Skill == null) {
            // NgGH's Spider Eggs lay one more if they can't hatch any
            this.m.Skill = this.selectSkill(["actives.add_egg"]);
            if (this.m.Skill == null) return 0;
            this.m.TargetTile = _entity.getTile();
            return score;
        }

        local spot = ::Autopilot.summonSpot(this, _entity, this.m.Skill);
        if (spot == null) return 0;
        this.m.TargetTile = spot.Tile;

        // With Hatch use it more, basically on cooldown. Without it - wait for the moment.
        // Eggs have nothing else to do.
        if (!("hasHatch" in this.m.Skill) || this.m.Skill.hasHatch()) {
            if (debug) ::logInfo("summon: hatch, nearest=" + spot.Nearest + " score=" + score);
            return score * 2;
        }

        score *= spot.Mult;
        if (debug) ::logInfo("summon: single, nearest=" + spot.Nearest + " score=" + score);
        return score;
    }

    function onExecute( _entity )
    {
        if (this.Const.AI.VerboseMode) {
            ::logInfo("* " + _entity.getName() + ": Summons a beast!");
        }

        // With this on a hatched spider acts by itself, otherwise it waits for the player.
        // It's the player's switch, so put it back.
        local flags = _entity.getFlags(), auto = flags.get("autopilot_spiderling");
        local isEggs = this.m.Skill.getID() == "actives.spawn_spider";
        if (isEggs) flags.set("autopilot_spiderling", true);
        this.m.Skill.use(this.m.TargetTile);
        if (isEggs) flags.set("autopilot_spiderling", auto);

        if (!_entity.isHiddenToPlayer()) {
            this.getAgent().declareAction();
        }

        this.m.Skill = null;
        this.m.TargetTile = null;
        return true;
    }
});
