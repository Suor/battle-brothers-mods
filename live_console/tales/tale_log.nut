// mode: menu
// needs: ui

test("the page reads the game's log as coui://log.html, as live.py --watch does", function (t) {
    ::logInfo("live console tale");
    t.eq(t.js(@"(function () {
        var x = new XMLHttpRequest();
        x.open('GET', 'coui://log.html', false);
        x.send(null);
        return x.responseText.split('<div class=""text"">live console tale</div>').length - 1;
    })()"), 1);
});
