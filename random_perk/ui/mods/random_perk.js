var RandomPerk = {
    ID: "mod_random_perk",
    // Multipliers for everyone, and on top of them for the player character and immortals
    Favored: {
        'perk.nine_lives': 3, 'perk.underdog': 3, 'perk.hackflows.flesh_on_the_bones': 2,
        'perk.rf_promised_potential': 9, 'perk.hackflows.potential_0': 9, 'perk.rf_discovered_talent': 9,
        'perk.nimble': 3, 'perk.battle_forged': 3, 'perk.brawny': 3,
        'perk.rf_poise': 3, 'perk.rf_skirmisher': 3, 'perk.rf_bulwark': 3,
    },
    // Perks by the start of an id, together in about this share of the offers;
    // with Wielded only for a bro holding that
    Shares: [
        {Perks: ['perk.druid.'], Share: 0.5},
        {Perks: ['perk.necro.'], Share: 0.5},
        {Perks: ['perk.fortified_mind', 'perk.rally_the_troops', 'perk.mastery.polearm', 'perk.inspiring_presence'],
            Wielded: 'banner', Share: 0.75},
    ],
    FavoredSpecial: {
        'perk.colossus': 2, 'perk.rf_survival_instinct': 2, 'perk.rf_weapon_master': 2, 'perk.dodge': 3,
        // Armor perks: 3 for everyone, 5 in total here
        'perk.nimble': 5 / 3, 'perk.battle_forged': 5 / 3, 'perk.brawny': 5 / 3,
        'perk.rf_poise': 5 / 3, 'perk.rf_skirmisher': 5 / 3, 'perk.rf_bulwark': 5 / 3,
    },
    // With a mod present, its multipliers replace Favored: for all bros and by the weapon at hand
    FavoredWith: {
        mod_stupid_game: {
            any: {
                'perk.underdog': 7, 'perk.nine_lives': 7, 'perk.colossus': 5, 'perk.rf_survival_instinct': 5,
                'perk.rf_fruits_of_labor': 2,
                'perk.rf_promised_potential': 99, 'perk.hackflows.potential_0': 99, 'perk.rf_discovered_talent': 99,
            },
            ranged: {'perk.footwork': 5, 'perk.rf_ghostlike': 5, 'perk.bullseye': 9},
            backrow: {'perk.footwork': 5, 'perk.rf_ghostlike': 5},
        },
    },
    // Added to the multiplier of the perks of the weapon and shield at hand
    WieldedBonus: 1,
    // Multipliers of perks and groups by what's at hand or in the bag, at least
    FavoredWielded: {
        banner: {'perk.rf_supporter': 3, 'perk.rf_command': 3, 'pg.rf_polearm': 3},
        throwing: {
            'perk.mastery.throwing': 3, 'pg.rf_throwing': 3, 'perk.quick_hands': 3,
            'perk.bags_and_belts': 3, 'perk.rf_tricksters_purses': 3,
        },
        bag_weapon: {'perk.quick_hands': 2},
        heavy_bag_weapon: {'perk.bags_and_belts': 2},
    },
    // Multipliers until any weapon perk is taken
    FavoredBeforeWeapon: {'perk.rf_professional': 3},
    // No special multiplier once any of these is taken: it does the same
    CoveredBy: {
        'perk.bags_and_belts': ['perk.rf_tricksters_purses'], 'perk.rf_tricksters_purses': ['perk.bags_and_belts'],
        'perk.quick_hands': ['perk.rf_hybridization'],
    },
    // Perks and Reforged groups of a weapon type or a shield
    Wielded: {
        axe: ['perk.mastery.axe', 'pg.rf_axe'], bow: ['perk.mastery.bow', 'pg.rf_bow'],
        cleaver: ['perk.mastery.cleaver', 'pg.rf_cleaver'], crossbow: ['perk.mastery.crossbow', 'pg.rf_crossbow'],
        dagger: ['perk.mastery.dagger', 'pg.rf_dagger'], firearm: ['perk.mastery.crossbow', 'pg.rf_crossbow'],
        flail: ['perk.mastery.flail', 'pg.rf_flail'], hammer: ['perk.mastery.hammer', 'pg.rf_hammer'],
        mace: ['perk.mastery.mace', 'pg.rf_mace'], polearm: ['perk.mastery.polearm', 'pg.rf_polearm'],
        sling: ['perk.legend_mastery_slings'], spear: ['perk.mastery.spear', 'pg.rf_spear'],
        sword: ['perk.mastery.sword', 'pg.rf_sword'], throwing: ['perk.mastery.throwing', 'pg.rf_throwing'],
        shield: ['perk.shield_expert', 'pg.rf_shield'],
    },
    // A taken perk makes these likelier; of several such perks the biggest multiplier counts
    FavoredAfter: {
        'perk.mastery.bow': {'perk.quick_hands': 2, 'perk.bags_and_belts': 2, 'perk.rf_tricksters_purses': 2},
        'perk.mastery.crossbow': {'perk.quick_hands': 2},
        'perk.mastery.throwing': {'perk.quick_hands': 2},
        'perk.legend_mastery_slings': {'perk.quick_hands': 2},
    },
    // Each taken perk of a Reforged group makes the rest of the group likelier
    GroupBonus: 1,
    // Half as likely for a bro of the other style, by perk or by Reforged group
    Melee: [
        'perk.mastery.axe', 'perk.mastery.cleaver', 'perk.mastery.dagger', 'perk.mastery.flail', 'perk.mastery.hammer',
        'perk.mastery.mace', 'perk.mastery.polearm', 'perk.mastery.spear', 'perk.mastery.sword',
        'perk.duelist', 'perk.reach_advantage', 'perk.shield_expert', 'perk.backstabber',
        'perk.rf_between_the_eyes', 'perk.rf_death_dealer', 'perk.rf_bolster', 'perk.rf_bully', 'perk.rf_double_strike',
        'perk.rf_feral_rage', 'perk.rf_follow_up', 'perk.rf_leverage', 'perk.rf_line_breaker',
        'perk.rf_pattern_recognition', 'perk.rf_phalanx', 'perk.rf_sweeping_strikes', 'perk.rf_formidable_approach',
        'perk.rf_bear_down', 'perk.rf_wear_them_down', 'perk.rf_trip_artist', 'perk.rf_bloodlust',
        'pg.rf_axe', 'pg.rf_cleaver', 'pg.rf_dagger', 'pg.rf_flail', 'pg.rf_hammer', 'pg.rf_mace', 'pg.rf_polearm',
        'pg.rf_spear', 'pg.rf_sword', 'pg.rf_shield',
    ],
    Ranged: [
        'perk.mastery.bow', 'perk.mastery.crossbow', 'perk.mastery.throwing', 'perk.legend_mastery_slings', 'perk.bullseye',
        'perk.rf_entrenched', 'perk.rf_marksmanship', 'perk.rf_nailed_it', 'perk.rf_through_the_ranks',
        'pg.rf_bow', 'pg.rf_crossbow', 'pg.rf_throwing', 'pg.rf_ranged',
    ],
    // In a style's group, but good for both
    AnyStyle: ['perk.overwhelm'],
    // Vanilla has no perk groups, these stand in; Reforged's own already pair these perks
    VanillaGroups: {
        'rp.light_armor': ['perk.nimble', 'perk.dodge', 'perk.relentless'],
        'rp.heavy_armor': ['perk.battle_forged', 'perk.brawny'],
        'rp.leadership': ['perk.rally_the_troops', 'perk.fortified_mind'],
        'rp.throwing': ['perk.mastery.throwing', 'perk.bags_and_belts', 'perk.quick_hands'],
    },
};

