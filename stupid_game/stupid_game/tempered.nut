// Bonuses for what a bro lived through, kept in his flags and granted by trait.sg_tempered
local sg = ::StupidGame <- {
    Flag = "sg."
    TraitID = "trait.sg_tempered"
    CultistMax = 5
    ImmortalID = "trait.immortal_warrior"
    Battle = null
}

sg.newBattle <- function () {
    this.Battle = {Started = {}, Dead = 0, ImmortalDied = false, TeamKills = {}};
}

sg.award <- function (_bro, _key, _value = null) {
    local flags = _bro.getFlags();
    flags.set(this.Flag + _key, _value != null ? _value : ::World.getTime().Days);
    return _key;
}

sg.has <- @(_bro, _key) _bro.getFlags().has(this.Flag + _key);

sg.checkScars <- function (_bro) {
    local ids = _bro.getSkills().query(::Const.SkillType.PermanentInjury).map(@(s) s.getID());
    local scars = {finger = "injury.missing_finger", ear = "injury.missing_ear"};
    local others = ids.filter(@(_, id) id != scars.finger && id != scars.ear);
    if (others.len() > 0) return [];

    local added = [];
    if (ids.find(scars.finger) != null && !this.has(_bro, "Finger")) added.push(this.award(_bro, "Finger"));
    if (ids.find(scars.ear) != null && !this.has(_bro, "Ear")) added.push(this.award(_bro, "Ear"));
    return added;
}

sg.checkBattle <- function (_bro, _end) {
    local added = [], B = this.Battle;
    local id = _bro.getID();
    local fought = B != null && id in B.Started;

    local rank = _bro.getFlags().getAsInt(this.Flag + "Cultist");
    if (rank < this.CultistMax && _bro.getCombatStats().Kills >= 5 + rank)
        added.push(this.award(_bro, "Cultist", rank + 1));

    local struckDown = ::Tactical.getSurvivorRoster().getAll().filter(@(_, b) b.getID() == id).len() > 0;
    if (fought && !struckDown && !this.has(_bro, "Endurance")
            && _end.HpPct <= 0.25 && _end.Head == 0 && _end.Body == 0)
        added.push(this.award(_bro, "Endurance"));

    local life = _bro.getLifetimeStats();
    if (!this.has(_bro, "Quickness") && life.Kills >= 100 && life.Kills >= 2 * life.Battles)
        added.push(this.award(_bro, "Quickness"));

    if (fought && B.Started.len() >= 10) {
        local started = B.Started.len();
        local mainOk = !_bro.getSkills().hasSkill(this.ImmortalID) || B.ImmortalDied;
        if (!this.has(_bro, "Resolve") && B.Dead * 2 >= started && mainOk) {
            added.push(this.award(_bro, "Resolve"));
            _bro.m.LevelUps += 1;
            _bro.fillAttributeLevelUpValues(1, true);
        }
        if (!this.has(_bro, "Mad") && started - B.Dead <= 2)
            added.push(this.award(_bro, "Mad"));
    }

    if (fought && !this.has(_bro, "TeamPlayer") && id in B.TeamKills && B.TeamKills[id] >= 2)
        added.push(this.award(_bro, "TeamPlayer"));

    added.extend(this.checkScars(_bro));
    return added;
}

sg.isTempered <- function (_bro) {
    foreach (key in ["Cultist", "Endurance", "Quickness", "Resolve", "Mad", "TeamPlayer", "Finger", "Ear"])
        if (this.has(_bro, key)) return true;
    return false;
}

sg.refresh <- function (_bro, _added = []) {
    if (!this.isTempered(_bro)) return;
    local skills = _bro.getSkills();
    local trait = skills.getSkillByID(this.TraitID);
    if (trait == null) {
        trait = ::new("scripts/skills/traits/sg_tempered_trait");
        skills.add(trait);
    }
    trait.m.New = _added;
}

local mod = ::Hooks.getMod("mod_stupid_game");

mod.hook("scripts/states/tactical_state", function (q) {
    q.onInit = @(__original) function () {
        sg.newBattle();
        return __original();
    }
})

mod.hook("scripts/entity/tactical/player", function (q) {
    q.onCombatStart = @(__original) function () {
        if (!this.isGuest()) {
            if (sg.Battle == null) sg.newBattle();
            sg.Battle.Started[this.getID()] <- true;
        }
        return __original();
    }

    q.onDeath = @(__original) function (_killer, _skill, _tile, _fatalityType) {
        local B = sg.Battle;
        if (B != null && this.getID() in B.Started && _fatalityType != ::Const.FatalityType.Unconscious) {
            B.Dead++;
            if (this.getSkills().hasSkill(sg.ImmortalID)) B.ImmortalDied = true;
        }
        return __original(_killer, _skill, _tile, _fatalityType);
    }

    q.onActorKilled = @(__original) function (_actor, _tile, _skill) {
        local B = sg.Battle;
        if (B != null && ::isKindOf(_actor, "player") && _actor.getID() != this.getID()) {
            local id = this.getID();
            if (id in B.TeamKills) B.TeamKills[id]++; else B.TeamKills[id] <- 1;
        }
        return __original(_actor, _tile, _skill);
    }

    q.onBeforeCombatResult = @(__original) function () {
        // Combat end heals to at least 1 hp, so look before
        local end = {
            HpPct = this.getHitpointsPct()
            Head = this.getArmor(::Const.BodyPart.Head)
            Body = this.getArmor(::Const.BodyPart.Body)
        };
        __original();
        if (this.isGuest()) return;
        sg.refresh(this, sg.checkBattle(this, end));
    }

    q.onDeserialize = @(__original) function (_in) {
        __original(_in);
        sg.checkScars(this);
        sg.refresh(this);
    }
})

mod.hook("scripts/ui/global/data_helper", function (q) {
    q.convertStatisticsEntityToUIData = @(__original) function (_entity) {
        local ret = __original(_entity);
        if (ret.injuries == null) return ret;
        local trait = _entity.getSkills().getSkillByID(sg.TraitID);
        if (trait != null && trait.m.New.len() > 0)
            ret.injuries.insert(0, {id = trait.getID(), icon = trait.getIconColored()});
        return ret;
    }
})
