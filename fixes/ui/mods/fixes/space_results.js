"use strict";

TacticalCombatResultScreen.prototype.fixesContinue = function (_isLootSafe) {
    if (this.mLootPanel.isVisible() && !_isLootSafe) return;
    this.mLeaveButton.click();
};
