var LevelUpChanges = {};

// Show injuries changes on level up
LevelUpChanges.CharacterScreenLeftPanelHeaderModule_createLevelUpDialogContent
    = CharacterScreenLeftPanelHeaderModule.prototype.createLevelUpDialogContent;
CharacterScreenLeftPanelHeaderModule.prototype.createLevelUpDialogContent = function ()
{
    var result = LevelUpChanges.CharacterScreenLeftPanelHeaderModule_createLevelUpDialogContent.call(this);

    var brother = this.mDataSource.getSelectedBrother();
    if (!("levelUpChanges" in brother)) return result;

    var entityId = brother[CharacterScreenIdentifier.Entity.Id];

    var changes = $('<div class="changes"/>');
    changes.css({
        "clear": "both",
        "position": "relative",
        "top": "1.1rem", // same gap to the stats above and to the buttons below
        "text-align": "center",
        "font-size": 0
    });
    for (var i = 0; i < brother.levelUpChanges.length; i++)
        this.levelUpAddBlock(changes, entityId, brother.levelUpChanges[i]);

    // Icons and long titles may wrap, only a rendered element knows its height
    $(".levelup-popup").append(changes);
    var height = 30 + changes.height() / parseFloat($("html").css("font-size"));

    // TODO: move styles to a css file
    $(".levelup-popup").css({
        "background-image": 'url("coui://gfx/ui/luchanges/i_<mod_name>_popup_background_600x458.png")',
        "background-size": "60.0rem " + Math.max(45.8, height) + "rem",
        "height": height + "rem"
    });

    result.append(changes);
    return result;
}

CharacterScreenLeftPanelHeaderModule.prototype.levelUpAddBlock =
    function (_parentDiv, _entityId, _line)
{
    var _data = _line.items;
    var block = $('<div class="change-block"/>');
    var title = $('<div class="change-title"/>').text(_line.title);
    title.addClass("text-font-normal font-style-italic font-color-subtitle");
    title.css("line-height", "3rem");
    var container = $('<div class="change-items"/>');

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
    block.append(title, container);
    _parentDiv.append(block);
}
