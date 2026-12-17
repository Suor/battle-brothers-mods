// Bros listed in a building have no tooltip of their own, unlike those of the character screen's roster
var FixesBroListClasses = ['WorldTownScreenTempleDialogModule', 'WorldTownScreenTrainingDialogModule',
    'WorldTownScreenBarberDialogModule', 'CampScreenHealerDialogModule', 'CampScreenPainterDialogModule',
    'WorldBreditorScreen'];
var FixesWrapBroLists = function () {
    FixesBroListClasses.forEach(function (_name) {
        var cls = window[_name];
        if (typeof cls !== 'function' || cls.prototype.addListEntry.fixesBroTooltip) return;
        var addListEntry = cls.prototype.addListEntry;
        cls.prototype.addListEntry = function (_data) {
            var ret = addListEntry.apply(this, arguments);
            this.mListScrollContainer.find('.list-entry').last().find('.column.is-left, .name')
                .bindTooltip({ contentType: 'roster-entity', entityId: _data.ID });
            return ret;
        };
        cls.prototype.addListEntry.fixesBroTooltip = true;
    });
};
FixesWrapBroLists();
// Mods' late scripts run in no set order, Legends' camp may come after this one
document.addEventListener('load', function (_event) {
    if (_event.target.tagName === 'SCRIPT') FixesWrapBroLists();
}, true);
