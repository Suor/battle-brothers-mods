// A temporary panel to tune the roll animation in the game, values go to RandomPerk.Tune
RandomPerk.TuneRows = [
    ['Duration', 'Duration, ms', 2000, 10000, 100],
    ['Pause', 'Pause between, ms', 0, 2000, 50],
    ['Braking', 'Braking, share of a turn', 0.1, 1, 0.05],
    ['Speed', 'Speed, ms per step', 20, 300, 5],
    ['Turns', 'Turns, chance per step', 0, 1, 0.05],
    ['Chaos', 'Chaos on collisions', 0, 1, 0.05],
    ['Radius', 'Neighbour radius, cells', 1, 2, 0.05],
];

RandomPerk.createTuning = function (_perks) {
    var T = RandomPerk.Tune;
    var panel = $('<div class="random-perk-tuning text-font-small font-color-value"/>');
    RandomPerk.TuneRows.forEach(function (r) {
        var key = r[0], min = r[2], max = r[3], step = r[4];
        var row = $('<div class="row"/>').appendTo(panel);
        $('<span class="label"/>').text(r[1]).appendTo(row);
        var track = $('<div class="track"/>').appendTo(row);
        var knob = $('<div class="knob"/>').appendTo(track);
        var value = $('<span class="value"/>').appendTo(row);
        var draw = function () {
            knob.css('left', (100 * (T[key] - min) / (max - min)) + '%');
            value.text(T[key]);
        };
        var set = function (_event) {
            var x = (_event.pageX - track.offset().left) / track.width();
            var v = min + Math.round(Math.max(0, Math.min(1, x)) * (max - min) / step) * step;
            T[key] = Math.round(v * 100) / 100;
            draw();
        };
        track.on('mousedown', function (_event) {
            set(_event);
            $(document).on('mousemove.rptune', set).one('mouseup', function () { $(document).off('mousemove.rptune') });
            return false;
        });
        draw();
    });
    // A sound's name opens the list of all, a click there picks and plays one, the arrow plays it again
    [['StartSound', 'Start'], ['StopSound', 'Each stop'], ['CardsSound', 'Cards']].forEach(function (s) {
        var key = s[0];
        var row = $('<div class="row"/>').appendTo(panel);
        $('<span class="label"/>').text(s[1] + ' sound').appendTo(row);
        var pick = $('<span class="pick"/>').text(T[key]).appendTo(row);
        $('<span class="pick play"/>').text('\u25B6').appendTo(row).click(function () { RandomPerk.sound(_perks.mDataSource, T[key]) });
        var list = $('<div class="list display-none"/>').appendTo(panel);
        Object.keys(RandomPerk.Sounds).forEach(function (name) {
            $('<span class="pick option"/>').text(name).appendTo(list).click(function () {
                T[key] = name;
                pick.text(name);
                list.addClass('display-none');
                RandomPerk.sound(_perks.mDataSource, name);
            });
        });
        pick.click(function () { list.toggleClass('display-none') });
    });
    var looks = ['glow', 'background'], lookRow = $('<div class="row"/>').appendTo(panel);
    $('<span class="label"/>').text('Finalist look').appendTo(lookRow);
    $('<span class="pick"/>').text(T.Look).appendTo(lookRow).click(function () {
        T.Look = looks[(looks.indexOf(T.Look) + 1) % looks.length];
        $(this).text(T.Look);
    });
    var reroll = function (_noCards) {
        var popup = $('.random-perk-popup');
        if (popup.length) popup.findPopupDialogCancelButton().click();
        _perks.stopRandomPerkRoll();
        [].concat.apply([], _perks.mPerkTree).forEach(function (p) { RandomPerk.light(p, false) });
        RandomPerk.state(_perks.mDataSource.getSelectedBrother()).Offer = '';
        _perks.rollRandomPerk(_noCards);
    };
    [['Reroll', false], ['Spin', true]].forEach(function (b) {
        $('<div class="pick reroll"/>').text(b[0]).appendTo(panel).click(function () { reroll(b[1]) });
    });
    var normalOnKey = _perks.mRandomPerkOnKey;
    $(document).off('keyup', normalOnKey);
    _perks.mRandomPerkOnKey = function (_event) {
        if (!RandomPerk.Debug) return normalOnKey(_event);
        if (!MSU.Keybinds.isKeybindPressed(RandomPerk.ID, 'roll', _event) || !_perks.mContainer.is(':visible')) return;
        if (!_perks.isVisible()) return;
        reroll(true);
    };
    $(document).on('keyup', _perks.mRandomPerkOnKey);
    return panel;
};

RandomPerk.loadForTuning = CharacterScreenPerksModule.prototype.loadPerkTreesWithBrotherData;
CharacterScreenPerksModule.prototype.loadPerkTreesWithBrotherData = function (_brother) {
    RandomPerk.loadForTuning.call(this, _brother);
    var screen = this.mContainer.closest('.character-screen');
    if (screen.length && !screen.find('.random-perk-tuning').length) screen.append(RandomPerk.createTuning(this));
    this.showRandomPerkTuning();
};

RandomPerk.Debug = false;
CharacterScreenPerksModule.prototype.showRandomPerkTuning = function () {
    var on = RandomPerk.Debug && this.isVisible();
    this.mContainer.closest('.character-screen').find('.random-perk-tuning').toggle(on);
    if (this.mRandomPerkDebugButton)
        this.mRandomPerkDebugButton.find('img').attr('src', Path.GFX + 'ui/icons/scroll_02' + (RandomPerk.Debug ? '' : '_sw') + '.png');
};

RandomPerk.createForTuning = CharacterScreenPerksModule.prototype.createDIV;
CharacterScreenPerksModule.prototype.createDIV = function (_parentDiv) {
    RandomPerk.createForTuning.call(this, _parentDiv);
    var self = this;
    var layout = $('<div class="random-perk-button random-perk-debug-button"/>');
    this.mContainer.append(layout);
    this.mRandomPerkDebugButton = layout.createImageButton(Path.GFX + 'ui/icons/scroll_02_sw.png', function () {
        RandomPerk.Debug = !RandomPerk.Debug;
        self.showRandomPerkTuning();
    }, '', 6);
};

['show', 'hide'].forEach(function (name) {
    var orig = CharacterScreenPerksModule.prototype[name];
    CharacterScreenPerksModule.prototype[name] = function () {
        orig.apply(this, arguments);
        this.showRandomPerkTuning();
    };
});