// The roll animation: ms, a share of each light's turn spent slowing down, ms per step at full speed,
// a chance to turn on a step, a chance to fly off any way on a collision instead of a jump or a mirror bounce,
// how far a neighbour cell may be, in cells; a finalist's ring glows or its cell gets a background
RandomPerk.Tune = {Duration: 5000, Pause: 300, Braking: 0.8, Speed: 60, Turns: 0.15, Chaos: 0.3, Radius: 1.5, Look: 'glow', StartSound: 'tavern laugh', StopSound: 'chimes (DLC)', CardsSound: 'cheer (DLC)'};
RandomPerk.Sounds = {
    none: [],
    dice: ['sounds/dice_01.wav', 'sounds/dice_02.wav', 'sounds/dice_03.wav'],
    coins: ['sounds/coins_01.wav', 'sounds/coins_02.wav', 'sounds/coins_03.wav'],
    drums: ['sounds/new_round_01.wav', 'sounds/new_round_02.wav', 'sounds/new_round_03.wav'],
    potion: ['sounds/crafting/crafting_potion_01.wav', 'sounds/crafting/crafting_potion_03.wav', 'sounds/crafting/crafting_potion_04.wav'],
    bottle: ['sounds/bottle_01.wav'],
    pot: ['sounds/move_pot_clay_01.wav'],
    'temple bell': ['sounds/ambience/buildings/temple_bell_00.wav'],
    'ship bell': ['sounds/ambience/buildings/docks_bell_00.wav', 'sounds/ambience/buildings/docks_bell_01.wav'],
    'tavern laugh': ['sounds/ambience/buildings/tavern_laugh_00.wav', 'sounds/ambience/buildings/tavern_laugh_02.wav'],
    'chimes (DLC)': ['sounds/enemies/dlc2/hexe_charm_chimes_01.wav', 'sounds/enemies/dlc2/hexe_charm_chimes_02.wav'],
    'war drums (DLC)': ['sounds/enemies/dlc4/wardrums_01.wav', 'sounds/enemies/dlc4/wardrums_03.wav'],
    'cheer (DLC)': ['sounds/combat/dlc6/arena/crowd_cheering_a_01.wav', 'sounds/combat/dlc6/arena/crowd_cheering_a_02.wav', 'sounds/combat/dlc6/arena/crowd_cheering_a_03.wav'],
    'applause (DLC)': ['sounds/combat/dlc6/arena/crowd_applause_02.wav', 'sounds/combat/dlc6/arena/crowd_applause_03.wav'],
};

