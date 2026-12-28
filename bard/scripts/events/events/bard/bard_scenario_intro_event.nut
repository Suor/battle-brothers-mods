this.bard_scenario_intro_event <- this.inherit("scripts/events/event", {
    m = {
        Town = null
    },
    function create() {
        this.m.ID = "event.bard_scenario_intro";
        this.m.IsSpecial = true;
        this.m.Screens.push({
            ID = "A",
            Text = "[img]gfx/ui/events/event_06.png[/img]It had been such a good night. %bard% blew the horn, the whole tavern of %townname% roared along, and %barbarian% had just beaten the miller at arm wrestling for the third time. Then %bard% made up a verse about the miller's wife.\n\nNobody recalls who threw the first mug. %brawler% swears it was not him, though he limps the worst of you all. What you do recall is the door, the snow behind it, and the innkeeper listing the broken benches.%SPEECH_ON%And don't come back till you've something better to sing about!%SPEECH_OFF%%wildman% spits out a tooth, not his own, and laughs. The purse is light, the heads are heavy, and word of tonight will be all over the north by noon. Well then. Folk pay for swords, and swords make for songs.",
            Image = "",
            Banner = "",
            List = [],
            Characters = [],
            Options = [{
                Text = "Let's go and earn ourselves a better song.",
                getResult = @(_event) 0
            }],
            function start(_event) {
                this.Banner = "ui/banners/" + ::World.Assets.getBanner() + "s.png";
            }
        });
    }

    function onUpdateScore() {}

    function onPrepare() {
        this.m.Title = "The Merry Band";
    }

    function onPrepareVariables(_vars) {
        local bros = ::World.getPlayerRoster().getAll();
        foreach (i, name in ["bard", "barbarian", "brawler", "wildman"])
            _vars.push([name, bros[i].getName()]);
        local here = ::World.State.getPlayer().getTile(), dist = 9999, town = null;
        foreach (s in ::World.EntityManager.getSettlements()) {
            local d = s.getTile().getDistanceTo(here);
            if (d >= dist) continue;
            dist = d;
            town = s;
        }
        _vars.push(["townname", town.getNameOnly()]);
    }
});
