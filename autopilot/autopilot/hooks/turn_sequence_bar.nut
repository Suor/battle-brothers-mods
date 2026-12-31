local mod = ::Hooks.getMod("mod_autopilot_new");
local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;

local function handToAI(e) {
    if (::std.Util.isKindOf(e, "player")) e.enableAIControl();
    else {
        e.m.autopilot_PlayerAgent <- e.getAIAgent();
        e.setAIAgent(e.m.autopilot_OwnAgent);
    }
    // For next line from Adam: seems to cause intermittent crashes...
    // But works fine for me so far.
    e.getAIAgent().onTurnStarted();
}

mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar",
        function (q) {
    q.m.CancelPending <- false;
    if (!q.m.contains("IsWaitingRound")) q.m.IsWaitingRound <- false; // Reforged fix
    q.m.IsOnAI <- false;

    q.isHumanControlled <- function (_entity = null) {
        if (_entity == null) _entity = getActiveEntity();
        return _entity != null && _entity.isPlayerControlled()
            && (_entity.getAIAgent() == null
                || _entity.getAIAgent().getID() == ::Const.AI.Agent.ID.Player);
    }
    // Q: call it shouldAuto()?
    q.canAuto <- function (_entity = null) {
        if (_entity == null) _entity = getActiveEntity();
        // Other player-controlled actors (summons, charmed foes) bring their own AI
        return this.isHumanControlled(_entity)
            && (::std.Util.isKindOf(_entity, "player") || "autopilot_OwnAgent" in _entity.m)
            && (!("_isIgnored" in _entity.m) || !_entity.m._isIgnored)
            && (::Autopilot.conf("player") || !_entity.getSkills().hasSkill("trait.player"));
    }

    q.initNextRound = @(__original) function () {
        __original();
        if (this.m.AllEntities.len() > 0) {
            this.m.IsWaitingRound = false;
            this.m.JSHandle.call("setWaitTurnAllButtonVisible", true);
        }
    }

    q.onWaitTurnAllButtonPressed <- function () {
        if(this.m.IsSkippingRound || this.m.IsWaitingRound || !isHumanControlled()) return;

        this.Tactical.State.showDialogPopup("Wait",
            "Have all your characters wait until the second phase?", function ()
        {
            this.m.IsWaitingRound = true;
            this.m.JSHandle.call("setWaitTurnAllButtonVisible", false);
            this.initNextTurnBecauseOfWait();
        }.bindenv(this), null);
    }

    q.onShieldWallButtonPressed <- function () {
        if(this.m.IsSkippingRound || !isHumanControlled()) return;

        this.Tactical.State.showDialogPopup("Shield Wall",
            "Have all your characters shieldwall this turn if they can?", function ()
        {
            foreach (e in this.m.CurrentEntities) {
                if (e.isPlayerControlled() && !e.m.IsTurnDone) e.addAutoSkill("actives.shieldwall");
            }
            this.getActiveEntity().processAutoSkills();
        }.bindenv(this), null);
    }

    q.onIgnoreButtonPressed <- function () {
        if(this.m.IsSkippingRound || !isHumanControlled()) return;
        this.getActiveEntity().m._isIgnored <- true;
        this.initNextTurn();
    }

    q.hasAutoActions <- function () {
        return m.IsOnAI || m.IsSkippingRound || m.IsWaitingRound
            || ::std.Array.any(m.AllEntities, @(e) ::Autopilot.isUnderAIControl(e)
                || ::Autopilot.isOnOwnAI(e)
                || "_isIgnored" in e.m && e.m._isIgnored
                || "autoSkills" in e.m && e.m.autoSkills.len() > 0);
    }

    q.onCancelButtonPressed <- function () {
        if (m.IsLocked || !isHumanControlled()) m.CancelPending = true;
        else cancelAutoActions();
    }

    q.cancelAutoActions <- function (cancelIgnorance = true) {
        foreach (e in m.AllEntities) {
            if (e.isPlayerControlled() || ::Autopilot.isUnderAIControl(e)) {
                if (cancelIgnorance) e.m._isIgnored <- false;
                e.clearAutoSkills();
                e.setSkipTurn(false);
                // Reforged: clear IsWaitingTurn so its isTurnDone() override stops
                // forcing the bro to wait. Gating in case Reforged is not installed.
                if (::std.Util.isIn("IsWaitingTurn", e.m)) e.m.IsWaitingTurn = false;
                if (::std.Util.isKindOf(e, "player")) e.cancelAIControl();
                else if (::Autopilot.isOnOwnAI(e)) {
                    e.setAIAgent(e.m.autopilot_PlayerAgent);
                    delete e.m.autopilot_PlayerAgent;
                }
            }
        }

        ::Autopilot.cancelOrder();
        m.IsOnAI = false;
        m.IsSkippingRound = false;
        m.IsWaitingRound = false;
        m.JSHandle.call("setEndTurnAllButtonVisible", true);
        m.JSHandle.call("setWaitTurnAllButtonVisible", true);
        m.CancelPending = false;
    }

    q.onAIButtonPressed <- function () {
        if (m.IsSkippingRound || !canAuto()) {return;}

        local ts = Tactical.State, dialogs = [::DialogScreen, ts.m.TacticalDialogScreen];
        local willShow = dialogs.filter(@(_, d) d.isVisible() || d.isAnimating()).len() == 0;
        ts.showDialogPopup("AI Control", "Hand over to the AI?", function ()
        {
            cancelAutoActions(false); // reset changes we may have made (except ignoring bros)
            Tactical.State.cancelCurrentAction(); // a skill left selected would stay armed under AI
            m.IsOnAI = true;
            m.JSHandle.call("showStatsPanel", false);
            foreach(e in m.AllEntities) {
                if (canAuto(e)) handToAI(e);
            }
        }.bindenv(this), null);
        if (willShow) m.JSHandle.call("showAIOneButton", {all = _("All"), one = _("This one")});
    }

    q.onAIOneButtonPressed <- function () {
        ::DialogScreen.hide();
        local e = getActiveEntity();
        if (!canAuto(e)) return;
        Tactical.State.cancelCurrentAction();
        handToAI(e);
    }

    // The cancel needs to be here to prevent auto skills, those are called indirectly from here
    q.onEntityEntersFirstSlot = @(__original) function (_entityId) {
        if (m.CancelPending) cancelAutoActions();
        if (m.IsOnAI) {
            // A companion let out while on AI
            local entry = findEntityByID(m.CurrentEntities, _entityId);
            if (entry && "autopilot_OwnAgent" in entry.entity.m && canAuto(entry.entity))
                handToAI(entry.entity);
        }
        return __original(_entityId)
    }

    q.onEntityEnteredFirstSlotFully = @(__original) function (_entityId) {
        __original(_entityId);

        local entity = this.findEntityByID(this.m.CurrentEntities, _entityId);
        if (entity) {
            local e = entity.entity;
            if (e.isPlayerControlled()) {
                // NOTE: this works unless you just changed settings, not really needed though.
                // m.JSHandle.call("setAIButtonVisible", canAuto(e));
                if ("_isIgnored" in e.m && e.m._isIgnored) initNextTurn();
                else if (m.IsWaitingRound) entityWaitTurn(e);
            }
        }
    }

    // A stale entry can linger in CurrentEntities after its actor leaves the map; clicking that
    // portrait would feed a tileless/dead entity to the camera natives and crash the engine.
    q.onEntityClicked = @(__original) function (_entityId) {
        local entry = this.findEntityByID(this.m.CurrentEntities, _entityId);
        if (entry != null && !::std.Actor.isValidTarget(entry.entity)) {
            ::logInfo("autopilot: onEntityClicked ignored, invalid entity: " + entry.entity.getName());
            return;
        }
        return __original(_entityId);
    }

    q.convertEntityToUIData = @(__original) function (_entity, isLastEntity = false) {
        local ret = __original(_entity);
        // Either auto controlled player or non-player entity
        local isPlayer = _entity.isPlayerControlled();
        local onAuto = !m.CancelPending && (
            m.IsSkippingRound || m.IsWaitingRound && !_entity.isWaitActionSpent()
            || ("_isIgnored" in _entity.m && _entity.m._isIgnored)
            || !isHumanControlled(_entity));
        ret.isEnemy = !isPlayer || isPlayer && onAuto || Tactical.State.isAutoRetreat()
        return ret;
    }

    q.convertEntitySkillsToUIData = @(__original) function (_entity) {
        local ret = __original(_entity);
        if (!::Autopilot.quickSwitch || ret == null || !("querySwitchableItems" in _entity))
            return ret;

        foreach (item in _entity.querySwitchableItems())
            ret.push({
                id = item.getInstanceID()
                imagePath = "ui/items/" + item.getIcon()
                isUsable = true
                isAffordable = true // already filetered to be affordable
            });
        return ret;
    }
})