RandomPerk.sound = function (_dataSource, _name) {
    var files = RandomPerk.Sounds[_name] || [];
    if (files.length == 0) return;
    SQ.call(_dataSource.mSQHandle, 'onRandomPerkSound', files[Math.floor(Math.random() * files.length)]);
};

RandomPerk.createDIV = CharacterScreenPerksModule.prototype.createDIV;
CharacterScreenPerksModule.prototype.createDIV = function (_parentDiv) {
    RandomPerk.createDIV.call(this, _parentDiv);
    var self = this;
    var layout = $('<div class="random-perk-button"/>');
    this.mContainer.append(layout);
    this.mRandomPerkButton = layout.createImageButton(Path.GFX + 'ui/icons/perks.png', function () {
        self.rollRandomPerk();
    }, '', 6);
    this.mRandomPerkButton.bindTooltip({contentType: 'msu-generic', modId: RandomPerk.ID, elementId: 'RollButton'});

    this.mRandomPerkOnKey = function (_event) {
        if (!MSU.Keybinds.isKeybindPressed(RandomPerk.ID, 'roll', _event)) return;
        if (!self.mContainer.is(':visible') || $('.popup-dialog').length > 0) return;
        if (!self.isVisible()) return;
        self.rollRandomPerk();
    };
    $(document).on('keyup', this.mRandomPerkOnKey);
};

RandomPerk.destroyDIV = CharacterScreenPerksModule.prototype.destroyDIV;
CharacterScreenPerksModule.prototype.destroyDIV = function () {
    $(document).off('keyup', this.mRandomPerkOnKey);
    this.mRandomPerkButton = null;
    RandomPerk.destroyDIV.call(this);
};

// A roll left running would open its cards on the hidden screen, and the game won't show it again while they're up
RandomPerk.hideScreen = CharacterScreen.prototype.hide;
CharacterScreen.prototype.hide = function () {
    var perks = this.mRightPanelModule && this.mRightPanelModule.mPerksModule;
    if (perks) perks.stopRandomPerkRoll();
    RandomPerk.hideScreen.call(this);
};

RandomPerk.loadPerkTreesWithBrotherData = CharacterScreenPerksModule.prototype.loadPerkTreesWithBrotherData;
CharacterScreenPerksModule.prototype.loadPerkTreesWithBrotherData = function (_brother) {
    this.stopRandomPerkRoll();
    RandomPerk.loadPerkTreesWithBrotherData.call(this, _brother);
    if (this.mRandomPerkButton) this.enableRandomPerkButton(this.getRandomPerkCandidates().length > 0);
    // A pending offer stays lit until picked
    (this.getRandomPerkOffer() || []).forEach(function (c) { RandomPerk.light(c.Perk, true, true) });
};

