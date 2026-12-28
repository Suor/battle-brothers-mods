local Debug = ::std.Debug, Util = std.Util;

::FunFacts.mh.hook("scripts/statistics/statistics_manager", function (q) {
    // _fallen
    q.addFallen = @(__original) function( ... ) {
        vargv.insert(0, this);
        local ret = __original.acall(vargv);
        // because legends handles this function differently I instead rely on the fact
        // that this.m.Fallen[0] is the latest dead character
        ::FunFacts.LastFallen = this.m.Fallen[0];
        return ret;
    }

    q.onSerialize = @(__original) function( _out ) {
        foreach (i, fallen in this.m.Fallen) {
            if ("FunFacts" in fallen) {
                ::std.Flags.pack(this.m.Flags, "FallenFunFacts." + i, fallen.FunFacts.pack());
            } else {
                this.m.Flags.set("FallenFunFacts." + i, null);
            }
        }
        ::FunFacts.Buys.pack(this.m.Flags);
        __original(_out);
    }

    q.onDeserialize = @(__original) function( _in ) {
        __original(_in);

        foreach (i, fallen in this.m.Fallen) {
            local packed = this.m.Flags.get("FallenFunFacts." + i), ffState;
            // A fallen without fun facts is saved as null, which the engine stringifies
            if (typeof packed == "string" && packed.find(::std.Packer.magic) != 0
                && packed.find(::std.Flags.ChunkMagic) != 0) continue;
            try {
                ffState = ::std.Flags.unpack(this.m.Flags, "FallenFunFacts." + i);
            } catch (err) {
                ::logError("Failed to load fallen FunFacts: " + err);
            }
            if (!ffState) continue;
            fallen.FunFacts <- ::new("scripts/mods/fun_facts/fun_facts");
            fallen.FunFacts.setName(fallen.Name);
            fallen.FunFacts.unpack(ffState);
        }

        ::FunFacts.Buys.unpack(this.m.Flags);
    }

    q.FunFacts_getTooltipForFallen <- function( _idx ) {
        local tooltip = [
            {
                id = 1,
                type = "title",
                text = this.m.Fallen[_idx].Name,
            }
        ];
        if ("FunFacts" in this.m.Fallen[_idx]) {
            this.m.Fallen[_idx].FunFacts.extendTooltip(tooltip, 2);
        } else {
            tooltip.push({
                id = 2,
                type = "text",
                text = "Noone remembers anything fun about this dude."
            })
        }
        // Career Stats binds the same obituary row, only the last bound tooltip shows
        if ("CareerStats_getTooltipForFallen" in this)
            tooltip.extend(this.CareerStats_getTooltipForFallen(_idx).slice(1));
        return tooltip;
    }
});
