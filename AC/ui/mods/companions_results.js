// Companions' rows on the combat results screen: their portraits, the quirks and attributes gained
var ac_StatisticsPanel = TacticalCombatResultScreenStatisticsPanel.prototype;
var ac_createStatisticEntry = ac_StatisticsPanel.createStatisticEntry;
ac_StatisticsPanel.createStatisticEntry = function (_data, _isMiddle)
{
    if (!('acImages' in _data))
        return ac_createStatisticEntry.call(this, _data, _isMiddle);

    // A companion never on the field shows its collar's icon, a gfx path, not a procedural one
    var procedural = Path.PROCEDURAL;
    if (_data.acImages.length === 0)
        Path.PROCEDURAL = Path.GFX;
    // Vanilla's tooltips look an entity up by an integer id, a companion's is a string
    var id = _data.id;
    _data.id = null;
    var entry = ac_createStatisticEntry.call(this, _data, _isMiddle);
    _data.id = id;
    Path.PROCEDURAL = procedural;

    var tooltip = function (_element, _name)
    {
        _element.unbindTooltip();
        // Not as entityId: mods take it for a number
        _element.bindTooltip({ contentType: 'ui-element',
            elementId: 'ac.results.' + id + '/' + _name });
    };

    // Several raised undead overlap, spread so that each shows
    var left = entry.find('.column.is-left');
    var images = _data.acImages;
    // centerImageWithinParent() moves an image by half its offset
    var step = images.length > 1 ? Math.min(120, 160 / (images.length - 1)) : 0;
    var offset = function (_i) { return (_i - (images.length - 1) / 2) * step; };
    left.children('img').first().load(function () {
        $(this).centerImageWithinParent(offset(0), 0, 1.0, false);
    });
    var overlays = left.find('.levelup-overlays-container');
    for (var i = 1; i < images.length; ++i)
    {
        (function (_offset) {
            left.createImage(Path.PROCEDURAL + images[i], function (_image)
            {
                _image.centerImageWithinParent(_offset, 0, 1.0, false);
                _image.removeClass('opacity-none');
            }, null, 'opacity-none').insertBefore(overlays);
        })(offset(i));
    }
    left.children('img').each(function () { tooltip($(this), 'portrait'); });
    // Kills, damage dealt, XP, damage received
    var values = entry.find('.value-container');
    tooltip(values.eq(1), 'dealt');
    tooltip(values.eq(3), 'received');
    // A long name takes the second line a brother's title would
    entry.find('.name').css('white-space', 'normal');

    var levelUp = overlays.children('img');
    if (levelUp.length === 0)
        return entry;
    tooltip(levelUp, 'level');
    // Below the portrait, where a brother's wounds go: a companion has none
    var gains = left.find('.overlays-container');
    for (var i = 0; i < _data.acQuirks.length; ++i)
    {
        var quirk = $('<img/>').attr('src', Path.GFX + _data.acQuirks[i]);
        gains.append(quirk);
        tooltip(quirk, 'quirk.' + i);
    }
    if (_data.acAttributes)
    {
        var attributes = $('<img/>').attr('src', Path.GFX + 'ui/icons/attributes_up_ac.png');
        gains.append(attributes);
        tooltip(attributes, 'attributes');
    }
    return entry;
};
