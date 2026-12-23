var LevelUpChanges = {ICONS_IN_ROW: 3, ICON_ROW_HEIGHT: 4.4}; // height in rem

// Show injuries changes on level up
LevelUpChanges.CharacterScreenLeftPanelHeaderModule_createLevelUpDialogContent
    = CharacterScreenLeftPanelHeaderModule.prototype.createLevelUpDialogContent;
CharacterScreenLeftPanelHeaderModule.prototype.createLevelUpDialogContent = function ()
{
    var result = LevelUpChanges.CharacterScreenLeftPanelHeaderModule_createLevelUpDialogContent.call(this);

    var brother = this.mDataSource.getSelectedBrother();
    if (!("levelUpChanges" in brother)) return result;

    var entityId = brother[CharacterScreenIdentifier.Entity.Id];

    var changes = $('<table class="changes"></table>');
    changes.css({"margin": "0 auto", "border-collapse": "collapse"});
    var iconRows = 0;
    for (var i = 0; i < brother.levelUpChanges.length; i++) {
        var line = brother.levelUpChanges[i];
        this.levelUpAddLine(changes, entityId, line);
        iconRows += Math.ceil(line.items.length / LevelUpChanges.ICONS_IN_ROW);
    }
    var height = 31.6 + LevelUpChanges.ICON_ROW_HEIGHT * iconRows;

    // TODO: move styles to a css file
    $(".levelup-popup").css({
        "background-image": 'url("coui://gfx/ui/luchanges/i_<mod_name>_popup_background_600x458.png")',
        "background-size": "60.0rem " + Math.max(45.8, height) + "rem",
        "height": height + "rem"
    });
    result.append('<div style="clear: left"></div>')

    result.append(changes);

    return result;
}

CharacterScreenLeftPanelHeaderModule.prototype.levelUpAddLine = function (_table, _entityId, _line) {
    var _data = _line.items;
    var row = $('<tr/>');
    var title = $('<td class="change-title"/>').text(_line.title);
    title.addClass("text-font-normal font-style-italic font-color-subtitle");
    title.css({"padding-right": "1rem", "vertical-align": "middle"});
    var container = $('<div class="change-items"/>');
    container.css({
        "width": 4.2 * Math.min(_data.length, LevelUpChanges.ICONS_IN_ROW) + "rem",
        "font-size": 0
    });

    for (var i = 0; i < _data.length; ++i) {
        var image = $('<img/>');
        image.css({
            width: "4.0rem",
            height: "4.0rem",
            margin: "0.2rem 0.1rem",
            "vertical-align": "top"
        })
        if (_data[i].removed) image.css({"border-radius": "2rem", "box-shadow": "0 0 4pt 3pt #111"})
        image.attr('src', Path.GFX + _data[i].icon);
        container.append(image);

        image.bindTooltip({ contentType: 'status-effect', entityId: _entityId, statusEffectId: _data[i].id });
    }
    row.append(title, $('<td/>').append(container));
    _table.append(row);
}
