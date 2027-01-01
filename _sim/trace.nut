// Writes down a battle: who is where as turns start and end, waits, skills with what they aim at.
// It only looks: a traced battle goes as the same one untraced. So it never asks for a chance to
// hit, some perks note that they were asked
::Sim.Trace <- {
    line = @(_cells) ::logInfo("TRACE|" + ::Tales.join("|", _cells) + "|END"),
    New = {},  // those who came in the midst of a battle and aren't written down yet
    function write(_what, _e, _more = "") {
        this.meet(_e);
        this.line([_what, ::Time.getRound(), _e.getID(), this.at(_e.getTile()),
            this.look(_e), _more]);
    },
    // Column, row in the offset grid and the height
    function at(_tile) {
        local p = _tile.SquareCoords;
        return p.X + "," + p.Y + "," + _tile.Level;
    },
    // How far the nearest foe is, how many are next to him; hitpoints, armor in %, action points
    function look(_e) {
        local near = 99, beside = 0, my = _e.getTile(), P = ::Const.BodyPart;
        foreach (all in ::Tactical.Entities.getAllInstances()) foreach (e in all) {
            if (!e.isAlive() || !e.isPlacedOnMap() || e.isNonCombatant() || e.isAlliedWith(_e))
                continue;
            local d = my.getDistanceTo(e.getTile());
            if (d < near) near = d;
            if (d == 1) beside++;
        }
        local max = _e.getArmorMax(P.Head) + _e.getArmorMax(P.Body);
        local armor = _e.getArmor(P.Head) + _e.getArmor(P.Body);
        return ::Tales.join(",", [near, beside, ::Math.round(100 * _e.getHitpointsPct()),
            max > 0 ? ::Math.round(100.0 * armor / max) : 0, _e.getActionPoints()]);
    },
    function skill(_s, _tile, _target) {
        local e = _s.getContainer().getActor();
        if (!e.isPlacedOnMap()) return;
        local more = [_s.ClassName, _tile == null ? "-" : this.at(_tile)];
        if (_target != null && _s.isAttack() && !_target.isAlliedWith(e)) {
            // Foes of the target next to it, him who hits too if he is there
            more.extend([_target.getID(), _s.m.IsRanged ? "ranged" : "melee",
                split(this.look(_target), ",")[1]]);
        }
        this.write("skill", e, ::Tales.join(";", more));
    },
    // Whether his side defends, as he has seen it this turn
    function holds(_e) {
        local agent = _e.getAIAgent();
        return agent != null && agent.getStrategy() != null && agent.getStrategy().isDefending();
    },
    function wrap(_e) {
        local T = this, container = _e.getSkills();
        foreach (name in ["onTurnStart", "onTurnEnd"]) {
            local what = name == "onTurnStart" ? "start" : "end", orig = _e[name];
            _e[name] <- function () {
                if (what == "end" && this.isAlive() && this.isPlacedOnMap())
                    T.write(what, this, T.holds(this) ? "holds" : "");
                local ret = orig.call(this);
                if (what == "start" && this.isAlive() && this.isPlacedOnMap()) T.write(what, this);
                return ret;
            };
        }
        local wait = _e.wait;
        _e.wait <- function () {
            T.write("wait", this);
            return wait.call(this);
        };
        local attacked = _e.onAttacked;
        _e.onAttacked <- function (_attacker) {
            T.meet(this);
            for (local i = 2, s; i < 9 && (s = ::getstackinfos(i)) != null; i++) {
                if (!("attackInfo" in s.locals)) continue;
                T.write("roll", _attacker, ::Tales.join(";", [s.locals["this"].ClassName,
                    this.getID(), s.locals.attackInfo.ChanceToHit]));
                break;
            }
            return attacked.call(this, _attacker);
        };
        local hurt = _e.onDamageReceived;
        _e.onDamageReceived <- function (_attacker, _skill, _hitInfo) {
            T.meet(this);
            local P = ::Const.BodyPart, at = this.isPlacedOnMap() ? T.at(this.getTile()) : "";
            local armor = @(_e) _e.getArmor(P.Head) + _e.getArmor(P.Body);
            local hp = this.getHitpoints(), had = armor(this);
            local ret = hurt.call(this, _attacker, _skill, _hitInfo);
            local by = _attacker == null ? "-" : _attacker.getID();
            T.line(["hurt", ::Time.getRound(), this.getID(), at, "", ::Tales.join(";", [
                by, _skill == null ? "-" : _skill.ClassName,
                hp - ::Math.max(0, this.getHitpoints()), had - armor(this)])]);
            return ret;
        };
        local check = _e.checkMorale, causes = ["onDamageReceived", "onOtherActorDeath",
            "onOtherActorFleeing", "onTurnStart", "onMovementFinish", "onNewTurn", "onUse",
            "onCombatStarted"];
        _e.checkMorale <- function (_change, _difficulty, _type = 0, _icon = "", _noLine = false) {
            T.meet(this);
            // A check may be set off by another one, the innermost cause is his own
            local cause = "?";
            for (local i = 2, s; i < 12 && (s = ::getstackinfos(i)) != null; i++) {
                if (causes.find(s.func) == null) continue;
                cause = s.func;
                break;
            }
            local before = this.getMoraleState(), my = this.getTile(), friends = 0, foes = 0;
            for (local i = 0; i < 6; i++) {
                if (!my.hasNextTile(i) || !my.getNextTile(i).IsOccupiedByActor) continue;
                local a = my.getNextTile(i).getEntity();
                if (a.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
                if (a.isAlliedWith(this)) friends++;
                else foes++;
            }
            local look = T.look(this), at = T.at(my), bravery = this.getBravery();
            local ret = check.call(this, _change, _difficulty, _type, _icon, _noLine);
            if (_change != 0 && this.isAlive())
                T.line(["morale", ::Time.getRound(), this.getID(), at, look, ::Tales.join(";",
                    [cause, _change, before, this.getMoraleState(), ::Math.round(_difficulty),
                    bravery, friends, foes, _type])]);
            return ret;
        };
        local morale = _e.setMoraleState, die = _e.onDeath;
        _e.setMoraleState <- function (_m) {
            local flees = @(_e) _e.getMoraleState() == ::Const.MoraleState.Fleeing;
            local before = flees(this), ret = morale.call(this, _m), now = flees(this);
            if (now != before && this.isPlacedOnMap()) T.write(now ? "flee" : "rally", this);
            return ret;
        };
        _e.onDeath <- function (_killer, _skill, _tile, _fatality) {
            T.meet(this);
            local by = _killer == null ? "-" : _killer.getID();
            T.line(["death", ::Time.getRound(), this.getID(), _tile == null ? "-" : T.at(_tile), "",
                by + ";" + (_skill == null ? "-" : _skill.ClassName)]);
            return die.call(this, _killer, _skill, _tile, _fatality);
        };
        local before = container.onBeforeAnySkillExecuted;
        container.onBeforeAnySkillExecuted <- function (_skill, _tile, _target, _forFree) {
            T.skill(_skill, _tile, _target);
            return before.call(this, _skill, _tile, _target, _forFree);
        };
    },
    // Foes within the skill's range and what is in its way for each of them
    function reach(_e, _id) {
        local skill = _e.getSkills().getSkillByID(_id), my = _e.getTile(), ret = [];
        if (skill == null) return ret;
        foreach (all in ::Tactical.Entities.getAllInstances()) foreach (o in all) {
            if (!o.isAlive() || !o.isPlacedOnMap() || o.isAlliedWith(_e)) continue;
            local tile = o.getTile(), p = o.getCurrentProperties();
            if (my.getDistanceTo(tile) > skill.getMaxRange()) continue;
            ret.push(o.getID() + ":" + (!tile.IsVisibleForEntity ? "unseen"
                : p.IsImmuneToKnockBackAndGrab ? "immune" : p.IsRooted ? "rooted"
                : skill.getPulledToTile(my, tile) == null ? "no tile"
                : !skill.isUsable() || !skill.isAffordable() ? "no AP"
                : skill.isUsableOn(tile) ? "may" : "other"));
        }
        return ret;
    },
    // What a beast of ours weighs each time it picks: scores, then skills it may use now, how many
    // foes each may be used on
    function think(_e) {
        if (_e.ClassName.find("companions_") != 0) return;
        local T = this, agent = _e.getAIAgent(), pick = agent.pickBehavior;
        agent.pickBehavior <- function () {
            local e = this.getActor(), scores = [], can = [];
            foreach (b in this.m.SortedBehaviors)
                if (b.getScore() > 0) scores.push(b.getName() + "=" + ::Math.round(b.getScore()));
            foreach (s in e.getSkills().queryActives()) {
                local n = 0;
                foreach (all in ::Tactical.Entities.getAllInstances()) foreach (o in all)
                    if (o.isAlive() && o.isPlacedOnMap() && !o.isAlliedWith(e) && s.isUsable()
                        && s.isAffordable() && s.isUsableOn(o.getTile())) n++;
                can.push(s.ClassName + "=" + n);
            }
            T.write("think", e, ::Tales.join(";", [::Tales.join(",", scores),
                ::Tales.join(",", can), ::Math.round(100 * e.getFatiguePct()),
                ::Tales.join(",", T.reach(e, "actives.serpent_hook"))]));
            return pick.call(this);
        };
    },
    function man(_e) {
        local items = _e.getItems(), held = function (_slot) {
            local i = items.getItemAtSlot(::Const.ItemSlot[_slot]);
            return i == null || i == -1 ? "-" : i.ClassName;
        };
        local side = _e.getFaction() == ::Const.Faction.Player ? "ours"
            : _e.isAlliedWithPlayer() ? "ally" : "foe";
        this.write("man", _e, ::Tales.join(";", [side, _e.ClassName, _e.getName(),
            held("Mainhand"), held("Offhand")]));
    },
    // As one is added he has neither a tile nor his items yet
    function meet(_e) {
        if (!(_e.getID() in this.New) || !_e.isPlacedOnMap()) return;
        delete this.New[_e.getID()];
        this.man(_e);
    },
    function begin(_b) {
        this.line(["battle", _b.id, _b.rep, _b.party, _b.res, _b.land, _b.level,
            ::Tactical.State.getStrategicProperties().IsPlayerInitiated ? "ours" : "theirs"]);
        local T = this, entities = ::Tactical.Entities.get(), add = entities.addInstance;
        local known = {};
        this.New = {};
        foreach (all in entities.getAllInstances()) foreach (e in all) {
            if (!e.isAlive() || e.isNonCombatant()) continue;
            known[e.getID()] <- true;
            this.man(e);
            this.wrap(e);
        }
        entities.addInstance <- function (_actor) {
            add.call(this, _actor);
            local id = _actor.getID();
            // One who changes sides is added again
            if (id in known || _actor.isNonCombatant()) return;
            known[id] <- true;
            T.New[id] <- true;
            T.wrap(_actor);
            T.think(_actor);
        };
    }
};