// The pending offer's candidates, if it's still valid
CharacterScreenPerksModule.prototype.getRandomPerkOffer = function () {
    var candidates = this.getRandomPerkCandidates();
    var brother = this.mDataSource.getSelectedBrother();
    if (candidates.length == 0 || !brother) return null;
    var offer = RandomPerk.state(brother).Offer.split('|');
    if (offer[0] != RandomPerk.offerKey(this.mDataSource, brother, candidates)) return null;
    var ids = offer[1].split(',');
    var kept = candidates.filter(function (c) { return ids.indexOf(c.Perk.ID) >= 0 });
    return kept.length == Math.min(RandomPerk.choices(), candidates.length) ? kept : null;
};

RandomPerk.offerKey = function (_dataSource, _brother, _candidates) {
    return _dataSource.getBrotherPerkPointsSpent(_brother) + ':' + _candidates.length;
};

CharacterScreenPerksModule.prototype.getRandomPerkCandidates = function () {
    var result = [];
    if (!this.mPerkTree || !this.mDataSource.isInStashMode()) return result;
    for (var row = 0; row < this.mPerkTree.length; ++row) {
        var len = this.mPerkTree[row].length;
        for (var i = 0; i < len; ++i) {
            var perk = this.mPerkTree[row][i];
            if (!perk.Container || perk.Unlocked || !this.isPerkUnlockable(perk)) continue;
            // Rows are centered, so a column is an offset from the middle, in cells
            result.push({Perk: perk, Row: row, Col: i - (len - 1) / 2});
        }
    }
    return result;
};

CharacterScreenPerksModule.prototype.rollRandomPerk = function (_noCards) {
    if (this.mRandomPerkRoll) return;
    var candidates = this.getRandomPerkCandidates();
    if (candidates.length == 0) return;

    var kept = this.getRandomPerkOffer();
    if (kept) return this.showRandomPerkCards(kept, true);

    var brother = this.mDataSource.getSelectedBrother();
    var key = RandomPerk.offerKey(this.mDataSource, brother, candidates);
    var count = Math.min(RandomPerk.choices(), candidates.length);
    var state = RandomPerk.state(brother);

    var self = this;
    var roll = this.mRandomPerkRoll = {Timers: [], Lit: candidates.slice()};
    var later = function (_delay, _func) { roll.Timers.push(setTimeout(_func, _delay)) };
    this.enableRandomPerkButton(false);
    RandomPerk.dimTaken(this.mPerkTree, true);
    RandomPerk.sound(this.mDataSource, RandomPerk.Tune.StartSound);

    var sampled = RandomPerk.sample(candidates, count, this.getRandomPerkWeights(candidates, count));
    var finalists = candidates.filter(function (c) { return sampled.indexOf(c) >= 0 });
    state.Offer = key + '|' + finalists.map(function (c) { return c.Perk.ID }).join(',');
    RandomPerk.save(this.mDataSource, brother);

    var T = RandomPerk.Tune, lead = 300, cardsDelay = 600;
    var turn = Math.max(200, (T.Duration - lead - cardsDelay - (count - 1) * T.Pause) / count);
    var paths = RandomPerk.planRolls(this.mPerkTree, candidates, finalists, function (_k) {
        var stop = lead + _k * (turn + T.Pause) + turn;
        return {Start: stop - Math.max(100, turn * T.Braking), Stop: stop};
    });
    // A stopped light stays a finalist when another one passes over it
    var at = [], stopped = [];
    var show = function (_k, _cell, _chosen) {
        var was = at[_k];
        at[_k] = _cell;
        if (_chosen) stopped.push(_cell);
        if (was && at.indexOf(was) < 0) RandomPerk.light(was.Perk, false);
        RandomPerk.light(_cell.Perk, true, stopped.indexOf(_cell) >= 0);
    };
    paths.forEach(function (_path, _k) {
        _path.forEach(function (_step, _i) {
            var last = _i == _path.length - 1;
            later(_step.Time, function () {
                show(_k, _step.Cell, last);
                if (!last) return;
                RandomPerk.sound(self.mDataSource, T.StopSound);
                if (_k == count - 1) later(cardsDelay, function () {
                    self.mRandomPerkRoll = null;
                    if (!_noCards) {
                        RandomPerk.sound(self.mDataSource, T.CardsSound);
                        return self.showRandomPerkCards(finalists);
                    }
                    RandomPerk.dimTaken(self.mPerkTree, false);
                    self.enableRandomPerkButton(true);
                });
            });
        });
    });
};

