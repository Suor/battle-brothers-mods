local mod = ::Hooks.getMod("mod_autopilot_new");

// Recover against attacking, over this turn and the next two: hits dealt and taken, each as a share of the victim's
// health and armor. Defense, initiative and damage tied to fatigue are read off the bro set to that fatigue.
local Horizon = 3;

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
// Skills the AI attacks with, not shield bashes and the like that do no damage
local damaging = null;
local function isDamaging(_skill) {
    if (damaging == null) {
        damaging = {};
        foreach (b in ["ai_attack_default", "ai_attack_bow"])
            foreach (id in ::new("scripts/ai/tactical/behaviors/" + b).m.PossibleSkills) damaging[id] <- true;
    }
    return _skill.getID() in damaging;
}
// The best a skill at hand does per turn: {skill, value, target}; to the target if given, else to whoever it reaches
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

mod.hook("scripts/ai/tactical/behaviors/ai_recover", function (q) {
    q.onEvaluate = @(__original) function (_entity) {
        if (!("_autopilot" in _entity.m)) return __original(_entity);
        m.Skill = null;
        local p = _entity.getCurrentProperties(), F = _entity.getFatigue(), M = _entity.getFatigueMax();
        local R = ::Math.max(0, p.FatigueRecoveryRate) * p.FatigueRecoveryRateMult;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP || F <= R + 5) return 0;
        local adrenaline = getAgent().getBehavior(::Const.AI.Behavior.ID.Adrenaline);
        if (adrenaline != null && adrenaline.getUsedLast() == ::Time.getRound() - 1) return 0;
        local skill = selectSkill(m.PossibleSkills);
        if (skill == null) return 0;

        local opponents = [];
        foreach (o in getAgent().getKnownOpponents())
            if (!::std.Util.isNull(o.Actor) && o.Actor.isAlive() && o.Actor.isAttackable()) opponents.push(o.Actor);
        local mine = bestAttack(_entity, null, opponents);
        // Nobody to hit from here: nothing to weigh against, vanilla's rules
        if (mine.skill == null) return __original(_entity);

        // Foes hitting him, their blows split among those of us they reach
        local foes = [], allies = ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction());
        foreach (o in opponents) {
            local theirs = bestAttack(o, _entity);
            if (theirs.skill == null) continue;
            local reach = theirs.skill.getMaxRange(), near = 0;
            foreach (a in allies) if (a.isAlive() && a.isPlacedOnMap() && a.getTile().getDistanceTo(o.getTile()) <= reach) near++;
            foes.push({actor = o, share = 1.0 / ::Math.max(1, near)});
        }

        local cache = {};
        local measure = function (_fatigue) {
            local key = ::Math.round(_fatigue);
            if (key in cache) return cache[key];
            local was = _entity.m.Fatigue, r = {hit = 0.0, order = 0.0, taken = 0.0, foes = []}, error = null;
            _entity.m.Fatigue = key;
            _entity.getSkills().update();
            try {
                r.hit = hitValue(mine.skill, mine.target);
                r.order = nextOrder(_entity);
                foreach (f in foes) {
                    local taken = f.share * bestAttack(f.actor, _entity).value;
                    r.taken += taken;
                    r.foes.push({taken = taken, hit = hitValue(mine.skill, f.actor)});
                }
            } catch (e) {
                error = e;
            }
            _entity.m.Fatigue = was;
            _entity.getSkills().update();
            if (error != null) throw error;
            return cache[key] <- r;
        };

        local c = mine.skill.getActionPointCost(), f = mine.skill.getFatigueCost(), A = _entity.getActionPointsMax();
        local recovered = "getRecoveredFat" in skill ? F - skill.getRecoveredFat(_entity.getActionPoints()) : F / 2;
        local play = function (_recover) {
            local fat = _recover ? ::Math.max(0, recovered) : F, ap = _entity.getActionPoints(), turns = [];
            for (local i = 0; i < Horizon; i++) {
                if (i > 0) {
                    fat = ::Math.max(0, ::Math.min(M - 15, fat - R));
                    ap = A;
                }
                local n = _recover && i == 0 ? 0 : ::Math.min(ap / c, f > 0 ? ::Math.floor((M - fat) / f) : ap / c);
                n = ::Math.max(0, n);
                local start = fat;
                fat += n * f;
                turns.push({n = n, start = start, end = fat});
            }
            local value = 0.0;
            foreach (t in turns) value += t.n * measure(t.start).hit - measure(t.end).taken;
            return {value = value, turns = turns};
        };
        local without = play(false), with = play(true);

        // Going before a foe next round, our blows land before his
        local first = 0.0, early = measure(with.turns[0].end), late = measure(without.turns[0].end);
        foreach (i, o in foes) {
            local theirs = nextOrder(o.actor);
            if (early.order > theirs && late.order <= theirs)
                first += ::Math.minf(1.0, with.turns[1].n * early.foes[i].hit) * early.foes[i].taken;
        }

        local now = measure(F).hit;
        local gain = (with.value + first - without.value) / ::Math.maxf(0.01, now);
        if (::Const.AI.VerboseMode)
            logInfo("* " + _entity.getName() + ": Recover gains " + gain + " attacks, first strike " + first);
        if (gain <= 0) return 0;
        m.Skill = skill;
        return ::Const.AI.Behavior.Score.Attack * ::Math.minf(2.0, 1.0 + gain) * getProperties().BehaviorMult[m.ID];
    }
});
