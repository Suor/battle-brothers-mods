local mod = ::Hooks.getMod("mod_autopilot_new");

// The character screen's equip ends with building a bro's UI data (perk points), other actors lack it;
// checked here, since Legends 20's own swapToItem may replace ours
mod.hook("scripts/ui/global/data_helper", function (q) {
    q.convertStashAndEntityToUIData = @(__original)
        function (_entity = null, _activeEntity = null, _withoutStash = false, _filter = 0) {
            if (_entity != null && !::std.Util.isKindOf(_entity, "player")) return null;
            return __original(_entity, _activeEntity, _withoutStash, _filter);
        }
});

mod.hook("scripts/states/tactical_state", function (q) {
    q.m.autopilot_IsInputLocked <- false;
    // Frames, so that an error inside can't leave them set
    q.m.autopilot_TurnEndingFrame <- -1;
    q.m.autopilot_UpdatingFrame <- -1;
    // {round, tiles = foes' tiles by ID, stay = none of them came closer since the round before}
    q.m.autopilot_FoesSeen <- null;
    q.m.autopilot_HeldSince <- null;

    // Reforged takes V for its hit chances, it gets the key only when we have nothing to cancel
    q.onKeyInput = @(__original) function (key) {
        local ours = key.getKey() == 32 && !isInLoadingScreen()
            && Tactical.TurnSequenceBar.hasAutoActions();
        return ours ? helper_handleContextualKeyInput(key) : __original(key);
    }

    q.helper_handleContextualKeyInput = @(__original) function (key) {
        if (helper_handleDeveloperKeyInput(key)) return true;

        // V. allow cancel during enemy's turn
        if (key.getKey() == 32 && key.getState() == 0 && key.getModifier() != 1 &&
              !isInLoadingScreen() && !isBattleEnded()) {
            Tactical.TurnSequenceBar.onCancelButtonPressed();
            return true;
        }

        // Q is ours on release, so holding it doesn't pan the camera as vanilla does
        if (key.getKey() == 27 && key.getState() == 1 && key.getModifier() != 1 && !isInCharacterScreen())
            return true;

        local result = __original(key);
        if (!result && key.getState() == 0 && key.getModifier() != 1 && !isInCharacterScreen()) {
            if (key.getKey() == 18) { // H
                Tactical.TurnSequenceBar.onWaitTurnAllButtonPressed();
                return true;
            }
            else if (key.getKey() == 24) { // N
                Tactical.TurnSequenceBar.onShieldWallButtonPressed();
                return true;
            }
            else if (key.getKey() == 27) { // Q
                Tactical.TurnSequenceBar.onAIButtonPressed();
                return true;
            }
            else if (key.getKey() == 34) { // X
                Tactical.TurnSequenceBar.onIgnoreButtonPressed();
                return true;
            }
        }

        return result;
    }

    q.swapToItem <- function (entity, item) {
        if (m.CurrentActionState != null) {
            Tooltip.reload();
            Tactical.TurnSequenceBar.deselectActiveSkill();
            Tactical.getHighlighter().clear();
            m.CurrentActionState = null;
            m.SelectedSkillID = null;
            updateCursorAndTooltip();
        }

        m.CharacterScreen.onEquipBagItem([entity.getID(), item.getInstanceID()]);
    }

    q.turnsequencebar_onEntitySkillClicked = @(__original) function (skillId) {
        local activeEntity = this.Tactical.TurnSequenceBar.getActiveEntity();
        if (activeEntity == null || !::Autopilot.quickSwitch || activeEntity.getSkills().getSkillByID(skillId) != null) {
            __original(skillId);
        }
        else if (!isInputLocked()) {
            local item = activeEntity.getItems().getItemByInstanceID(skillId);
            if (item) swapToItem(activeEntity, item);
        }
    }

    q.setActionStateBySkillIndex = @(__original) function (index) {
        local e = this.Tactical.TurnSequenceBar.getActiveEntity(), itemIndex = -1;
        if (e != null && !isInputLocked() && ::Autopilot.quickSwitch && "querySwitchableItems" in e)
            itemIndex = index - e.getSkills().queryActives().len();
        if (itemIndex >= 0) {
            local items = e.querySwitchableItems();
            if(itemIndex < items.len()) swapToItem(e, items[itemIndex]);
        } else {
            __original(index);
        }
    }

    q.isInputLocked = @(__original) function () {
        return this.m.autopilot_IsInputLocked || __original()
    }
    q.updateCurrentEntity = @(__original) function () {
        // A turn is already ending: a skill ending it again (Legends 20's Recover)
        // would end the next one too
        local frame = ::Time.getFrame();
        if (this.m.autopilot_TurnEndingFrame == frame) return;
        // A skill calling it from inside (Legends 20's Recover) would rerun the AI's action
        if (this.m.autopilot_UpdatingFrame == frame) return;
        if (this.m.IsGameFinishable && this.isBattleEnded()) {return;}
        if (this.m.IsGamePaused) {return;}

        this.m.autopilot_UpdatingFrame = frame;
        local e = Tactical.TurnSequenceBar.getActiveEntity();
        if (e == null) {
            Tactical.TurnSequenceBar.initNextTurn();
        } else if (::Autopilot.isUnderAIControl(e) || ::Autopilot.isOnOwnAI(e)) {
            local pos = Tactical.TurnSequenceBar.getTurnPosition();

            this.m.autopilot_IsInputLocked = true;
            __original()
            this.m.autopilot_IsInputLocked = false;

            // If not finished turn and should then finish it
            if ((e.getAIAgent().isFinished() || !e.isAlive())
                    && Tactical.TurnSequenceBar.getTurnPosition() == pos) {
                Tactical.TurnSequenceBar.initNextTurn();
            }
        } else {
            __original()
        }
        this.m.autopilot_UpdatingFrame = -1;
    }

    q.turnsequencebar_onCheckEnemyRetreat = @(__original) function () {
        if (Tactical.TurnSequenceBar.m.IsOnAI) {
            // Do not show "run them down" popup if on AI, this flag pevents it.
            // The flag should return to false if enemy not retreating.
            this.m.IsEnemyRetreatDialogShown = true;
            __original();
            this.m.IsEnemyRetreatDialogShown = Tactical.Entities.isEnemyRetreating();
        } else {
            __original()
        }
    }

    // Breaks when trying to retreat in auto mode otherwise
    q.tactical_flee_screen_onFleePressed = @(__original) function () {
        Tactical.TurnSequenceBar.cancelAutoActions()
        __original()
    }
})
