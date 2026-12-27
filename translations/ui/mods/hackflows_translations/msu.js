"use strict";

(function () {
    var LABELS = {
        "Mod Options": "Настройки модов", "Mod Settings": "Настройки модов",
        "Select a Mod From the List": "Выберите мод из списка",
        "Change Keybind": "Сменить клавишу", "Change Array": "Изменить список",
        "Color Picker": "Выбор цвета",
        Cancel: "Отмена", Reset: "Сбросить", Apply: "Применить", Save: "Сохранить",
        Add: "Добавить", Delete: "Удалить", Previous: "Назад", Start: "Начать",
        // The popup
        "Info Popup": "Сообщения модов", "Quit Game": "Выйти из игры",
        "Click to show patch notes": "Показать список изменений",
        "Click to hide patch notes": "Скрыть список изменений"
    };
    function translate(text) {
        return LABELS.hasOwnProperty(text) ? LABELS[text] : text;
    }
    function translateIn(element) {
        var text = element.text(), label = translate(text);
        if (label !== text) element.text(label);
    }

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

    var popup = MSUPopup.prototype;
    var createDIV = popup.createDIV;
    popup.createDIV = function (parentDiv) {
        createDIV.call(this, parentDiv);
        translateIn(this.mTitle);
    };
    var setForceQuit = popup.setForceQuit;
    popup.setForceQuit = function (force) {
        setForceQuit.call(this, force);
        translateIn(this.mOkButton.findButtonText());
    };
    var addListContent = popup.addListContent;
    popup.addListContent = function (content) {
        content.find(".msu-mod-version-info").html(function (_, html) {
            return html.replace("(Update Available)", "(доступно обновление)");
        });
        var notes = content.children(".description-font-normal").first();
        translateIn(notes);
        // After MSU's own handler, which sets it in English
        content.click(function () { translateIn(notes); });
        addListContent.call(this, content);
    };
    var setSmallContainerInfo = popup.setSmallContainerInfo;
    popup.setSmallContainerInfo = function (content) {
        setSmallContainerInfo.call(this, content.replace(
            /^(\d+) mods? checked<br>(\d+) updates?$/, "Модов проверено: $1<br>Обновлений: $2"));
    };
})();
