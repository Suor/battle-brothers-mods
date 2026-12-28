// mode: campaign seed=bbtest-battle fresh=0
// mods: mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_msu[default]==1.9.0 mod_dynamic_perks[default]==0.5.1 mod_upd[default]==0.1.2
//       mod_nested_tooltips[default]==0.5.7
// langs: ru
// needs: ui

// MSU and what else Reforged requires, without Reforged itself

// What's left of English after tags, names of mods and keys
local markup = regexp("\\[[^\\]]*\\]|<[^>]*>|MSU|Dynamic Perks|Nested Tooltips|Modding Standards"
    + "|GitHub|Nexus ?Mods|Squirrel|JavaScript|'Shift'|\\[DP\\]");
local english = regexp("[A-Za-z][A-Za-z]+");
local function untranslated(_strs) {
    return _strs.filter(function (_, s) {
        for (local m; (m = markup.search(s)) != null;) s = s.slice(0, m.begin) + s.slice(m.end);
        return english.search(s) != null;
    });
}

test("settings are Russian", function (t) {
    foreach (id in ["mod_msu", "mod_dynamic_perks", "mod_nested_tooltips"]) {
        if (!(id in ::MSU.System.ModSettings.Panels)) continue;
        local strs = [];
        foreach (page in ::MSU.System.ModSettings.Panels[id].getUIData([]).pages) {
            strs.push(page.name);
            foreach (setting in page.settings) foreach (key in ["name", "description"])
                if (key in setting) strs.push(setting[key]);
        }
        t.eq(untranslated(strs), [], id);
    }
});

test("vanilla perks described by Unified Perk Descriptions are Russian", function (t) {
    local strs = [];
    foreach (perk in ::Const.Perks.LookupMap) strs.extend([perk.Name, perk.Tooltip]);
    t.eq(untranslated(strs), []);
    local passive = "[u]Пассивные эффекты:[/u]";
    t.eq(strs.filter(@(_, s) s.find(passive) != null).len() > 0, true);
});

test("categories MSU makes of a weapon's types are Russian", function (t) {
    local types = ::Const.Items.WeaponType;
    local shown = function (_name, _types) {
        local item = ::new("scripts/items/weapons/" + _name);
        item.setWeaponType(_types);
        return ::Rosetta._(item.getCategories());
    }
    t.eq(shown("arming_sword", types.Sword), "Меч, одноручное");
    t.eq(shown("greatsword", types.Polearm), "Древковое оружие, двуручное");
    t.eq(shown("light_crossbow", types.Crossbow), "Арбалет, двуручное");
    // Their order is of a table
    local two = shown("arming_sword", types.Sword | types.Dagger);
    t.eq([two == "Меч/кинжал, одноручное", two == "Кинжал/меч, одноручное"].find(true) != null,
        true, two);
    local three = shown("greatsword", types.Sword | types.Axe | types.Throwing);
    t.eq(untranslated([three]), []);
    t.eq(split(three, "/").len(), 3, three);
});

test("labels of MSU's settings screen are Russian", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    local screen = "Screens.ModSettingsScreen.mContainer";
    yield t.untilJs(screen + ".find('.button-1-text-font, .label').length > 0");
    t.eq(t.js(screen + ".text().match(/Cancel|Reset|Apply|Save|Select a Mod|Mod Settings/g)"),
        null);
});

test("dialogs of MSU's settings are Russian", function (t) {
    local page = ::Rosetta.msu.ModSettings.addPage("tale", "Сказ");
    page.addArraySetting("tale_array", ["а"], "Список");
    page.addColorPickerSetting("tale_color", "1,2,3,1.0", "Цвет");
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs("Screens.ModSettingsScreen.mOrderedPanels.length > 0");
    // Text of the dialog the setting of this class opens, by its own way
    t.js("window.taleDialog = function (mod, cls, open) { var s = Screens.ModSettingsScreen;"
        + "var panel = s.getPanel(mod), found; s.switchToPanel(panel);"
        + "panel.pages.forEach(function (page) { if (found) return; s.switchToPage(panel, page);"
        + "  found = s.mActiveSettings.filter(function (x) { return x instanceof cls; })[0]; });"
        + "found[open](); var dialog = $('.msu-settings-screen .popup-dialog');"
        + "var ret = [dialog.find('.title').first().text()].concat("
        + "  dialog.find('.label').map(function () { return $(this).text(); }).get()"
        + "  .filter(function (x) { return /[A-Za-z]{3}|[А-я]{4}/.test(x); }));"
        + "s.destroyPopupDialog(); return ret; }, 0");
    t.eq(t.js("taleDialog('mod_rosetta', ArraySetting, 'createPopup')"),
        ["Изменить список", "Удалить", "Отмена", "Добавить"]);
    t.eq(t.js("taleDialog('mod_rosetta', ColorPickerSetting, 'createColorPickerPopup')[0]"),
        "Выбор цвета");
    t.eq(t.js("taleDialog('mod_msu', KeybindSetting, 'createPopup')[0]"), "Сменить клавишу");
});

test("labels of the overview of perks are Russian", function (t) {
    t.eq(t.js("(function () { var s = new DynamicPerksOverviewScreen(); s.createDIV($('<div/>'));"
        + "return s.mContainer.text().match(/[A-Za-z][A-Za-z ]+/g); })()"), null);
});

// MSU shows them after asking GitHub, here it gets the answer at once
test("MSU's popup of updates is Russian", function (t) {
    t.js("window.talePopup = new MSUPopup(); talePopup.create($('<div/>'));"
        + "window.taleShow = function (mods) { var popup = MSU.Popup; MSU.Popup = talePopup;"
        + "talePopup.setState = function () {}; Screens.MSUConnection.showModUpdates(mods);"
        + "MSU.Popup = popup; }");
    t.js("taleShow({mod_a: {}, mod_b: {UpdateInfo: {name: 'Мод', updateType: 'MINOR',"
        + "currentVersion: '1.0.0', availableVersion: '1.2.0', sources: {}, isNew: true,"
        + "changes: 'Новое'}}})");
    t.eq(t.js("talePopup.mTitle.text()"), "Сообщения модов");
    t.eq(t.js("talePopup.mSmallContainerInfo.html()"), "Модов проверено: 2<br>Обновлений: 1");
    t.eq(t.js("talePopup.mContainer.find('.msu-mod-version-info').html()"),
        "1.0.0 =&gt; 1.<span style=\"color:red;\">2.0</span> (доступно обновление)");
    local notes = "talePopup.mContainer.find('.msu-mod-info-container').children()"
        + ".eq(2).text()";
    local click = "talePopup.mContainer.find('.msu-mod-info-container').click(), 0";
    t.eq(t.js(notes), "Скрыть список изменений");
    t.js(click);
    t.eq(t.js(notes), "Показать список изменений");
    t.js(click);
    t.eq(t.js(notes), "Скрыть список изменений");
});

test("a message of a mod and the button to quit are Russian", function (t) {
    t.js("window.talePopup = new MSUPopup(); talePopup.create($('<div/>'));"
        + "talePopup.addMessage({modName: 'Мод', text: 'Ошибка'}); talePopup.setForceQuit(true)");
    t.eq(t.js("talePopup.mListScrollContainer.text()"), "МодОшибка");
    t.eq(t.js("talePopup.mOkButton.findButtonText().text()"), "Выйти из игры");
});
