local mod = ::Hooks.getMod("mod_autopilot_new");

// Recover against attacking, over this turn and the next two: hits dealt and taken, each as a share of the victim's
// health and armor. Defense, initiative and damage tied to fatigue are read off the bro set to that fatigue.
local Horizon = 3;
// What a turn later counts, as a foe may be dead or the fight moved on by then; less when a foe next to him acts
// before him anyway. Rough estimates.
local Later = 0.7, LaterBehind = 0.5;

local function toughness(_a) {
    local B = ::Const.BodyPart, head = ::Const.CharacterProperties.HitChance[B.Head] / 100.0;
    return _a.getHitpoints() + head * _a.getArmor(B.Head) + (1 - head) * _a.getArmor(B.Body);
}
local function hitValue(_skill, _target) {
    local damage = _skill.getExpectedDamage(_target).TotalDamage;
    return _skill.getHitchance(_target) / 100.0 * damage / ::Math.maxf(1.0, toughness(_target));
}
// Wait's slowdown is gone by the next round
local function nextOrder(_a) {
    local p = _a.getCurrentProperties();
    return (_a.getInitiative() + p.InitiativeForTurnOrderAdditional) * p.InitiativeForTurnOrderMult;
}
// Attacks that deal damage: shield bashes, nets and hooks are utilities
local function isDamaging(_skill) {
    local O = ::Const.SkillOrder;
    local order = _skill.m.Order;
    return _skill.isAttack() && order >= O.OffensiveTargeted && order < O.UtilityTargeted;
}
// The best a skill at hand does per turn: {skill, value, target}; to the target if given,
// else to whoever is in range
local function bestAttack(_actor, _target, _targets = null) {
    local best = {skill = null, value = 0.0, target = null}, tile = _actor.getTile(), apMax = _actor.getActionPointsMax();
    foreach (s in _actor.getSkills().queryActives()) {
        local ap = s.getActionPointCost();
        if (!isDamaging(s) || ap == 0 || !s.isUsable()) continue;
        foreach (t in _targets == null ? [_target] : _targets) {
            if (!s.isInRange(t.getTile(), tile) || !s.onVerifyTarget(tile, t.getTile())) continue;
            local v = ::Math.max(1, apMax / ap) * hitValue(s, t);
            if (v > best.value) best = {skill = s, value = v, target = t};
        }
    }
    return best;
}

// Attacks, scored before Recover, weigh hit chance, damage and the target;
// none usable, he is too tired to swing: a plain attack's score
local function attackBehaviorScore(_agent) {
    local best = 0, ID = ::Const.AI.Behavior.ID;
    foreach (b in _agent.m.Behaviors)
        if (b.getName().find("Attack.") == 0 || b.getID() == ID.AP_AttackAlternate)
            best = ::Math.max(best, b.getScore());
    return best > 0 ? best : ::Const.AI.Behavior.Score.Attack;
}