// Each light rolls like a ball: on to the next cell its way, over a blocked one (another light, a perk it can't take),
// bouncing off the tree's edges, sometimes turning; a light it runs into turns too. Paths are laid together,
// back in time from the finalists, so each ends on its own.
RandomPerk.Dirs = [[1, 0], [-1, 0], [0.5, -1], [-0.5, -1], [0.5, 1], [-0.5, 1]];
RandomPerk.planRolls = function (_tree, _candidates, _finalists, _timing) {
    var T = RandomPerk.Tune, slowHop = Math.max(400, 8 * T.Speed);
    var cells = [];
    _tree.forEach(function (_row, _r) {
        _row.forEach(function (_perk, _i) {
            if (!_perk.Container) return;
            var c = _candidates.filter(function (c) { return c.Perk === _perk })[0];
            cells.push({Perk: _perk, Row: _r, Col: _i - (_row.length - 1) / 2, Open: !!c, Busy: []});
        });
    });
    var cellOf = function (_c) { return cells.filter(function (c) { return c.Perk === _c.Perk })[0] };
    var next = function (_cell, _dir) {
        var len = Math.sqrt(_dir[0] * _dir[0] + _dir[1] * _dir[1]), best = null, score = 0.7;
        cells.forEach(function (c) {
            var dx = c.Col - _cell.Col, dy = c.Row - _cell.Row, d = Math.sqrt(dx * dx + dy * dy);
            if (d == 0 || d > T.Radius) return;
            var s = (dx * _dir[0] + dy * _dir[1]) / d / len;
            if (s > score) { score = s; best = c; }
        });
        return best;
    };
    var busyBy = function (_cell, _from, _to) {
        var b = _cell.Busy.filter(function (b) { return b[0] < _to && _from < b[1] })[0];
        return b ? b[2] : -1;
    };
    var free = function (_cell, _from, _to) { return _cell.Open && busyBy(_cell, _from, _to) < 0 };
    // Where a ball going _dir from _cell lands: the next cell, or over it if it's blocked, or null
    var land = function (_cell, _dir, _from, _to) {
        var c = next(_cell, _dir);
        if (!c || free(c, _from, _to)) return c && {Cell: c};
        var over = c;
        c = next(c, _dir);
        return c && free(c, _from, _to) ? {Cell: c, Over: over} : null;
    };
    var pick = function (_arr) { return _arr[Math.floor(Math.random() * _arr.length)] };

    var balls = _finalists.map(function (_finalist, _k) {
        var timing = _timing(_k), times = [], t = 0;
        while (t < timing.Stop) {
            times.push(t);
            var slow = Math.max(0, Math.min(1, (t - timing.Start) / (timing.Stop - timing.Start)));
            t += T.Speed + (slowHop - T.Speed) * slow * slow;
        }
        var target = cellOf(_finalist);
        target.Busy.push([t, Infinity, _k]);
        return {Times: times, Arrival: t, Cell: target, Dir: pick(RandomPerk.Dirs), Path: [{Cell: target, Time: t}]};
    });
    // Back in time: the ball whose step is latest goes next
    for (;;) {
        var ball = null;
        balls.forEach(function (b) {
            if (b.Times.length && (!ball || b.Times[b.Times.length - 1] > ball.Times[ball.Times.length - 1])) ball = b;
        });
        if (!ball) break;
        var from = ball.Times.pop(), to = ball.Path[0].Time, dir = ball.Dir;
        if (Math.random() < T.Turns) dir = pick(RandomPerk.Dirs);
        var ahead = next(ball.Cell, dir), chaos = Math.random() < T.Chaos;
        var hit = ahead ? busyBy(ahead, from, to) : -1;
        if (hit >= 0 && from < balls[hit].Arrival) balls[hit].Dir = pick(RandomPerk.Dirs);
        var dest = ahead && (free(ahead, from, to) || !chaos) ? land(ball.Cell, dir, from, to) : null;
        if (!dest) {
            // Bounce: mirror the way across, then along, then back, then anything that leads somewhere
            var tries = RandomPerk.shuffle(RandomPerk.Dirs.slice());
            if (!chaos) tries = [[-dir[0], dir[1]], [dir[0], -dir[1]], [-dir[0], -dir[1]]].concat(tries);
            for (var j = 0; j < tries.length && !dest; ++j) {
                dest = land(ball.Cell, tries[j], from, to);
                if (dest) dir = tries[j];
            }
        }
        ball.Dir = dir;
        // A cell jumped over lights up halfway, nowhere to go it waits
        if (dest && dest.Over) ball.Path.unshift({Cell: dest.Over, Time: (from + to) / 2});
        if (dest) ball.Cell = dest.Cell;
        ball.Cell.Busy.push([from, to, balls.indexOf(ball)]);
        ball.Path.unshift({Cell: ball.Cell, Time: from});
    }
    return balls.map(function (b) { return b.Path });
};

