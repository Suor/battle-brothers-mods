::FunFacts.mh.hook("scripts/entity/tactical/player", function (q) {
    this.logInfo("ff: Hook entity/tactical/player");
    q.m.FunFacts <- null;

    q.create = @(__original) function( ... ) {
        vargv.insert(0, this);
        local ret = __original.acall(vargv);
        this.m.FunFacts = ::new("scripts/mods/fun_facts/fun_facts");
        this.m.FunFacts.setPlayer(this);
        return ret;
    }

    q.setName = @(__original) function(_value) {
        __original(_value);
        this.m.FunFacts.setName(this.getName());
    }

    q.setTitle = @(__original) function(_value) {
        __original(_value);
        this.m.FunFacts.setName(this.getName());
    }

    q.onBeforeCombatResult = @(__original) function( ... ) {
        vargv.insert(0, this);
        local ret = __original.acall(vargv);
        // A struck-down survivor's battle was recorded in onDeath, he may still be left to die
        if (::Tactical.getSurvivorRoster().getAll().find(this) == null)
            this.m.FunFacts.onCombatEnd(this);
        return ret;
    }

    q.getRosterTooltip = @(__original) function( ... ) {
        vargv.insert(0, this);
        local ret = __original.acall(vargv);
        this.m.FunFacts.extendTooltip(ret, 6);
        return ret;
    }

    // _killer, _skill, _tile, _fatalityType
    q.onDeath = @(__original) function ( ... ) {
        vargv.insert(0, this);
        local ret = __original.acall(vargv);
        if (!this.isGuest()) {
            // this.m.FunFacts.clearRanks();
            this.m.FunFacts.onCombatEnd(this);
            local casualties = ::Tactical.getCasualtyRoster().getAll();
            casualties[casualties.len() - 1].m.FunFacts = this.m.FunFacts;
        }
        // this.m.FunFacts.onDeath(vargv[1], vargv[4]);
        else if (!this.m.IsGuest && !this.Tactical.State.isScenarioMode() && vargv[4] != this.Const.FatalityType.Unconscious && (vargv[2] != null && vargv[1] != null || vargv[4] == this.Const.FatalityType.Devoured || vargv[4] == this.Const.FatalityType.Kraken))
        {
            this.m.FunFacts.onCombatEnd(this);
        }
        return ret;
    }

    q.onCombatStart = @(__original) function () {
        // TODO: move to FunFacts
        this.m.ff_fled <- 0;
        this.m.ff_returned <- 0;
        this.m.FunFacts.onCombatStart(this);
        return __original();
    }

    q.checkMorale = @(__original) function(...) {
        local oldMoraleState = this.m.MoraleState;

        vargv.insert(0, this);
        local ret = __original.acall(vargv);

        local fleeing = this.Const.MoraleState.Fleeing;
        if (oldMoraleState != fleeing && this.m.MoraleState == fleeing) {
            // this.m.FunFacts.onFled(this);
            this.m.ff_fled++;
        } else if (oldMoraleState == fleeing && this.m.MoraleState != fleeing) {
            this.m.ff_returned++;
        }
        return ret;
    }

    q.onHired = @(__original) function () {
        __original();
        local hiringCost = ::FunFacts.Hiring
            ? ::Math.ceil(this.getHiringCost() * ::World.Assets.m.HiringCostMult) : 0;
        this.m.FunFacts.onHired(hiringCost);
    }

    q.onSerialize = @(__original) function(_out) {
        ::std.Flags.pack(this.getFlags(), "FunFacts", this.m.FunFacts.pack());
        return __original(_out);
    }

    q.onDeserialize = @(__original) function (_in) {
        __original(_in);
        this.m.FunFacts.setName(this.getName());

        local ffState = ::std.Flags.unpack(this.getFlags(), "FunFacts");
        if (ffState) this.m.FunFacts.unpack(ffState);
    }
});
