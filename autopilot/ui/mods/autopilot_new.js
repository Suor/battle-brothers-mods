var AutopilotNew = {};


// Autopilot hooks
AutopilotNew.TacticalScreenTurnSequenceBarModule_createDIV
    = TacticalScreenTurnSequenceBarModule.prototype.createDIV;
TacticalScreenTurnSequenceBarModule.prototype.createDIV = function (_parentDiv)
{
    AutopilotNew.TacticalScreenTurnSequenceBarModule_createDIV.call(this, _parentDiv);

    // Disable Reforged and Legends copies of Wait All button
    if (this.mWaitTurnAllButtonContainer) this.mWaitTurnAllButtonContainer.css("display", "none");
    if (this.mWaitTurnAllButton) this.mWaitTurnAllButton.closest(".l-button-container").css("display", "none");

    // Need to move active skills left to make space for autopilot buttons
    this.mSkillsContainer.css("position", "relative").css("left", "-18.3rem")

    var self = this;
    var buttonsContainer = this.mEndTurnButtonContainer.parent();

    function button(image, backendFunc) {
        var buttonBackground = $('<div class="l-button-container"/>');
        var layout = $('<div class="l-button"/>');
        buttonBackground.append(layout);
        var callback = function () {SQ.call(self.mSQHandle, backendFunc)};
        var button = layout.createImageButton(Path.GFX + image, callback, '', 6);
        buttonsContainer.append(buttonBackground);
        return {button: button, container: buttonBackground};
    }

    this.mWaitAll = button("ui/skin/icon_wait_all.png", "onWaitTurnAllButtonPressed");
    this.mCancel = button(Asset.BUTTON_QUIT, "onCancelButtonPressed");
    this.mShieldWall = button("ui/skin/icon_shieldwall_all.png", "onShieldWallButtonPressed");
    this.mIgnore = button("ui/skin/icon_ignore_bro.png", "onIgnoreButtonPressed");
    this.mAI = button("ui/skin/icon_AI.png", "onAIButtonPressed");
}


AutopilotNew.TacticalScreenTurnSequenceBarModule_bindTooltips
    = TacticalScreenTurnSequenceBarModule.prototype.bindTooltips;
TacticalScreenTurnSequenceBarModule.prototype.bindTooltips = function ()
{
    AutopilotNew.TacticalScreenTurnSequenceBarModule_bindTooltips.call(this);
    this.mWaitAll.button.bindTooltip({
        contentType: 'ui-element',
        elementId: 'tactical-screen.turn-sequence-bar-module.WaitTurnAllButton'});
    this.mShieldWall.button.bindTooltip({
        contentType: 'ui-element',
        elementId: 'tactical-screen.turn-sequence-bar-module.ShieldWallButton'});
    this.mIgnore.button.bindTooltip({
        contentType: 'ui-element',
        elementId: 'tactical-screen.turn-sequence-bar-module.IgnoreButton'});
    this.mCancel.button.bindTooltip({
        contentType: 'ui-element',
        elementId: 'tactical-screen.turn-sequence-bar-module.CancelButton'});
    this.mAI.button.bindTooltip({
        contentType: 'ui-element',
        elementId: 'tactical-screen.turn-sequence-bar-module.AIButton'});
}

AutopilotNew.TacticalScreenTurnSequenceBarModule_unbindTooltips
    = TacticalScreenTurnSequenceBarModule.prototype.unbindTooltips;
TacticalScreenTurnSequenceBarModule.prototype.unbindTooltips = function ()
{
    this.mWaitAll.button.unbindTooltip();
    this.mShieldWall.button.unbindTooltip();
    this.mIgnore.button.unbindTooltip();
    this.mCancel.button.unbindTooltip();
    this.mAI.button.unbindTooltip();
    AutopilotNew.TacticalScreenTurnSequenceBarModule_unbindTooltips.call(this);
}

AutopilotNew.TacticalScreenTurnSequenceBarModule_showStatsPanel
    = TacticalScreenTurnSequenceBarModule.prototype.showStatsPanel;
TacticalScreenTurnSequenceBarModule.prototype.showStatsPanel = function (_show, _instant)
{
    // NOTE: animated version has some race issue with buttons not showing up sometimes
    var items = [this.mWaitAll, this.mShieldWall, this.mIgnore, this.mAI];
    items.forEach(function (item) {
        item.container.toggleClass("display-block", _show).toggleClass("display-none", !_show);
    });
    AutopilotNew.TacticalScreenTurnSequenceBarModule_showStatsPanel.call(this, _show, true);
}


