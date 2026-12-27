"use strict";

(function () {
    var LABELS = {
        Perks: "Навыки", "Perk Groups": "Группы навыков",
        // Dynamic Perks
        "Dynamic Perks": "Обзор навыков", "Filter by name": "Поиск по названию", Leave: "Уйти",
        // MSU
        "Mod Options": "Настройки модов", "Mod Settings": "Настройки модов",
        "Select a Mod From the List": "Выберите мод из списка",
        "Change Keybind": "Сменить клавишу", "Change Array": "Изменить список",
        "Color Picker": "Выбор цвета",
        Cancel: "Отмена", Reset: "Сбросить", Apply: "Применить", Save: "Сохранить",
        Add: "Добавить", Delete: "Удалить", Previous: "Назад", Start: "Начать"
    };
    function translate(text) {
        return LABELS.hasOwnProperty(text) ? LABELS[text] : text;
    }

    function translateTitles(proto) {
        var createDIV = proto.createDIV;
        proto.createDIV = function (parentDiv) {
            createDIV.call(this, parentDiv);
            this.mContainer.find(".name, .dpf-overview-title, .font-color-subtitle").each(function () {
                var text = $(this).text(), label = translate(text);
                if (label !== text) $(this).text(label);
            });
        };
    }
    translateTitles(CharacterScreenPerksModule.prototype);
    translateTitles(WorldTownScreenHireDialogModule.prototype);
    translateTitles(DynamicPerksOverviewScreen.prototype);

    // The game's makers of buttons and dialogs, a label or a title and a subtitle go first
    ["createTextButton", "changeButtonText", "createDialog", "createPopupDialog",
        "addPopupDialogButton"].forEach(function (name) {
        var original = $.fn[name];
        $.fn[name] = function () {
            var args = Array.prototype.slice.call(arguments);
            for (var i = 0; i < 2; i++)
                if (typeof args[i] === "string") args[i] = translate(args[i]);
            return original.apply(this, args);
        };
    });

    var showMessage = TacticalScreen.prototype.RF_showMessage;
    TacticalScreen.prototype.RF_showMessage = function (data) {
        showMessage.call(this, {
            Header: data.Header === "Paused" ? "Пауза" : data.Header,
            Subheader: data.Subheader
                && data.Subheader.replace(/^\(Press (.*) to unpause\)$/, "($1 – продолжить)")
        });
    };
})();
