local mod = ::HackFixes.mh;

// A bro let go by an event is no entity anymore, so Reforged's tooltip of his name comes empty: find
// him among those the event held, by the id he had then. The original forgets it as he goes
mod.queue(">mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;
    local tips = ::MSU.System.Tooltips.Mods[::Reforged.ID];
    if (!("EventActor" in tips)) return;

    local bros = {};
    mod.hook("scripts/events/event", function (q) {
        q.setScreen = @(__original) function (_screen) {
            foreach (bro in this.m) {
                if (!::MSU.isKindOf(bro, "player")) continue;
                local id = bro.getID();
                if (::Tactical.getEntityByID(id) == bro) bros[id] <- bro;
            }
            return __original(_screen);
        }
        q.clear = @(__original) function () {
            bros.clear();
            return __original();
        }
    });

    local getUIData = tips.EventActor.Function;
    tips.EventActor.Function = function (_data) {
        local ret = getUIData.call(this, _data);
        local id = _data.ExtraData.tointeger();
        if (ret != null || !(id in bros)) return ret;

        local bro = bros[id], getEntityByID = ::Tactical.getEntityByID;
        ::Tactical.getEntityByID = @(_id) _id == id ? bro : getEntityByID(_id);
        try { ret = getUIData.call(this, _data); } catch (e) { ::Tactical.getEntityByID = getEntityByID; throw e; }
        ::Tactical.getEntityByID = getEntityByID;
        return ret;
    }
});
