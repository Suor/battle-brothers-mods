local Songs = ::Bard.Origin.Songs;

this.bard_tavern_event <- this.inherit("scripts/events/event", {
    m = {
        Tavern = null
    },
    function create() {
        this.m.ID = "event.bard_tavern";
        this.m.Title = "In the tavern...";
        this.m.IsSpecial = true;
        this.m.Screens.push({
            ID = "Song",
            Text = "[img]gfx/ui/events/event_04.png[/img]{%bard% climbs onto a table and starts to sing of the company. There are more foes in it than you remember, and all of them are taller. By the last verse the patrons stamp along so hard that the mugs jump, and coins rain onto the boards. | The talk dies down as %bard% begins. The song has the company in it, and blood, and a goat for some reason. The goat is a success. Coins fly from every corner of the tavern. | %bard% sings, and even the innkeeper stops wiping the same mug. When it is over, the patrons bang on the tables and throw coins.}\n\nYou count %coins% crowns.",
            Image = "",
            List = [],
            Characters = [],
            Options = [{
                Text = "We'll take the coins.",
                function getResult(_event) {
                    ::World.Assets.addMoney(_event.getCoins());
                    return 0;
                }
            }, {
                Text = "A round for everyone!",
                getResult = @(_event) "Round"
            }],
            function start(_event) {
                _event.countSong();
                this.Characters.push(::Bard.getSinger().getImagePath());
            }
        });
        this.m.Screens.push({
            ID = "Round",
            Text = "[img]gfx/ui/events/event_26.png[/img]You sweep the coins off the table and into the innkeeper's hands. The tavern roars. Strangers hug your men, your men hug strangers, and somebody asks %bard% for one more.",
            Image = "",
            List = [],
            Characters = [],
            Options = [{
                Text = "To friends!",
                getResult = @(_event) 0
            }],
            start = @(_event) this.List = _event.pourRound()
        });
        this.m.Screens.push({
            ID = "Brawl",
            Text = "[img]gfx/ui/events/event_06.png[/img]{%SPEECH_START%We've heard that one!%SPEECH_OFF%A mug hits the wall by %bard%'s head. %bard% answers with a verse about whoever threw it, and it is a good verse, which only makes things worse. | %bard% gets through a verse and a half before somebody finishes the line for him, with his own words and none of them kind. One of your men gets up to discuss it.} Then the benches fly.\n\nWhen it is over you are out in the street, and the innkeeper is counting the damage aloud.",
            Image = "",
            List = [],
            Characters = [],
            Options = [{
                Text = "Next time we need a new song.",
                getResult = @(_event) 0
            }],
            function start(_event) {
                _event.countSong();
                this.List = _event.brawl();
            }
        });
    }

    function setTavern(_tavern) {
        this.m.Tavern = _tavern;
    }

    // Songs sung here since the last battle won
    function getSung() {
        local flags = this.m.Tavern.getSettlement().getFlags();
        return flags.has("BardSung")
            && flags.getAsInt("BardSungAt") == ::World.Flags.getAsInt("BardBattlesWon")
            ? flags.getAsInt("BardSung") : 0;
    }

    function countSong() {
        local flags = this.m.Tavern.getSettlement().getFlags(), sung = this.getSung();
        flags.set("BardSung", sung + 1);
        flags.set("BardSungAt", ::World.Flags.getAsInt("BardBattlesWon"));
    }

    function getBrawlChance() {
        local sung = this.getSung();
        return sung == 0 ? 0
            : ::Math.min(Songs.BrawlMax, Songs.Brawl + Songs.BrawlMore * (sung - 1));
    }

    function getCoins() {
        return Songs.Coins * this.m.Tavern.getSettlement().getSize()
            + Songs.CoinsPerLevel * ::Bard.getSinger().getLevel();
    }

    function getHost() {
        return ::World.FactionManager.getFaction(this.m.Tavern.getSettlement().getFaction());
    }

    function changeRelation(_change, _reason) {
        this.getHost().addPlayerRelation(_change, _reason);
        return {id = 10, icon = "ui/icons/relations.png",
            text = "Your relations to " + this.getHost().getName()
                + (_change > 0 ? " improve" : " suffer")};
    }

    function pourRound() {
        local list = [this.changeRelation(Songs.RoundRelation, "Bought everyone a round")];
        // The patrons have paid for it
        ::World.Assets.addMoney(this.m.Tavern.getDrinkPrice());
        foreach (row in this.m.Tavern.getDrinkResult().Result)
            list.push({id = 10, icon = row.Icon, text = row.Text});
        return list;
    }

    function brawl() {
        local list = [this.changeRelation(Songs.BrawlRelation, "You started a brawl in the tavern")];
        local bros = ::World.getPlayerRoster().getAll();
        local unlucky = bros[::Math.rand(0, bros.len() - 1)].getID();
        foreach (bro in bros) {
            if (::Math.rand(1, 100) <= 33) {
                bro.improveMood(0.5, "Had a good brawl");
                if (bro.getMoodState() > ::Const.MoodState.Neutral)
                    list.push({id = 10, icon = ::Const.MoodStateIcon[bro.getMoodState()],
                        text = bro.getName() + ::Const.MoodStateEvent[bro.getMoodState()]});
            }
            if (bro.getID() != unlucky && ::Math.rand(1, 100) > 33) continue;
            bro.addLightInjury();
            list.push({id = 10, icon = "ui/icons/days_wounded.png",
                text = bro.getName() + " suffers light wounds"});
        }
        return list;
    }

    function onDetermineStartScreen() {
        return ::Math.rand(1, 100) <= this.getBrawlChance() ? "Brawl" : "Song";
    }

    function onUpdateScore() {}

    function onPrepareVariables(_vars) {
        _vars.push(["bard", ::Bard.getSinger().getName()]);
        _vars.push(["coins", this.getCoins()]);
    }

    function onClear() {
        this.m.Tavern = null;
    }
});
