// The backend answers null to a repair it refuses, which repairItem's callback doesn't expect
var FixesNotifyRepairItem = WorldTownScreenShopDialogModule.prototype.notifyBackendRepairItem;
WorldTownScreenShopDialogModule.prototype.notifyBackendRepairItem = function (_itemIdx, _callback) {
    FixesNotifyRepairItem.call(this, _itemIdx, function (_result) {
        if (_result !== null && _result !== undefined) _callback(_result);
    });
};
