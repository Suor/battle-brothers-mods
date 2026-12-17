local mod = ::HackFixes.mh;

// A bro let go by an event is no entity anymore, so Reforged's tooltip of his name in it comes empty:
// find him among the actors the event holds
mod.queue(">mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;
    local tips = ::MSU.System.Tooltips.Mods[::Reforged.ID];
    if (!("EventActor" in tips)) return;

    local getUIData = tips.EventActor.Function;
    tips.EventActor.Function = function (_data) {
        local ret = getUIData.call(this, _data);
        local event = ::World.Events.m.ActiveEvent;
        if (ret != null || event == null) return ret;

        local id = _data.ExtraData.tointeger();
        foreach (bro in event.m) {
            if (!::MSU.isKindOf(bro, "player") || bro.getID() != id) continue;
            local getEntityByID = ::Tactical.getEntityByID;
            ::Tactical.getEntityByID = @(_id) _id == id ? bro : getEntityByID(_id);
            try { ret = getUIData.call(this, _data); } catch (e) { ::Tactical.getEntityByID = getEntityByID; throw e; }
            ::Tactical.getEntityByID = getEntityByID;
            return ret;
        }
        return null;
    }
});
