// mode: menu
// mods: mod_AC@dev mod_msu stdlib@dev
// langs: ru

test("ru: Unleash names the companion in Russian", function (t) {
    t.eq(::Rosetta.translate("Unleash Bear"), "Выпустить: Мишка");
});

test("ru: a recipe's title follows the companion's name", function (t) {
    t.eq([::Rosetta.translate("Bear the Wolf"), ::Rosetta.translate("Bear the Dreadwolf")], ["Мишка Волк", "Мишка Ужасный Волк"]);
});

test("ru: a corpse's tooltip agrees with the companion's name", function (t) {
    local tr = @(n) ::Rosetta.translate(n + " был убит здесь.");
    t.eq(["Bruno" "Bullet" "Echo" "Twilight" "Bear the Wolf"].map(tr), [
        "Бруно был убит здесь." "Пуля была убита здесь." "Эхо было убито здесь."
        "Сумерки были убиты здесь." "Мишка Волк был убит здесь."]);
});

test("ru: the results screen's companion tooltips", function (t) {
    local color = "[color=" + ::Const.UI.Color.PositiveValue + "]+";
    local gain = @(n, name) color + n + "[/color] " + name;
    local tr = @(s) ::Rosetta.translate(s);
    t.eq([tr("Leveled Up"), tr("This companion has reached level 11."), tr("Attributes Raised"),
        tr(gain(3, "Hitpoints")), tr(gain(2, "Melee Defense"))],
        ["Новый уровень", "Спутник достиг 11-го уровня.", "Рост характеристик",
        gain(3, "к очкам здоровья"), gain(2, "к защите в ближнем бою")]);

    local n = "[color=" + ::Const.UI.Color.NegativeValue + "]12[/color]";
    t.eq([tr("Dealt " + n + " damage to hitpoints"), tr("Dealt " + n + " damage to armor"),
        tr("Received " + n + " hitpoint damage"), tr("Received " + n + " armor damage")],
        ["Нанесено " + n + " урона здоровью", "Нанесено " + n + " урона броне",
        "Получено " + n + " урона здоровью", "Получено " + n + " урона броне"]);
});
