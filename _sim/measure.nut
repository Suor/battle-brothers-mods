// What a battle cost and how near it was: risk is the sum of chances to be struck down by each
// blow, hits and misses alike, so on the average it is the number of the fallen but owes less to
// luck.
// It only looks, draws no random numbers
::Sim.Measure <- {
    Steps = 5,
    Risk = null,  // ours and theirs struck down, ours killed
    Men = null,  // {b, hp, armor} of ours as the battle begins
    Lives = null,  // a chance to live of each of ours struck down
    function begin() {
        this.Risk = [0.0, 0.0, 0.0];
        this.Lives = [];
        this.Men = [];
        foreach (i, all in ::Tactical.Entities.getAllInstances()) foreach (e in all) {
            if (!e.isAlive() || e.isNonCombatant()) continue;
            local ours = i == ::Const.Faction.Player;
            if (ours) this.Men.push({b = e, hp = e.getHitpoints(), armor = this.armor(e)});
            else if (e.isAlliedWithPlayer()) continue;
            this.watch(e, ours ? 0 : 1);
        }
    },
    armor = @(_e) _e.getArmor(::Const.BodyPart.Head) + _e.getArmor(::Const.BodyPart.Body),
    function watch(_e, _side) {
        local M = this, attacked = _e.onAttacked, killed = _e.isReallyKilled;
        // The hit chance is known by now, the roll is not used
        _e.onAttacked <- function (_attacker) {
            for (local i = 2, s; i < 8 && (s = ::getstackinfos(i)) != null; i++) {
                if (!("attackInfo" in s.locals)) continue;
                local p = M.chance(s.locals["this"], s.locals.attackInfo, this);
                M.Risk[_side] += p[0];
                if (_side == 0) M.Risk[2] += p[0] - p[1] * M.lives(this);
                break;
            }
            return attacked.call(this, _attacker);
        };
        if (_side == 0) _e.isReallyKilled <- function (_fatality) {
            M.Lives.push(_fatality == ::Const.FatalityType.None ? M.lives(this) : 0.0);
            return killed.call(this, _fatality);
        };
    },
    // A chance of one struck down to live, maimed: as the game and Vibe's lucky ones roll it
    function lives(_b) {
        local mult = _b.getCurrentProperties().SurviveWithInjuryChanceMult;
        local p = ::Math.floor(::Const.Combat.SurviveWithInjuryChance * mult) / 100.0;
        p = ::Math.maxf(0.0, ::Math.minf(1.0, p));
        return p > 0 && _b.getSkills().hasSkill("trait.lucky") ? 0.25 + 0.75 * p : p;
    },
    // Of a blow that kills to leave no chance to live
    function fatality(_skill, _p, _part) {
        local head = _part == ::Const.BodyPart.Head, no = 1.0;
        foreach (x in [[_skill.getChanceDecapitate(), head], [_skill.getChanceSmash(), head],
                [_skill.getChanceDisembowel(), !head]]) {
            if (x[0] >= 100) return 1.0;
            if (x[1]) no *= 1 - ::Math.minf(1.0, x[0] * _p.FatalityChanceMult / 100.0);
        }
        return 1 - no;
    },
    // Of being struck down by a blow, and of that with no fatality
    function chance(_skill, _info, _target) {
        local lives = _target.getSkills().getSkillByID("perk.nine_lives");
        if (lives != null && !lives.isSpent()) return [0.0, 0.0];
        local hit = ::Math.max(0, ::Math.min(100, _info.ChanceToHit)) / 100.0;
        local reroll = _target.getCurrentProperties().RerollDefenseChance / 100.0;
        hit *= 1 - reroll + reroll * hit;
        if (hit == 0) return [0.0, 0.0];
        local p = _info.PropertiesForUse, head = p.getHitchance(::Const.BodyPart.Head) / 100.0;
        head = ::Math.maxf(0.0, ::Math.minf(1.0, head));
        local ret = [0.0, 0.0];
        foreach (x in [[::Const.BodyPart.Head, head], [::Const.BodyPart.Body, 1 - head]]) {
            local down = hit * x[1] * this.kills(_skill, _info, _target, x[0]);
            ret[0] += down;
            ret[1] += down * (1 - this.fatality(_skill, p, x[0]));
        }
        return ret;
    },
    // The share of damage rolls which kill, by a grid of them: hitpoints and armor have their own
    function kills(_skill, _info, _target, _part) {
        local p = _info.PropertiesForUse, user = _info.User, n = this.Steps, killed = 0;
        local far = user.getTile().getDistanceTo(_target.getTile())
            * p.DamageAdditionalWithEachTile;
        local mult = p.DamageTotalMult
            * (_skill.isRanged() ? p.RangedDamageMult : p.MeleeDamageMult);
        local rolls = [];
        for (local i = 0; i < n; i++)
            rolls.push(p.DamageRegularMin
                + (p.DamageRegularMax - p.DamageRegularMin) * (i + 0.5) / n);
        local info = clone ::Const.Tactical.HitInfo;
        info.MV_PropertiesForUse = p;
        info.MV_PropertiesForDefense = _info.PropertiesForDefense;
        info.DamageRegular = rolls[n / 2] * p.DamageRegularMult * mult;
        info.DamageArmor = rolls[n / 2] * p.DamageArmorMult * mult;
        info.DamageDirect = _skill.MV_getDamageDirect(p, _target);
        info.DamageMinimum = p.DamageMinimum;
        info.BodyPart = _part;
        info.BodyDamageMult = p.DamageAgainstMult[_part];
        local defence = _target.getSkills().buildPropertiesForBeingHit(user, _skill, info);
        if (_target.getCurrentProperties().IsImmuneToCriticals
            || _target.getCurrentProperties().IsImmuneToHeadshots) info.BodyDamageMult = 1.0;
        info.MV_PropertiesForBeingHit = defence;
        foreach (regular in rolls) foreach (armor in rolls) {
            local x = clone info;
            x.DamageRegular = (regular * p.DamageRegularMult + far) * mult;
            x.DamageArmor = (armor * p.DamageArmorMult + far) * mult;
            _target.MV_calcArmorDamageReceived(_skill, x);
            local damage = _target.MV_calcHitpointsDamageReceived(_skill, x);
            if (damage >= _target.getHitpoints()) killed++;
        }
        return killed / (n * n).tofloat();
    },
    // [hitpoints and armor ours lost, the dead all of it; fresh injuries of the living, days these
    // heal on the average]
    function cost() {
        local ret = [0, 0, 0, 0];
        foreach (m in this.Men) {
            local lives = m.b != null && m.b.isAlive();
            ret[0] += m.hp - (lives ? ::Math.min(m.hp, m.b.getHitpoints()) : 0);
            ret[1] += m.armor - (lives ? ::Math.min(m.armor, this.armor(m.b)) : 0);
            if (!lives) continue;
            foreach (s in m.b.getSkills().query(::Const.SkillType.TemporaryInjury)) {
                ret[2]++;
                ret[3] += (s.m.HealingTimeMin + s.m.HealingTimeMax) / 2.0;
            }
        }
        ret[3] = ::Math.round(ret[3]);
        return ret;
    }
};