RandomPerk.shuffle = function (_arr) {
    for (var i = _arr.length - 1; i > 0; --i) {
        var j = Math.floor(Math.random() * (i + 1));
        var tmp = _arr[i]; _arr[i] = _arr[j]; _arr[j] = tmp;
    }
    return _arr;
};

CharacterScreenPerksModule.prototype.stopRandomPerkRoll = function () {
    var roll = this.mRandomPerkRoll;
    if (!roll) return;
    roll.Timers.forEach(clearTimeout);
    roll.Lit.forEach(function (c) { RandomPerk.light(c.Perk, false) });
    RandomPerk.dimTaken(this.mPerkTree, false);
    this.mRandomPerkRoll = null;
};

CharacterScreenPerksModule.prototype.showRandomPerkCards = function (_chosen, _instant) {
    var self = this;
    var close = function (_dialog) {
        $(document).off('keyup', onKey);
        RandomPerk.dimTaken(self.mPerkTree, false);
        _dialog.destroyPopupDialog();
        self.mDataSource.notifyBackendPopupDialogIsVisible(false);
        if (self.mRandomPerkButton) self.enableRandomPerkButton(self.getRandomPerkCandidates().length > 0);
    };
    var pick = function (_perk) {
        var brother = self.mDataSource.getSelectedBrother();
        var state = RandomPerk.state(brother);
        var others = _chosen.filter(function (c) { return c.Perk !== _perk });
        state.Rejected = others.map(function (c) { return c.Perk.ID }).join(',') + ';' + state.Rejected.split(';')[0];
        state.Offer = '';
        RandomPerk.save(self.mDataSource, brother);
        _chosen.forEach(function (c) { RandomPerk.light(c.Perk, false) });
        close(dialog);
        self.mDataSource.unlockPerk(null, _perk.ID);
    };
    // Digits on the main row or the numpad
    var onKey = function (_event) {
        var i = _event.keyCode - (_event.keyCode >= 97 ? 97 : 49);
        if (i >= 0 && i < _chosen.length) pick(_chosen[i].Perk);
    };

    _chosen.forEach(function (c) { RandomPerk.light(c.Perk, true, true) });
    RandomPerk.dimTaken(this.mPerkTree, true);
    this.mDataSource.notifyBackendPopupDialogIsVisible(true);
    // TODO: translate the title once Rosetta supports strings in JS
    var dialog = $('.character-screen').createPopupDialog('Choose a Perk', null, null, 'random-perk-popup');

    var cards = $('<div class="random-perk-cards"/>');
    _chosen.forEach(function (c, i) {
        var card = RandomPerk.createCard(c.Perk);
        if (!_instant) card.css('opacity', 0).velocity({opacity: 1}, {duration: 300, delay: 150 + i * 150});
        card.click(function () { pick(c.Perk) });
        cards.append(card);
    });
    dialog.addPopupDialogContent(cards);
    // All the cards in one row: narrower than a tooltip's 24rem when the screen is; a card adds 2.2rem around it
    var rem = parseFloat($('html').css('font-size'));
    var width = Math.min(24, ($(window).width() / rem - 6) / _chosen.length - 2.2), parchment = width + 1.5 + 'rem';
    cards.children().css({width: width + 'rem', 'background-size': parchment + ' 100%'});
    cards.find('.top-ornament').css({width: parchment, 'background-size': parchment + ' 1.3rem'});
    dialog.find('.popup-dialog:first').css('width', Math.max(3, _chosen.length) * (width + 2.2) + 3.4 + 'rem');
    var height = Math.max.apply(null, cards.children().map(function () { return $(this).outerHeight() }).get());
    cards.children().css('min-height', height);
    dialog.find('.popup-dialog:first').centerPopupDialogWithinParent();
    dialog.addPopupDialogCancelButton(close);
    // Center the title and Cancel between the cards and the frame, which stretches with the popup
    var popup = dialog.find('.popup-dialog:first'), popupHeight = popup.outerHeight();
    popup.find('> .header').css('top', 0.1 * rem + 0.0142 * popupHeight);
    popup.find('> .footer').css('top', -0.3 * rem - 0.0122 * popupHeight);
    $(document).on('keyup', onKey);
};