AutopilotNew.TacticalScreenTurnSequenceBarModule_showEntityStatusEffectbar
    = TacticalScreenTurnSequenceBarModule.prototype.showEntityStatusEffectbar;
TacticalScreenTurnSequenceBarModule.prototype.showEntityStatusEffectbar = function (_show) {
    if (!_show) {
        this.notifyStatusEffectTooltipsToHide();
        // A non-empty container is shown again by the next stats panel update
        this.mStatusEffectsContainer.empty();
    }

    // The original function uses animation and forgets to toggle class in the end.
    this.mStatusEffectsContainer.css({ opacity: _show ? 1 : 0 });
    this.mStatusEffectsContainer.toggleClass("display-block", _show).toggleClass("display-none", !_show);
};

// New Functions:
TacticalScreenTurnSequenceBarModule.prototype.setWaitTurnAllButtonVisible = function (_visible)
{
    this.mWaitAll.button.enableButton(_visible);
}

TacticalScreenTurnSequenceBarModule.prototype.setAIButtonVisible = function (_visible)
{
    this.mAI.button.enableButton(_visible);
}

// Turns the open vanilla dialog into All / This one / No, until it's shown again
TacticalScreenTurnSequenceBarModule.prototype.showAIOneButton = function (_labels)
{
    var self = this, dialog = Screens.DialogScreen;
    dialog.mOkButton.changeButtonText(_labels.all);
    dialog.mButtonBar.addClass('autopilot-three-buttons');
    var layout = $('<div class="l-autopilot-one-button"/>');
    layout.insertAfter(dialog.mOkButton.parent());
    layout.createTextButton(_labels.one, function ()
    {
        SQ.call(self.mSQHandle, 'onAIOneButtonPressed');
    }, '', 1);
}


// Bind Enter/Esc on confirmation dialogs
AutopilotNew.DialogScreen_show = DialogScreen.prototype.show;
DialogScreen.prototype.show = function (_data)
{
    this.mButtonBar.removeClass('autopilot-three-buttons').find('.l-autopilot-one-button').remove();
    AutopilotNew.DialogScreen_show.call(this, _data);
    var self = this;
    $(document).on('keyup.autopilot_dialog', function (e) {
        if (e.which === KeyConstants.Return) {
            self.notifyBackendOkButtonPressed();
            e.preventDefault(); e.stopPropagation();
        } else if (e.which === KeyConstants.Escape) {
            self.notifyBackendCancelButtonPressed();
            e.preventDefault(); e.stopPropagation();
        }
    });
}

AutopilotNew.DialogScreen_hide = DialogScreen.prototype.hide;
DialogScreen.prototype.hide = function ()
{
    $(document).off('keyup.autopilot_dialog');
    AutopilotNew.DialogScreen_hide.call(this);
}

// NOTE: uncomment to debug missing js methods
// console.error("LOAD autopilot early engine.on()");

// engine.off('callFromSQ');
// engine.on('callFromSQ', function (_instanceName, _moduleName, _methodName, _args)
// {
//     if(_instanceName in Screens)
//     {
//         var target = Screens[_instanceName];

//         if (_moduleName != null && _moduleName != "")
//         {
//             if (target.getModule(_moduleName) != null)
//                 target = target.getModule(_moduleName);
//             else
//             {
//                 console.error("Attempted to call unknown module '" + _moduleName + "' of '" + _instanceName + "'.");
//                 return;
//             }
//         }

//         if (!target[_methodName]) {
//             console.error("BAD CALL " + _instanceName + "." + (_moduleName || 'NONE')
//                 + "." + _methodName + "(...)");
//         }
//         target[_methodName](_args);
//     }
//     else
//     {
//         console.error("Attempted to call unknown instance '" + _instanceName + "'.");
//     }
// });

// engine.off('callFromSQNoArgs');
// engine.on('callFromSQNoArgs', function (_instanceName, _moduleName, _methodName)
// {
//     if (_instanceName in Screens)
//     {
//         var target = Screens[_instanceName];

//         if (_moduleName != null && _moduleName != "")
//         {
//             if (target.getModule(_moduleName) != null)
//                 target = target.getModule(_moduleName);
//             else
//             {
//                 console.error("Attempted to call unknown module '" + _moduleName + "' of '" + _instanceName + "'.");
//                 return;
//             }
//         }

//         if (!target[_methodName]) {
//             console.error("BAD CALL " + _instanceName + "." + (_moduleName || '<no-module>')
//                 + "." + _methodName + "() // NoArgs");
//         }
//         target[_methodName]();
//     }
// });
