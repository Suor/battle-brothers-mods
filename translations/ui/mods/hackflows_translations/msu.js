"use strict";

// With numbers or tags inside, js pairs are for whole texts only
(function () {
    var popup = MSUPopup.prototype;
    var addListContent = popup.addListContent;
    popup.addListContent = function (content) {
        content.find(".msu-mod-version-info").html(function (_, html) {
            return html.replace("(Update Available)", "(доступно обновление)");
        });
        addListContent.call(this, content);
    };
    var setSmallContainerInfo = popup.setSmallContainerInfo;
    popup.setSmallContainerInfo = function (content) {
        setSmallContainerInfo.call(this, content.replace(
            /^(\d+) mods? checked<br>(\d+) updates?$/, "Модов проверено: $1<br>Обновлений: $2"));
    };
})();