RandomPerk.choices = function () {
    return MSU.getSettingValue(RandomPerk.ID, 'choices');
};

RandomPerk.createCard = function (_perk) {
    var card = $('<div class="random-perk-card"/>');
    card.append($('<div class="top-ornament"/>'));
    card.append($('<img class="icon"/>').attr('src', Path.GFX + _perk.Icon));
    card.append($('<div class="name title-font-normal font-bold font-color-ink"/>').html(_perk.Name));
    var parsed = XBBCODE.process({text: _perk.Tooltip || '', removeMisalignedTags: false, addInLineBreaks: true});
    card.append($('<div class="description description-font-small font-color-ink"/>').html(parsed.html));
    return card;
};

CharacterScreenPerksModule.prototype.enableRandomPerkButton = function (_on) {
    this.mRandomPerkButton.enableButton(_on);
    this.mRandomPerkButton.find('img').attr('src', Path.GFX + (_on ? 'ui/icons/perks.png' : 'ui/icons/random_perk_disabled.png'));
};

// Already learned perks look just like lit ones, so they fade while fate picks
RandomPerk.dimTaken = function (_tree, _on) {
    [].concat.apply([], _tree).forEach(function (p) { p.Container.toggleClass('random-perk-dim', _on && p.Unlocked) });
};

RandomPerk.light = function (_perk, _on, _chosen) {
    var look = 'random-perk-' + RandomPerk.Tune.Look;
    _perk.Container.toggleClass('random-perk-lit', _on).removeClass('random-perk-chosen random-perk-glow random-perk-background');
    if (_on && _chosen) _perk.Container.addClass('random-perk-chosen ' + look);
    _perk.Image.attr('src', Path.GFX + (_on || _perk.Unlocked ? _perk.Icon : _perk.IconDisabled));
};

RandomPerk.favored = function (_perk, _state) {
    var result = RandomPerk.Favored[_perk.ID] || 1;
    $.each(RandomPerk.FavoredWith, function (mod, with_) {
        if (_state.Mods.indexOf(mod) < 0) return;
        [with_.any, with_[_state.Weapon]].forEach(function (m) { if (m && m[_perk.ID]) result = m[_perk.ID] });
    });
    var ids = [_perk.ID].concat(_perk.PerkGroupIDs || []);
    if (_state.Wielded.some(function (w) { return (RandomPerk.Wielded[w] || []).some(function (id) { return ids.indexOf(id) >= 0 }) }))
        result += RandomPerk.WieldedBonus;
    _state.Wielded.forEach(function (w) {
        $.each(RandomPerk.FavoredWielded[w] || {}, function (id, m) { if (ids.indexOf(id) >= 0) result = Math.max(result, m) });
    });
    return result;
};

