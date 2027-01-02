// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.1
// langs: ru
// needs: worldgen

local texts = @(_tooltip) _tooltip.filter(@(_, e) "text" in e).map(@(e) e.text);
local function having(_tooltip, _part) {
    return texts(_tooltip).filter(@(_, s) s.find(_part) != null);
}
local function skill(_script) {
    local s = ::new("scripts/skills/" + _script);
    ::World.getPlayerRoster().getAll()[0].getSkills().add(s);
    return s;
}
local red = @(_s) ::MSU.Text.colorNegative(_s);

test("the game's row of the smoke bomb gives way to Reforged's", function (t) {
    local tip = skill("actives/throw_smoke_bomb_skill").getTooltip();
    t.eq(having(tip, "Увеличивает защиту").len(), 0);
    t.eq(having(tip, "Increases").len(), 0);
});

test("the game's row of a cleaver's bleeding gives way to Reforged's", function (t) {
    local tip = skill("actives/cleave").getTooltip();
    t.eq(having(tip, "урона здоровью за ход").len(), 0);
    t.eq(having(tip, "bleeding damage").len(), 0);
});

test("an ambition tells its renown once", function (t) {
    local tip = ::new("scripts/ambitions/ambitions/have_y_renown_ambition").getButtonTooltip();
    t.eq(tip.filter(@(_, e) e.id == 6).len(), 1);
    t.eq(having(tip, "Ваша известность").len(), 0);
});

test("titles of Reforged's names are Russian", function (t) {
    foreach (key in ["KnightNames", "RF_KnightAnointedNames"]) {
        t.eq(::Const.Strings[key].filter(@(_, n) n.find("Sir") != null), []);
    }
    t.eq(::Const.Strings.SouthernNamesLast.find("Ibn Хасан"), null);
    // The names Reforged adds are translated too, "Al-Munir"
    local latin = regexp("[A-Za-z]");
    foreach (key in ["SouthernNamesLast", "SouthernOfficerTitles", "KnightNames"])
        t.eq(::Const.Strings[key].filter(@(_, n) latin.search(n) != null), [], key);
    t.eq(::Const.Strings.RF_KnightAnointedNames.filter(@(_, n) n.find("Лорд ") != 0), []);
    t.eq(::Const.Strings.BanditLeaderNames.find("Разбойный барон"), null);
});

// MSU leaves a zero without a color
test("a bro's attributes are Russian at zero too", function (t) {
    local bro = t.roster()[0];
    bro.getItems().clear();
    local own = bro.getBaseProperties(), now = bro.getCurrentProperties();
    own.MeleeDefense = now.MeleeDefense = 0;
    now.OffensiveReachIgnore = now.DefensiveReachIgnore = 0;
    local rows = @(_id) texts(::TooltipEvents.getBaseAttributesTooltip(bro.getID(), _id, null))
        .map(::Rosetta._);
    t.eq(rows("character-stats.MeleeDefense"), ["Базовое значение: 0", "Модификатор: 0"]);
    t.eq(rows("Concept.Reach").filter(@(_, s) s.find("Игнорируется при ") != null).len(), 2);
});

// Reforged puts them into HTML, which patterns don't have
test("headers of attribute ranges and unknown foes are Russian", function (t) {
    local div = @(_s) "<div class='attributePredictionHeader'>" + _s + "</div>";
    local span = @(_s) "<span style=\"color:#8f1e1e\">" + _s + "</span>";
    local max = ::Const.XP.MaxLevelWithPerkpoints;
    local parse = @(_s) ::Reforged.Mod.Tooltips.parseString(_s);
    t.eq(parse(div("Projection of this character's [base|Concept.BaseAttribute]"
            + " [attributes|Concept.CharacterAttribute] at [level|Concept.Level] " + max
            + " including the effects of traits and"
            + " [permanent injuries|Concept.InjuryPermanent].")),
        parse(div("Прогноз [базовых|Concept.BaseAttribute]"
            + " [характеристик|Concept.CharacterAttribute] персонажа на [уровне|Concept.Level] "
            + max + " с учётом черт и [увечий|Concept.InjuryPermanent].")));
    t.eq(::Rosetta._(div("Base Attribute Ranges for this Background:") + "<i>1</i>"),
        div("Базовые диапазоны характеристик для этой предыстории:") + "<i>1</i>");
    // In a combat dialog and in a location's tooltip
    foreach (red in [span, ::MSU.Text.colorNegative.bindenv(::MSU.Text)])
        t.eq([red("An unknown unit") + " of Дом", red("An unknown") + " Волк",
                red("Много unknown units") + " of Дом", red("Много unknown") + " Волки"]
                .map(::Rosetta._),
            [red("Неизвестный боец") + ": Дом", red("Неизвестный противник") + ": Волк",
                red("Много неизвестных бойцов") + ": Дом", red("Много неизвестных") + ": Волки"]);
    t.eq(::Rosetta._(span("Unknown garrison")), span("Неизвестный гарнизон"));
    local other = "Slain by unknown attackers of the north";
    t.eq(::Rosetta._(other), other);
});