mod.hook("scripts/ai/tactical/behaviors/ai_recover", function (q) {
    // One evaluation's reading: his best attack, foes hitting him, what a later turn counts
    q.m.Mine <- null;
    q.m.Foes <- null;
    q.m.Later <- Later;
    q.m.Measured <- null;
    q.m.Him <- null;

    // Last, to weigh every attack's fresh score
    q.create = @(__original) function () {
        __original();
        m.Order = 1000;
    }

    q.onEvaluate = @(__original) function (_entity) {
        if (!("_autopilot" in _entity.m)) return __original(_entity);
        m.Skill = null;
        local p = _entity.getCurrentProperties();
        local R = ::Math.max(0, p.FatigueRecoveryRate) * p.FatigueRecoveryRateMult;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getFatigue() <= R + 5) return 0;
        local adrenaline = getAgent().getBehavior(::Const.AI.Behavior.ID.Adrenaline);
        if (adrenaline != null && adrenaline.getUsedLast() == ::Time.getRound() - 1) return 0;
        local skill = selectSkill(m.PossibleSkills);
        if (skill == null) return 0;

        local opponents = [];
        foreach (o in getAgent().getKnownOpponents())
            if (!::std.Util.isNull(o.Actor) && o.Actor.isAlive() && o.Actor.isAttackable())
                opponents.push(o.Actor);
        m.Mine = bestAttack(_entity, null, opponents);
        // Nobody to hit from here: nothing to weigh against, vanilla's rules
        if (m.Mine.skill == null) return __original(_entity);

        local gain = recoverGain(_entity, skill, opponents);
        if (gain <= 0) return 0;
        m.Skill = skill;
        return attackBehaviorScore(getAgent()) * ::Math.minf(2.0, 1.0 + gain)
            * getProperties().BehaviorMult[m.ID];
    }

    // Attacks Recover gains him over this turn and the next ones, in his blows now
    q.recoverGain <- function (_entity, _skill, _opponents) {
        local F = _entity.getFatigue(), was = _entity.m.Fatigue, error = null, ret = 0;
        m.Him = readings(_entity);
        try {
            ret = gainAt(_entity, _skill, _opponents, F);
        } catch (err) {
            error = err;
        }
        _entity.m.Fatigue = was;
        _entity.getSkills().update();
        if (error != null) throw error;
        return ret;
    }

    // Read once: measuring leaves him set to another fatigue
    q.readings <- function (_entity) {
        local p = _entity.getCurrentProperties(), s = m.Mine.skill;
        return {
            R = ::Math.max(0, p.FatigueRecoveryRate) * p.FatigueRecoveryRateMult
            M = _entity.getFatigueMax()
            cost = s.getActionPointCost()
            fatigue = s.getFatigueCost()
            ap = _entity.getActionPoints()
            apMax = _entity.getActionPointsMax()
        }
    }

    q.gainAt <- function (_entity, _skill, _opponents, F) {
        m.Foes = foesOf(_entity, _opponents);
        m.Measured = {};
        local recovered = ::Math.max(0, "getRecoveredFat" in _skill
            ? F - _skill.getRecoveredFat(_entity.getActionPoints()) : F / 2);
        local early = measure(_entity, recovered);
        m.Later = Later;
        foreach (o in m.Foes)
            if (o.actor.getTile().getDistanceTo(_entity.getTile()) == 1
                && nextOrder(o.actor) > early.order) m.Later = LaterBehind;

        local without = play(_entity, F, false), with = play(_entity, recovered, true);
        local late = measure(_entity, without.turns[0].end);
        local first = firstStrike(early, late, with.turns[1]);
        local now = measure(_entity, F).hit;
        local gain = (with.value + first - without.value) / ::Math.maxf(0.01, now);
        if (::Const.AI.VerboseMode)
            logInfo("* " + _entity.getName() + ": Recover gains " + gain + " attacks, first strike "
                + first);
        return gain;
    }

    // Foes hitting him, their blows split among those of us in their range
    q.foesOf <- function (_entity, _opponents) {
        local foes = [];
        local allies = ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction());
        foreach (o in _opponents) {
            local theirs = bestAttack(o, _entity);
            if (theirs.skill == null) continue;
            local range = theirs.skill.getMaxRange(), near = 0;
            foreach (a in allies)
                if (a.isAlive() && a.isPlacedOnMap()
                    && a.getTile().getDistanceTo(o.getTile()) <= range) near++;
            foes.push({actor = o, share = 1.0 / ::Math.max(1, near)});
        }
        return foes;
    }

    // What he deals and takes at a fatigue, read off him set to it
    q.measure <- function (_entity, _fatigue) {
        local key = ::Math.round(_fatigue);
        if (key in m.Measured) return m.Measured[key];
        local r = {hit = 0.0, order = 0.0, taken = 0.0, foes = []};
        _entity.m.Fatigue = key;
        _entity.getSkills().update();
        r.hit = hitValue(m.Mine.skill, m.Mine.target);
        r.order = nextOrder(_entity);
        foreach (f in m.Foes) {
            local taken = f.share * bestAttack(f.actor, _entity).value;
            r.taken += taken;
            r.foes.push({taken = taken, hit = hitValue(m.Mine.skill, f.actor)});
        }
        return m.Measured[key] <- r;
    }

    // His turns over the horizon from _fatigue, Recover first if _recover: {value, turns}
    q.play <- function (_entity, _fatigue, _recover) {
        local M = m.Him.M, R = m.Him.R, c = m.Him.cost, f = m.Him.fatigue;
        local fat = _fatigue, ap = m.Him.ap, turns = [];
        for (local i = 0; i < Horizon; i++) {
            if (i > 0) {
                fat = ::Math.max(0, ::Math.min(M - 15, fat - R));
                ap = m.Him.apMax;
            }
            local n = _recover && i == 0 ? 0
                : ::Math.min(ap / c, f > 0 ? ::Math.floor((M - fat) / f) : ap / c);
            n = ::Math.max(0, n);
            turns.push({n = n, start = fat, end = fat + n * f});
            fat += n * f;
        }
        // What is left of him, a rough chance he lives on: he loses no more than that,
        // and hits only while alive
        local value = 0.0, w = 1.0, alive = 1.0;
        foreach (t in turns) {
            local taken = ::Math.minf(alive, measure(_entity, t.end).taken);
            t.alive <- alive;
            value += w * (alive * t.n * measure(_entity, t.start).hit - taken);
            alive -= taken;
            w *= m.Later;
        }
        return {value = value, turns = turns};
    }

    // Going before a foe next round, our blows land before his
    q.firstStrike <- function (_early, _late, _turn) {
        local first = 0.0;
        foreach (i, o in m.Foes) {
            local theirs = nextOrder(o.actor), mine = _early.foes[i];
            if (_early.order > theirs && _late.order <= theirs)
                first += m.Later * _turn.alive * ::Math.minf(1.0, _turn.n * mine.hit) * mine.taken;
        }
        return first;
    }
});
