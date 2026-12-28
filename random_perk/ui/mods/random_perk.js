var RandomPerk = {
    ID: "mod_random_perk",
    // Multipliers for everyone, and on top of them for the player character and immortals
    Favored: {
        'perk.nine_lives': 3, 'perk.underdog': 3, 'perk.hackflows.flesh_on_the_bones': 2,
        'perk.rf_promised_potential': 9, 'perk.hackflows.potential_0': 9, 'perk.rf_discovered_talent': 9,
        'perk.nimble': 3, 'perk.battle_forged': 3, 'perk.brawny': 3,
        'perk.rf_poise': 3, 'perk.rf_skirmisher': 3, 'perk.rf_bulwark': 3,
        'perk.hackflows.stabilized': 3,
        // Few bros have these
        'pg.special.rf_rising_star': 2, 'pg.special.rf_gifted': 2, 'pg.special.rf_man_of_steel': 2,
        'pg.special.rf_marksmanship': 2, 'pg.special.rf_back_to_basics': 2, 'pg.special.rf_fencer': 2,
    },
    // Perks by the start of an id, together in about this share of the offers;
    // with Wielded only for a bro holding that
    Shares: [
        {Perks: ['perk.druid.'], Share: 0.5},
        {Perks: ['perk.necro.'], Share: 0.5},
        {Perks: ['perk.bard_'], Share: 0.5},
        {Perks: ['perk.fortified_mind', 'perk.rally_the_troops', 'perk.mastery.polearm', 'perk.inspiring_presence'],
            Wielded: 'banner', Share: 0.75},
    ],
    FavoredSpecial: {
        'perk.colossus': 2, 'perk.rf_survival_instinct': 2, 'perk.rf_weapon_master': 2, 'perk.dodge': 3,
        // Armor perks: 3 for everyone, 5 in total here
        'perk.nimble': 5 / 3, 'perk.battle_forged': 5 / 3, 'perk.brawny': 5 / 3,
        'perk.rf_poise': 5 / 3, 'perk.rf_skirmisher': 5 / 3, 'perk.rf_bulwark': 5 / 3,
        'perk.hackflows.stabilized': 5 / 3,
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
    // Perks and Reforged groups to tell of in Favors and Opposites
    Groups: {
        melee: [
            'perk.mastery.axe', 'perk.mastery.cleaver', 'perk.mastery.dagger', 'perk.mastery.flail',
            'perk.mastery.hammer', 'perk.mastery.mace', 'perk.mastery.polearm',
            'perk.mastery.spear', 'perk.mastery.sword', 'perk.duelist', 'perk.reach_advantage',
            'perk.shield_expert', 'perk.backstabber', 'perk.rf_between_the_eyes',
            'perk.rf_death_dealer', 'perk.rf_bolster', 'perk.rf_bully', 'perk.rf_double_strike',
            'perk.rf_feral_rage', 'perk.rf_follow_up', 'perk.rf_leverage', 'perk.rf_line_breaker',
            'perk.rf_pattern_recognition', 'perk.rf_phalanx', 'perk.rf_sweeping_strikes',
            'perk.rf_formidable_approach', 'perk.rf_bear_down', 'perk.rf_wear_them_down',
            'perk.rf_trip_artist', 'perk.rf_bloodlust',
            'perk.hackflows.full_force', 'perk.hackflows.bloody_harvest', 'pg.rf_axe', 'pg.rf_cleaver',
            'pg.rf_dagger', 'pg.rf_flail', 'pg.rf_hammer', 'pg.rf_mace', 'pg.rf_polearm',
            'pg.rf_spear', 'pg.rf_sword', 'pg.rf_shield',
        ],
        ranged: [
            'perk.mastery.bow', 'perk.mastery.crossbow', 'perk.mastery.throwing',
            'perk.legend_mastery_slings', 'perk.bullseye', 'perk.rf_entrenched',
            'perk.rf_marksmanship', 'perk.rf_nailed_it', 'perk.rf_through_the_ranks', 'pg.rf_bow',
            'pg.rf_crossbow', 'pg.rf_throwing', 'pg.rf_ranged',
        ],
        throwing: ['perk.mastery.throwing', 'pg.rf_throwing'],
        ranged_help: [
            'perk.quick_hands', 'perk.bags_and_belts', 'perk.rf_tricksters_purses', 'perk.footwork',
        ],
        area_attack: [
            'perk.rf_death_dealer', 'perk.rf_sweeping_strikes', 'perk.rf_swordmaster_reaper',
            'perk.hackflows.bloody_harvest',
        ],
        single_target: ['pg.rf_spear', 'perk.rf_double_strike', 'perk.duelist'],
        light_armor: ['perk.nimble', 'perk.rf_ghostlike'],
        medium_armor: [
            'perk.rf_poise', 'perk.rf_skirmisher',
            'perk.hackflows.stabilized', 'perk.hackflows.balance',
        ],
        heavy_armor: [
            'perk.battle_forged', 'perk.brawny', 'perk.rf_bulwark', 'perk.hackflows.full_force',
        ],
        // Area attacks are of two-handed weapons
        two_handed: [
            'perk.mastery.polearm', 'perk.reach_advantage', 'perk.rf_leverage',
            'perk.rf_long_reach', 'perk.rf_swordmaster_juggernaut', 'perk.rf_death_dealer',
            'perk.rf_sweeping_strikes', 'perk.rf_swordmaster_reaper',
            'perk.hackflows.bloody_harvest',
        ],
        shield: ['perk.shield_expert', 'perk.rf_line_breaker'],
        // By gear only
        free_hand: [],
        net: ['perk.rf_kingfisher', 'perk.rf_angler'],
        duelist: ['perk.duelist'],
        alone: ['perk.lone_wolf'],
        by_allies: [
            'perk.rf_phalanx', 'perk.rf_strength_in_numbers', 'perk.rf_exude_confidence',
            'perk.rf_shield_sergeant', 'perk.rf_entrenched', 'perk.rotation',
        ],
        never_wait: ['perk.rf_decisive'],
        wait: ['perk.rf_second_wind'],
        save_ap: ['perk.rf_vigilant'],
        spend_ap: ['perk.rf_unstoppable'],
        resolve: ['perk.fortified_mind'],
        by_resolve: ['perk.fearsome'],
        tank: ['perk.taunt', 'perk.shield_expert'],
        by_kills: ['perk.battle_flow', 'perk.hackflows.battle_flow'],
        hitpoints: ['perk.colossus'],
        by_hitpoints: ['perk.nimble'],
        cripple: ['perk.crippling_strikes'],
        execute: ['perk.coup_de_grace'],
        injure: ['perk.rf_dismemberment', 'perk.rf_mauler', 'perk.rf_bone_breaker'],
        // Reforged's Executioner is for stunned and netted enemies too
        disable: ['perk.rf_concussive_strikes', 'perk.rf_kingfisher'],
        initiative: ['perk.dodge', 'perk.relentless', 'perk.rf_skirmisher'],
        some_initiative: [
            'perk.rf_tempo', 'perk.rf_swordmaster_blade_dancer', 'perk.rf_the_rush_of_battle',
            'perk.rf_decisive', 'perk.rf_unstoppable',
        ],
        act_first: ['perk.overwhelm', 'perk.rf_calculated_strikes'],
        dodge: ['perk.dodge'],
    },
    // In a Reforged group, but good for both styles
    AnyStyle: ['perk.overwhelm'],
    // Any taken perk of the first group adds this much to the multiplier of the second one's
    Favors: [
        ['ranged', 'ranged_help', 1],
        ['resolve', 'by_resolve', 1],
        ['hitpoints', 'by_hitpoints', 1],
        ['by_hitpoints', 'hitpoints', 1],
        ['cripple', 'execute', 1],
        ['execute', 'cripple', 1],
        ['cripple', 'injure', 0.5],
        ['injure', 'cripple', 0.5],
        ['injure', 'execute', 0.5],
        ['disable', 'execute', 0.5],
        ['initiative', 'act_first', 1],
        ['some_initiative', 'act_first', 0.5],
        ['some_initiative', 'dodge', 0.5],
    ],
    // A taken perk of a group makes those of the others in its row rarer
    Opposites: [
        ['melee', 'ranged'],
        ['area_attack', 'single_target'],
        ['light_armor', 'medium_armor', 'heavy_armor'],
        ['two_handed', 'shield', 'net'],
        ['two_handed', 'duelist'],
        ['free_hand', 'shield'],
        ['alone', 'by_allies'],
        ['never_wait', 'wait'],
        ['save_ap', 'spend_ap'],
        ['tank', 'by_kills'],
        // Two-handed weapons injure well enough by themselves
        ['two_handed', 'cripple'],
    ],
    // Gear that takes a side, others may be temporary
    WieldedSides: ['two_handed', 'free_hand'],
    // Reforged lets a duelist hold a shield
    VanillaOpposites: [['two_handed', 'shield', 'duelist']],
    // Not favored for a bro of the style
    Unfavored: {ranged: ['perk.underdog']},
    // Each taken perk of a Reforged group makes the rest of the group likelier
    GroupBonus: 1,
    // Of groups and Favors together, keeps them from shaping the whole build
    MaxBonus: 2,
    // Even a perk at odds with the whole build may come
    MaxOpposition: 2,
    // Vanilla has no perk groups, these stand in; Reforged's own already pair these perks
    VanillaGroups: {
        'rp.light_armor': ['perk.nimble', 'perk.dodge', 'perk.relentless'],
        'rp.medium_armor': [
            'perk.hackflows.stabilized', 'perk.hackflows.balance', 'perk.dodge', 'perk.relentless',
        ],
        'rp.heavy_armor': ['perk.battle_forged', 'perk.brawny', 'perk.hackflows.full_force'],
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
    if (this.mRandomPerkButton) this.enableRandomPerkButton(this.canRollRandomPerk());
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
    return kept.length == Math.min(RandomPerk.choices(brother), candidates.length) ? kept : null;
};

RandomPerk.offerKey = function (_dataSource, _brother, _candidates) {
    return _dataSource.getBrotherPerkPointsSpent(_brother) + ':' + _candidates.length;
};

CharacterScreenPerksModule.prototype.isRandomPerkCandidate = function (_perk) {
    return this.isPerkUnlockable(_perk);
};

CharacterScreenPerksModule.prototype.canRollRandomPerk = function () {
    return this.getRandomPerkCandidates().length > 0;
};

CharacterScreenPerksModule.prototype.getRandomPerkCandidates = function () {
    var result = [];
    if (!this.mPerkTree || !this.mDataSource.isInStashMode()) return result;
    for (var row = 0; row < this.mPerkTree.length; ++row) {
        var len = this.mPerkTree[row].length;
        for (var i = 0; i < len; ++i) {
            var perk = this.mPerkTree[row][i];
            if (!perk.Container || perk.Unlocked || !this.isRandomPerkCandidate(perk)) continue;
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
    var count = Math.min(RandomPerk.choices(brother), candidates.length);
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

CharacterScreenPerksModule.prototype.takeRandomPerkCard = function (_card) {
    if (_card.Perk) this.mDataSource.unlockPerk(null, _card.Perk.ID);
};

// TODO: translate it once Rosetta supports strings in JS
RandomPerk.Title = 'Choose a Perk';

// A card may have no perk, for the mods adding to them
CharacterScreenPerksModule.prototype.showRandomPerkCards = function (_chosen, _instant) {
    var self = this;
    var withPerks = _chosen.filter(function (c) { return c.Perk });
    var close = function (_dialog) {
        $(document).off('keyup', onKey);
        RandomPerk.dimTaken(self.mPerkTree, false);
        _dialog.destroyPopupDialog();
        self.mDataSource.notifyBackendPopupDialogIsVisible(false);
        if (self.mRandomPerkButton) self.enableRandomPerkButton(self.canRollRandomPerk());
    };
    var pick = function (_card) {
        if (_card.Perk) {
            var brother = self.mDataSource.getSelectedBrother();
            var state = RandomPerk.state(brother);
            var others = withPerks.filter(function (c) { return c !== _card });
            state.Rejected = others.map(function (c) { return c.Perk.ID }).join(',') + ';' + state.Rejected.split(';')[0];
            state.Offer = '';
            RandomPerk.save(self.mDataSource, brother);
        }
        withPerks.forEach(function (c) { RandomPerk.light(c.Perk, false) });
        close(dialog);
        self.takeRandomPerkCard(_card);
    };
    // Digits on the main row or the numpad
    var onKey = function (_event) {
        var i = _event.keyCode - (_event.keyCode >= 97 ? 97 : 49);
        if (i >= 0 && i < _chosen.length) pick(_chosen[i]);
    };

    withPerks.forEach(function (c) { RandomPerk.light(c.Perk, true, true) });
    RandomPerk.dimTaken(this.mPerkTree, true);
    this.mDataSource.notifyBackendPopupDialogIsVisible(true);
    var dialog = $('.character-screen').createPopupDialog(RandomPerk.Title, null, null, 'random-perk-popup');

    var cards = $('<div class="random-perk-cards"/>');
    _chosen.forEach(function (c, i) {
        var card = RandomPerk.createCard(c);
        if (!_instant) card.css('opacity', 0).velocity({opacity: 1}, {duration: 300, delay: 150 + i * 150});
        card.click(function () { pick(c) });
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

RandomPerk.choices = function (_brother) {
    return MSU.getSettingValue(RandomPerk.ID, 'choices');
};

RandomPerk.createCard = function (_card) {
    var card = $('<div class="random-perk-card"/>'), perk = _card.Perk;
    card.append($('<div class="top-ornament"/>'));
    if (!perk) return card;
    card.append($('<img class="icon"/>').attr('src', Path.GFX + perk.Icon));
    card.append($('<div class="name title-font-normal font-bold font-color-ink"/>').html(perk.Name));
    var parsed = XBBCODE.process({text: perk.Tooltip || '', removeMisalignedTags: false, addInLineBreaks: true});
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
    if ((RandomPerk.Unfavored[_state.Style] || []).indexOf(_perk.ID) >= 0) return 1;
    var ids = [_perk.ID].concat(_perk.PerkGroupIDs || []);
    var result = Math.max.apply(null, ids.map(function (id) { return RandomPerk.Favored[id] || 1 }));
    $.each(RandomPerk.FavoredWith, function (mod, with_) {
        if (_state.Mods.indexOf(mod) < 0) return;
        [with_.any, with_[_state.Weapon]].forEach(function (m) { if (m && m[_perk.ID]) result = m[_perk.ID] });
    });
    if (_state.Wielded.some(function (w) { return (RandomPerk.Wielded[w] || []).some(function (id) { return ids.indexOf(id) >= 0 }) }))
        result += RandomPerk.WieldedBonus;
    _state.Wielded.forEach(function (w) {
        $.each(RandomPerk.FavoredWielded[w] || {}, function (id, m) { if (ids.indexOf(id) >= 0) result = Math.max(result, m) });
    });
    return result;
};

CharacterScreenPerksModule.prototype.getRandomPerkWeight = function (_perk) {
    var covered = false, armed = false, unlocked = [];
    [].concat.apply([], this.mPerkTree).forEach(function (p) {
        if (!p.Unlocked) return;
        unlocked.push(p);
        armed = armed || RandomPerk.isWeaponPerk(p);
        covered = covered || (RandomPerk.CoveredBy[_perk.ID] || []).indexOf(p.ID) >= 0;
    });
    var state = RandomPerk.state(this.mDataSource.getSelectedBrother());
    var special = MSU.getSettingValue(RandomPerk.ID, 'special'), bonus = 0, opposed = 0;
    if (MSU.getSettingValue(RandomPerk.ID, 'groups')) {
        var groups = RandomPerk.groupsOf(_perk);
        bonus = RandomPerk.GroupBonus * unlocked.filter(function (p) {
            return RandomPerk.groupsOf(p).some(function (g) { return groups.indexOf(g) >= 0 });
        }).length;
    }
    if (special) {
        var sides = state.Wielded.filter(function (w) {
            return RandomPerk.WieldedSides.indexOf(w) >= 0;
        }).concat(state.Style);
        opposed = RandomPerk.opposition(_perk, unlocked, sides);
        if (!covered) bonus += RandomPerk.favorOf(_perk, unlocked);
    }

    var weight = 1 + Math.min(bonus, RandomPerk.MaxBonus);
    weight /= 1 + Math.min(opposed, RandomPerk.MaxOpposition);
    if (special) {
        if (!covered) weight *= RandomPerk.favored(_perk, state);
        weight *= (state.Special && RandomPerk.FavoredSpecial[_perk.ID] || 1);
        if (!armed) weight *= RandomPerk.FavoredBeforeWeapon[_perk.ID] || 1;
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

RandomPerk.isIn = function (_perk, _group) {
    var isStyle = _group == 'melee' || _group == 'ranged';
    if (isStyle && RandomPerk.AnyStyle.indexOf(_perk.ID) >= 0) return false;
    var ids = [_perk.ID].concat(_perk.PerkGroupIDs || []);
    return ids.some(function (id) { return RandomPerk.Groups[_group].indexOf(id) >= 0 });
};

RandomPerk.isHybrid = function (_taken) {
    return _taken.some(function (p) { return p.ID == 'perk.rf_hybridization' });
};

RandomPerk.favorOf = function (_perk, _taken) {
    return RandomPerk.Favors.reduce(function (sum, f) {
        var favors = RandomPerk.isIn(_perk, f[1])
            && _taken.some(function (p) { return RandomPerk.isIn(p, f[0]) });
        return favors ? sum + f[2] : sum;
    }, 0);
};

// How many more taken perks are against this one than on its side, by the worst row;
// at least one if the bro's skills or gear are on another side
RandomPerk.opposition = function (_perk, _taken, _sides) {
    var rows = RandomPerk.Opposites, hybrid = RandomPerk.isHybrid(_taken);
    if (!_perk.PerkGroupIDs) rows = rows.concat(RandomPerk.VanillaOpposites);
    return rows.reduce(function (worst, row) {
        if (hybrid && row[0] == 'melee') return worst;
        var isOn = function (_p) {
            return row.filter(function (g) { return RandomPerk.isIn(_p, g) })[0];
        };
        var side = isOn(_perk), against = 0;
        if (!side) return worst;
        _taken.forEach(function (p) {
            var its = isOn(p);
            // Melee bros throw too
            if (its && !RandomPerk.isIn(p, 'throwing')) against += its == side ? -1 : 1;
        });
        if (_sides.some(function (s) { return s != side && row.indexOf(s) >= 0 }))
            against = Math.max(against, 1);
        return Math.max(worst, against);
    }, 0);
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