CharacterScreenPerksModule.prototype.getRandomPerkWeight = function (_perk) {
    var taken = {}, after = 1, covered = false, armed = false;
    [].concat.apply([], this.mPerkTree).forEach(function (p) {
        if (!p.Unlocked) return;
        armed = armed || RandomPerk.isWeaponPerk(p);
        covered = covered || (RandomPerk.CoveredBy[_perk.ID] || []).indexOf(p.ID) >= 0;
        after = Math.max(after, (RandomPerk.FavoredAfter[p.ID] || {})[_perk.ID] || 1);
        RandomPerk.groupsOf(p).forEach(function (g) { taken[g] = (taken[g] || 0) + 1 });
    });
    var state = RandomPerk.state(this.mDataSource.getSelectedBrother());
    var weight = 1;
    if (MSU.getSettingValue(RandomPerk.ID, 'groups')) RandomPerk.groupsOf(_perk).forEach(function (g) {
        weight += (taken[g] || 0) * RandomPerk.GroupBonus;
    });

    if (MSU.getSettingValue(RandomPerk.ID, 'special')) {
        if (!covered) weight *= after * RandomPerk.favored(_perk, state);
        weight *= (state.Special && RandomPerk.FavoredSpecial[_perk.ID] || 1);
        if (!armed) weight *= RandomPerk.FavoredBeforeWeapon[_perk.ID] || 1;
        var other = {melee: RandomPerk.Ranged, ranged: RandomPerk.Melee}[state.Style];
        if (other && RandomPerk.AnyStyle.indexOf(_perk.ID) < 0 && [_perk.ID].concat(_perk.PerkGroupIDs || []).some(function (id) { return other.indexOf(id) >= 0 })) weight /= 2;
    }

    // Passed over in the last pick: a third as likely, in the one before: half
    var rejected = state.Rejected.split(';');
    if (rejected[0].split(',').indexOf(_perk.ID) >= 0) weight /= 3;
    else if ((rejected[1] || '').split(',').indexOf(_perk.ID) >= 0) weight /= 2;
    return weight;
};

// Weights by perk id, a share's perks equal and together landing in its share of the offers
CharacterScreenPerksModule.prototype.getRandomPerkWeights = function (_candidates, _count) {
    var self = this, weights = {};
    _candidates.forEach(function (c) { weights[c.Perk.ID] = self.getRandomPerkWeight(c.Perk) });
    if (!MSU.getSettingValue(RandomPerk.ID, 'special')) return weights;
    var wielded = RandomPerk.state(this.mDataSource.getSelectedBrother()).Wielded;
    RandomPerk.Shares.forEach(function (share) {
        if (share.Wielded && wielded.indexOf(share.Wielded) < 0) return;
        var mine = Object.keys(weights).filter(function (id) { return share.Perks.some(function (p) { return id.indexOf(p) == 0 }) });
        var own = 0, total = 0;
        $.each(weights, function (id, w) { total += w; if (mine.indexOf(id) >= 0) own += w });
        if (own == 0 || own == total) return;
        // None of them in _count draws is about (1 - part) ^ _count
        var part = 1 - Math.pow(1 - share.Share, 1 / _count);
        mine.forEach(function (id) { weights[id] = (total - own) * part / (1 - part) / mine.length });
    });
    return weights;
};

RandomPerk.isWeaponPerk = function (_perk) {
    var ids = [_perk.ID].concat(_perk.PerkGroupIDs || []);
    return Object.keys(RandomPerk.Wielded).some(function (w) {
        return w != 'shield'
            && RandomPerk.Wielded[w].some(function (id) { return ids.indexOf(id) >= 0 });
    });
};

RandomPerk.groupsOf = function (_perk) {
    if (_perk.PerkGroupIDs) return _perk.PerkGroupIDs;
    var groups = RandomPerk.VanillaGroups;
    return Object.keys(groups).filter(function (g) { return groups[g].indexOf(_perk.ID) >= 0 });
};

// Kept in the brother's UI data and flags
RandomPerk.state = function (_brother) {
    return _brother.random_perk = _brother.random_perk || {Offer: '', Rejected: ''};
};

RandomPerk.save = function (_dataSource, _brother) {
    var state = RandomPerk.state(_brother);
    SQ.call(_dataSource.mSQHandle, 'onRandomPerkSave',
        [_brother[CharacterScreenIdentifier.Entity.Id], state.Offer, state.Rejected]);
};

// Weighted, without replacement
RandomPerk.sample = function (_candidates, _count, _weights) {
    var pool = _candidates.map(function (c) { return {C: c, W: _weights[c.Perk.ID]} });
    var result = [];
    while (result.length < _count) {
        var total = 0;
        pool.forEach(function (p) { total += p.W });
        var roll = Math.random() * total, i = 0;
        while (i < pool.length - 1 && (roll -= pool[i].W) >= 0) ++i;
        result.push(pool.splice(i, 1)[0].C);
    }
    return result;
};

