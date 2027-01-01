// Did ours do what their AI meant: how many intentions of a kind, how many done, why not. An
// intention is taken from the behavior picked, those only weighed don't count.
// It only looks: draws no random numbers, asks for no hit chances and no paths
::Sim.Intent <- {
    Told = null,  // kind = [meant, done, {why not = times}]
    Men = null,  // id = what is known of him
    Order = null,  // {met, later}: the round the lines met, whether places were looked at again
    Walks = {
        ["Engage.Melee"] = "strike", ["AP.MoveEngage"] = "strike", ["AP.StepNHit"] = "strike",
        ["Engage.Ranged"] = "shoot", ["AP.ThrowSpot"] = "shoot",
        ["AP.PlaySong"] = "play", ["KeepSafe"] = "safe"
    },
    function begin() {
        this.Told = {};
        this.Men = {};
        this.Order = {met = null, later = false};
        foreach (e in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
            if (e.isAlive() && !e.isNonCombatant()) this.watch(e);
    },
    function tell(_kind, _done, _why = null) {
        if (!(_kind in this.Told)) this.Told[_kind] <- [0, 0, {}];
        local told = this.Told[_kind];
        told[0]++;
        if (_done) told[1]++;
        else if (_why != null)
            told[2][_why] <- _why in told[2] ? told[2][_why] + 1 : 1;
    },
    function close(_e, _what, _done, _why = null) {
        this.tell(_what.kind, _done, _why);
        if ("Trace" in ::Sim) ::Sim.Trace.line(["meant", ::Time.getRound(), _e.getID(),
            ::Sim.Trace.at(_e.getTile()), "", ::Tales.join(";",
                [_what.kind, _done ? "done" : _why, _what.round, "way" in _what
                    ? ::Tales.join(" ", _what.way.map(@(t) ::Sim.Trace.at(t))) : ""])]);
    },
    function foes(_e) {
        local ret = [];
        foreach (all in ::Tactical.Entities.getAllInstances()) foreach (f in all)
            if (f.isAlive() && f.isPlacedOnMap() && !f.isNonCombatant() && !f.isAlliedWith(_e))
                ret.push(f);
        return ret;
    },
    function near(_tile, _foes) {
        local ret = 99;
        foreach (f in _foes) ret = ::Math.min(ret, _tile.getDistanceTo(f.getTile()));
        return ret;
    },
    // Can he reach a foe or be reached from where they stand
    function touches(_e, _foes) {
        foreach (f in _foes) if (_e.getTile().getDistanceTo(f.getTile())
            <= ::Math.max(_e.getIdealRange(), f.getIdealRange())) return true;
        return false;
    },
    function attacks(_e) {
        local all = _e.getSkills().query(::Const.SkillType.Active);
        return all.filter(@(_, s) s.isAttack() && s.isTargeted() && s.isUsable());
    },
    function reaches(_s, _tile, _foes) {
        foreach (f in _foes) {
            local to = f.getTile(), d = _tile.getDistanceTo(to);
            if (d >= _s.getMinRange() && d <= _s.getMaxRange()
                && ::Math.abs(to.Level - _tile.Level) <= _s.getMaxLevelDifference()
                && (d == 1 || to.IsVisibleForEntity)) return true;
        }
        return false;
    },
    flees = @(_e) _e.getMoraleState() == ::Const.MoraleState.Fleeing,

    // ---- the man

    function watch(_e) {
        local I = this, id = _e.getID(), man = this.Men[id] <- {
            at = _e.getTile(), first = _e.getTile(), turn = 0, acts = false, moved = false,
            last = null,  // his last walk with nothing done since
            open = [], deeds = 0, touch = false, got = null,
            by = null};  // what was picked last
        local start = _e.onTurnStart, end = _e.onTurnEnd, wait = _e.wait, die = _e.onDeath;
        local attacked = _e.onAttacked, set = _e.setAIAgent, container = _e.getSkills();
        local before = container.onBeforeAnySkillExecuted;
        _e.onTurnStart <- function () {
            if (this.isAlive() && this.isPlacedOnMap()) I.starts(this, man);
            return start.call(this);
        };
        _e.onTurnEnd <- function () {
            if (this.isAlive() && this.isPlacedOnMap() && man.acts) I.ends(this, man);
            return end.call(this);
        };
        _e.wait <- function () {
            I.settle(this, man);
            I.open(this, man, "wait");
            return wait.call(this);
        };
        _e.onAttacked <- function (_attacker) {
            if (man.got == null && _attacker != null && _attacker.isPlacedOnMap())
                man.got = _attacker.getTile().getDistanceTo(this.getTile()) > 2 ? "shot" : "struck";
            return attacked.call(this, _attacker);
        };
        _e.onDeath <- function (_killer, _skill, _tile, _fatality) {
            if (this.isPlacedOnMap()) foreach (w in man.open) I.close(this, w, w.kind == "wait",
                w.kind == "safe" && man.got != null ? man.got : "fell");
            man.open = [];
            delete I.Men[id];
            return die.call(this, _killer, _skill, _tile, _fatality);
        };
        _e.setAIAgent <- function (_agent) {
            local ret = set.call(this, _agent);
            I.listen(this, man);
            return ret;
        };
        container.onBeforeAnySkillExecuted <- function (_skill, _tile, _target, _forFree) {
            if (man.acts) I.acts(_e, man, _skill);
            return before.call(this, _skill, _tile, _target, _forFree);
        };
        this.listen(_e, man);
    },
    function listen(_e, _man) {
        local I = this, agent = _e.getAIAgent();
        if (agent == null || "SimHeard" in agent.m) return;
        agent.m.SimHeard <- true;
        local pick = agent.pickBehavior;
        agent.pickBehavior <- function () {
            local b = pick.call(this);
            if (b != null && _e.isAlive() && _e.isPlacedOnMap()) I.picked(_e, _man, b);
            return b;
        };
    },
    function starts(_e, _man) {
        // Others moved him
        if (_man.at.ID != _e.getTile().ID) _man.last = null;
        _man.at = _e.getTile();
        foreach (w in _man.open) if (w.kind == "safe")
            this.close(_e, w, _man.got == null, _man.got);
        _man.open = _man.open.filter(@(_, w) w.kind != "safe");
        _man.turn++;
        _man.acts = true;
        _man.deeds = 0;
        _man.got = null;
        this.lines(_e, _man);
    },
    // A walk ended since he was seen last. A skill may have moved him, that's no walk
    function settle(_e, _man) {
        local from = _man.at, to = _e.getTile(), skill = _man.moved;
        _man.at = to;
        _man.moved = false;
        if (from.ID == to.ID || this.flees(_e)) return;
        if (skill) {
            _man.last = null;
            return;
        }
        local foes = this.foes(_e), last = _man.last;
        local now = {from = from, turn = _man.turn, round = ::Time.getRound(), by = _man.by,
            nearer = this.near(from, foes) - this.near(to, foes)};
        _man.last = now;
        if (last == null || last.turn < _man.turn - 1) return;
        // One behavior may go round something, two undo each other's
        if (to.ID != last.from.ID
            && !(last.nearer > 0 && now.nearer < 0 && last.by != now.by)) return;
        // The one there and back is told once
        _man.last = null;
        this.close(_e, {kind = last.turn == _man.turn ? "back" : "back later", round = last.round,
            way = [last.from, from, to]}, false, last.by + " then " + now.by);
    },
    function picked(_e, _man, _b) {
        this.settle(_e, _man);
        local name = _man.by = _b.getName();
        local kind = ::std.Table.get(this.Walks, name), m = _b.m;
        local to = "TargetTile" in m ? m.TargetTile : null;
        if (kind == null || to == null
            || "IsWaitingBeforeMove" in m && m.IsWaitingBeforeMove) return;
        local range = kind == "strike" && "TargetDistance" in m ? m.TargetDistance : 0;
        if (_e.getTile().getDistanceTo(to) <= range) return;
        foreach (w in _man.open) if (w.by != name && w.took == null && w.kind != "wait")
            w.took = name;
        this.open(_e, _man, kind == "strike" ? this.strikeOrNearer(_e, to, range) : kind);
    },
    // Over a turn away, or to where there is nobody to strike
    function strikeOrNearer(_e, _to, _range) {
        local steps = _e.getTile().getDistanceTo(_to) - _range, cost = 99;
        foreach (s in this.attacks(_e)) cost = ::Math.min(cost, s.getActionPointCost());
        return steps * 2 + cost <= _e.getActionPoints() + _e.getActionPointsMax()
            && this.near(_to, this.foes(_e)) <= _e.getIdealRange() + _range ? "strike" : "nearer";
    },
    function open(_e, _man, _kind) {
        if (::std.Array.any(_man.open, @(w) w.kind == _kind)) return;
        if (_kind == "safe") _man.got = null;
        _man.open.push({kind = _kind, turn = _man.turn, round = ::Time.getRound(), took = null,
            by = _man.by, near = this.near(_e.getTile(), this.foes(_e))});
    },
    function acts(_e, _man, _skill) {
        this.settle(_e, _man);
        _man.moved = true;
        _man.last = null;
        _man.deeds++;
        local hits = _skill.isAttack(), rest = [];
        foreach (w in _man.open) {
            if (hits ? w.kind != "play" && w.kind != "safe" : w.kind == "play")
                this.close(_e, w, true);
            else rest.push(w);
        }
        _man.open = rest;
    },
    function ends(_e, _man) {
        this.settle(_e, _man);
        _man.acts = false;
        local foes = this.foes(_e), flees = this.flees(_e), rest = [];
        foreach (w in _man.open) {
            if (w.kind == "safe") rest.push(w);
            else if (w.kind == "wait" && this.touches(_e, foes)
                || w.kind == "nearer" && this.near(_e.getTile(), foes) < w.near)
                this.close(_e, w, true);
            else if (w.turn == _man.turn) rest.push(w);
            else this.close(_e, w, false, this.why(_e, w, foes));
        }
        _man.open = rest;
        if (!flees && foes.len() > 0) {
            this.tell("turns", true);
            if (_man.deeds == 0 && !_e.getCurrentProperties().IsStunned)
                foreach (s in this.attacks(_e))
                    if (s.isAffordable() && this.reaches(s, _e.getTile(), foes)) {
                        this.tell(s.isRanged() ? "no shot" : "no blow", false);
                        break;
                    }
        }
        this.lines(_e, _man);
    },
    function why(_e, _what, _foes) {
        if (this.flees(_e)) return "fled";
        if (_e.getCurrentProperties().IsStunned) return "stunned";
        if (_what.took != null) return "took " + _what.took;
        if (_what.kind == "wait") return "nobody came";
        if (_what.kind == "play") return "didn't";
        local here = this.attacks(_e).filter((@(_, s) this.reaches(s, _e.getTile(), _foes))
            .bindenv(this));
        if (here.len() > 0) {
            if (::std.Array.any(here, @(s) s.isAffordable())) return "didn't";
            return ::std.Array.any(here, @(s) s.getActionPointCost() <= _e.getActionPoints())
                ? "tired" : "no AP";
        }
        return this.near(_e.getTile(), _foes) == 1 ? "held" : "not there";
    },

    // ---- the order of the company

    // The lines meet as half of the front has a foe beside. An order to go to places is over as
    // the first man is engaged
    function meets(_order) {
        if (_order != null && !_order.stays && _order.met != null) return true;
        local front = 0, touch = 0;
        foreach (e in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)) {
            if (!(e.getID() in this.Men) || e.getIdealRange() > 1) continue;
            front++;
            if (this.Men[e.getID()].touch) touch++;
        }
        return front > 0 && touch * 2 >= front;
    },
    function lines(_e, _man) {
        _man.touch = this.near(_e.getTile(), this.foes(_e)) == 1;
        local O = this.Order, round = ::Time.getRound();
        if (O.met != null && (O.later || round < O.met + 2)) return;
        local order = ::std.Table.get(::Tactical.State.m, "autopilot_Order");
        if (order != null && order.places == null) order = null;
        if (O.met == null) {
            if (!this.meets(order)) return;
            O.met = round;
        } else O.later = true;
        if (order == null) return;
        // Off after the first is engaged is as meant, before that it has ended by itself
        if (!O.later) this.tell("order", order.active || order.met != null,
            "off" in order && order.off != null ? order.off : "?");
        // One that held till the first touch is told even if over by now, else only the best are
        if (!order.active && (O.later || order.met == null)) return;
        foreach (e in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)) {
            local id = e.getID();
            if (!(id in this.Men) || !(id in order.places) || !e.isPlacedOnMap()) continue;
            local off = order.places[id].getDistanceTo(e.getTile()), man = this.Men[id];
            // Who left by the order's own rule did as told
            local left = "left" in order && id in order.left;
            this.tell(O.later ? "place later" : "place", left || off <= 1,
                e.getTile().ID == man.first.ID ? "never went" : "went by " + man.by);
            if (!O.later) this.tell("on tile", left || off == 0);
        }
    },

    // kind:meant:done:why=times,...;...
    function row() {
        local ret = [];
        foreach (kind, t in this.Told) {
            local why = [];
            foreach (w, n in t[2]) why.push(w + "=" + n);
            ret.push(::Tales.join(":", [kind, t[0], t[1], ::Tales.join(",", why)]));
        }
        ret.sort();
        return ::Tales.join(";", ret);
    }
};
