local mod = ::Bard.mh, Origin = ::Bard.Origin;

::Bard.isOrigin <- function () {
    local origin = ::World.Assets.getOrigin();
    return origin != null && origin.getID() == Origin.ID;
}
::Bard.canSing <- @() ::Bard.isOrigin() && ::Bard.getSinger() != null;
::Bard.getSinger <- function () {
    foreach (bro in ::World.getPlayerRoster().getAll())
        if (bro.getBackground().getID() == "background.minstrel") return bro;
    return null;
}

mod.hook("scripts/factions/faction", function (q) {
    q.addPlayerRelationEx = @(__original) function (_r, _reason = "") {
        return __original(::Bard.isOrigin() ? _r * Origin.FameMult : _r, _reason);
    }
});

mod.hook("scripts/entity/tactical/player", function (q) {
    // The field itself is computed anew on load
    q.getHiringCost = q.getTryoutCost = @(__original) function () {
        local cost = __original(), id = this.getBackground().getID();
        return ::Bard.isOrigin() && id in Origin.CostMults
            ? ::Math.floor(cost * Origin.CostMults[id]) : cost;
    }
});

mod.hook("scripts/entity/world/settlement", function (q) {
    q.updateRoster = @(__original) function (_force = false) {
        if (!this.m.IsBardNorthern || !::Bard.isOrigin()) return __original(_force);
        this.m.DraftList.push("barbarian_background");
        __original(_force);
        this.m.DraftList.pop();
    }
});

mod.hook("scripts/ui/screens/world/modules/world_town_screen/town_tavern_dialog_module",
    function (q) {
        q.queryData = @(__original) function () {
            local ret = __original();
            local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;
            if (::Bard.canSing()) ret.BardSing <- _("Sing");
            return ret;
        }

        q.onBardSing <- function () {
            local events = ::World.Events;
            if (events.hasActiveEvent() || !::Bard.canSing()) return;
            local event = events.getEvent("event.bard_tavern");
            event.setTavern(this.m.Tavern);
            event.fire();
            events.m.ActiveEvent = event;
            events.m.IsEventShown = true;
            ::World.State.showEventScreenFromTown(event, false, false);
        }
    });

mod.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
    q.general_queryUIElementTooltipData = @(__original)
            function (_entityId, _elementId, _elementOwner) {
        if (_elementId != "bard.Sing")
            return __original(_entityId, _elementId, _elementOwner);
        local event = ::World.Events.getEvent("event.bard_tavern");
        event.setTavern(::World.State.getTownScreen().getTavernDialogModule().m.Tavern);
        local ret = [
            {id = 1, type = "title", text = "Sing for the Patrons"}
            {id = 2, type = "description", text = "Your bard sings of the company's deeds."
                + " Pocket the coins thrown or buy everyone a round with them."}
        ];
        local chance = event.getBrawlChance();
        if (chance > 0)
            ret.push({id = 3, type = "text", icon = "ui/tooltips/warning.png",
                text = "They have heard this one, " + ::std.Text.negative(chance + "%")
                    + " chance of a brawl. Win a battle to have a new song"});
        return ret;
    }
});

::Hooks.registerJS("ui/mods/bard_tavern.js");
::Hooks.registerCSS("ui/mods/bard_tavern.css");