test("a line of Whirling Death in the battle log doesn't take other ones", function (t) {
    local bro = "[color=#1e468f]Бруно[/color] ";
    t.eq([bro + "has Whirling Death" bro + "has Foo"].map(::Rosetta._),
        [bro + "под эффектом 'Вихрь смерти'" bro + "has Foo"]);
});

test("the battle log tells whom a command is given to", function (t) {
    local name = @(_s) "[color=#1e468f]" + _s + "[/color]";
    t.eq(::Rosetta._(name("Бруно") + " uses Command on " + name("Ханс")),
        name("Бруно") + " использует умение 'Приказ' на союзнике " + name("Ханс"));
});

test("chances at a tile name the skills in Russian", function (t) {
    local link = @(_s) ::Reforged.NestedTooltips.getNestedSkillName(
        ::new("scripts/skills/actives/" + _s), "entityId:7");
    local hit = ::MSU.Text.colorPositive("45%"), blow = ::MSU.Text.colorNegative("30%");
    local slash = link("slash"), stab = link("stab");
    t.eq([
        hit + " with " + slash
        blow + " with " + stab + " (next turn)"
        hit + " with " + slash + ", " + blow + " with " + stab
        hit + " with " + slash + ", " + blow + " with " + stab + " (next turn)"
        hit + " with [swords|Concept.Reach]"
    ].map(::Rosetta._), [
        hit + " умением " + slash
        blow + " умением " + stab + " (в следующий ход)"
        hit + " умением " + slash + ", " + blow + " умением " + stab
        hit + " умением " + slash + ", " + blow + " умением " + stab + " (в следующий ход)"
        hit + " with [swords|Concept.Reach]"
    ]);
});

test("the last visit to a town is Russian, with news and without", function (t) {
    local town = ::World.EntityManager.getSettlements()[0];
    local today = ::World.getTime().Days;
    local visit = function (_ago, _news) {
        town.getFlags().set("RF_LastVisitDay", today - _ago);
        town.m.RF_LastVisitContracts.clear();
        town.m.RF_LastVisitSituations = _news;
        return ::Rosetta._(town.RF_getLastVisitInfoTooltip()[0].text);
    };
    local days = [0, 1, 2, 4, 6, 9];
    local ru = ["сегодня", "вчера", "пару дней назад", "несколько дней назад",
        "около недели назад", "очень давно"];
    t.eq(days.map(@(d) visit(d, [])), ru.map(@(s) "Вы были там " + s));
    local news = [::new("scripts/entity/world/settlements/situations/well_supplied_situation")];
    t.eq(days.map(@(d) visit(d, news)), ru.map(@(s) "Вы были там " + s + " и заметили"));
});

test("rows Reforged glues for monsters' skills are Russian", function (t) {
    local latin = regexp("[A-Za-z][A-Za-z]");
    foreach (script in ["actives/throw_golem_skill", "actives/merge_golem_skill",
            "actives/kraken_devour_skill", "actives/corpse_explosion_skill",
            "actives/tail_slam_skill", "actives/miasma_skill", "actives/horror_skill",
            "actives/shieldwall", "effects/gruesome_feast_effect",
            "effects/rf_between_the_eyes_effect"]) {
        // As links in Reforged's tooltips show them
        local s = ::new("scripts/skills/" + script);
        s.setContainer(::MSU.getDummyPlayer().getSkills());
        local rows = texts(::Rosetta.translateTooltip(s.getTooltip()));
        t.eq(rows.filter(@(_, r) latin.search(::std.Re.replace(r, "\\[[^\\]]*\\]", "")) != null), [],
            script);
    }
    // The dummy has no size
    local type = ::Const.EntityType.SandGolem;
    local one = ::Const.Strings.EntityName[type], many = ::Const.Strings.EntityNamePlural[type];
    local spawn = "Will reduce your size and spawn one ";
    t.eq([
        spawn + "medium and two small " + many + " adjacent to you"
        spawn + "small " + one + " adjacent to you"
    ].map(::Rosetta._), [
        "Уменьшает размер персонажа и порождает рядом одного среднего и двух маленьких ифритов"
        "Уменьшает размер персонажа и порождает рядом одного маленького: Ифрит"
    ]);
});
