"use strict";

(function () {
    var LABELS = {Perks: "Навыки", "Perk Groups": "Группы навыков"};

    [CharacterScreenPerksModule, WorldTownScreenHireDialogModule].forEach(function (module) {
        var createDIV = module.prototype.createDIV;
        module.prototype.createDIV = function (parentDiv) {
            createDIV.call(this, parentDiv);
            this.mContainer.find(".name").each(function () {
                var text = $(this).text();
                if (LABELS.hasOwnProperty(text)) $(this).text(LABELS[text]);
            });
        };
    });

    // Reforged compares the values of its settings, so only what the buttons show is changed
    var CHOICES = {
        Always: "Всегда", Never: "Никогда",
        "One Ingredient Available": "Есть хотя бы один ингредиент",
        "All Ingredients Available": "Есть все ингредиенты", Vanilla: "Как в оригинале",
        Disabled: "Отключено", Negotiation: "Переговоры", Overview: "Обзор",
        "Only New Recruits": "Только новобранцы", "On Keypress": "По нажатию клавиши", All: "Все",
        "AI Only": "Только ИИ", "Player Only": "Только игрок", None: "Ничьи", Overlay: "На поле",
        "Overlay + Tooltip": "На поле и в подсказке", Tooltip: "В подсказке", Off: "Выключено",
        "Follow Display Settings": "По общим настройкам показа",
        "Primary Attack": "Основная атака", "Best Hit Chance": "С лучшим шансом",
        Hoverable: "Отзываются на мышь", "Click-through": "Пропускают щелчки",
        Compact: "Компактный", "Skill Icons": "Значки умений", Parchment: "Пергамент",
        Beside: "Сбоку", Above: "Сверху"
    };
    var MSUEnumSetting = EnumSetting;
    window.EnumSetting = function (mod, page, setting, parentDiv) {
        MSUEnumSetting.call(this, mod, page, setting, parentDiv);
        if (mod.id !== "mod_reforged") return;
        var button = this.button, change = button.changeButtonText;
        button.changeButtonText = function (text) {
            return change.call(this, CHOICES.hasOwnProperty(text) ? CHOICES[text] : text);
        };
        button.changeButtonText(setting.value);
    };
    window.EnumSetting.prototype = MSUEnumSetting.prototype;

    var showMessage = TacticalScreen.prototype.RF_showMessage;
    TacticalScreen.prototype.RF_showMessage = function (data) {
        showMessage.call(this, {
            Header: data.Header === "Paused" ? "Пауза" : data.Header,
            Subheader: data.Subheader
                && data.Subheader.replace(/^\(Press (.*) to unpause\)$/, "($1 – продолжить)")
        });
    };
})();
