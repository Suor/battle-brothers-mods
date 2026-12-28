local Player = ::std.Player, Rand = ::std.Rand;

this.bard_scenario <- this.inherit("scripts/scenarios/world/starting_scenario", {
    m = {},
    function create() {
        this.m.ID = ::Bard.Origin.ID;
        this.m.Name = "The Merry Band";
        this.m.Description = "[p=c][img]gfx/ui/events/event_26.png[/img][/p][p]Four northerners, one horn and a tavern that will not have you back. There is coin to be made with a sword, and a song to be made of it.\n\n[color=#bcad8c]Songs:[/color] Your bard can sing in taverns. Take the coins or buy everyone a round and make friends. Sing there again with no new battle to sing of, and it may end in a brawl.\n[color=#bcad8c]Loud Fame:[/color] Relations change by half more, for better or worse, but bad ones mend much faster.\n[color=#bcad8c]Rowdy Lot:[/color] Brawlers and barbarians hire on for less, monks and witch hunters want more. Barbarians look for work in northern towns.[/p]";
        this.m.Difficulty = 2;
        this.m.Order = 61;
    }

    function isValid() {
        return ::Const.DLC.Wildmen;
    }

    function onSpawnAssets() {
        local roster = ::World.getPlayerRoster();
        local crew = [["minstrel", 13], ["barbarian", 3], ["brawler", 4], ["wildman", 5]];
        foreach (one in crew) {
            local bro = roster.create("scripts/entity/tactical/player");
            bro.m.HireTime = ::Time.getVirtualTimeF();
            bro.setStartValuesEx([one[0] + "_background"]);
            bro.setPlaceInFormation(one[1]);
            bro.improveMood(1.0, "Had a merry night");
        }
        local bros = roster.getAll();
        ::Bard.dressNorthern(bros[0]);
        foreach (bro in bros.slice(2)) this.dress(bro);
        local bruise = ::new("scripts/skills/injury/bruised_leg_injury");
        bruise.setOutOfCombat(true);
        bros[2].getSkills().add(bruise);

        local stash = ::World.Assets.getStash();
        foreach (food in ["smoked_ham_item", "mead_item"])
            stash.add(::new("scripts/items/supplies/" + food));
    }

    function dress(_bro) {
        local items = _bro.getItems();
        foreach (slot in ["Body", "Head", "Mainhand", "Offhand"]) {
            local item = items.getItemAtSlot(::Const.ItemSlot[slot]);
            if (item != null) items.unequip(item);
        }
        foreach (item in ["weapons/barbarians/" + Rand.choice(["antler_cleaver", "claw_club"]),
                "armor/barbarians/" + Rand.choice(["thick_furs_armor", "animal_hide_armor"]),
                "helmets/barbarians/" + Rand.choice(["leather_headband", "bear_headpiece"])])
            items.equip(::new("scripts/items/" + item));
    }

    // The northernmost town with a tavern to be thrown out of
    function pickHome() {
        local best = null, bestScore = -1;
        foreach (s in ::World.EntityManager.getSettlements()) {
            if (s.isIsolatedFromRoads() || !s.hasBuilding("building.tavern")) continue;
            local score = s.getTile().SquareCoords.Y + (s.m.IsBardNorthern ? 1000 : 0);
            if (score <= bestScore) continue;
            best = s;
            bestScore = score;
        }
        return best;
    }

    // A tile by the town with a way to it
    function pickTile(_town) {
        local center = _town.getTile(), tiles = [];
        local settings = ::World.getNavigator().createSettings();
        settings.ActionPointCosts = ::Const.World.TerrainTypeNavCost_Flat;
        for (local x = center.SquareCoords.X - 3; x <= center.SquareCoords.X + 3; x++)
            for (local y = center.SquareCoords.Y - 3; y <= center.SquareCoords.Y + 3; y++) {
                if (!::World.isValidTileSquare(x, y)) continue;
                local tile = ::World.getTileSquare(x, y);
                if (tile.IsOccupied || tile.Type == ::Const.World.TerrainType.Ocean
                    || tile.Type == ::Const.World.TerrainType.Shore
                    || tile.getDistanceTo(center) != 2) continue;
                if (!::World.getNavigator().findPath(tile, center, settings, 0).isEmpty())
                    tiles.push(tile);
            }
        return tiles.len() > 0 ? Rand.choice(tiles) : center;
    }

    function onSpawnPlayer() {
        local home = this.pickHome(), relation = ::Bard.Origin.Relation;
        foreach (type in ["Settlement", "NobleHouse", "OrientalCityState"])
            foreach (f in ::World.FactionManager.getFactionsOfType(::Const.FactionType[type]))
                f.setPlayerRelation(::Math.rand(relation.Min, relation.Max).tofloat());
        local host = ::World.FactionManager.getFaction(home.getFaction());
        host.setPlayerRelation(relation.Home + ::Bard.Origin.FameMult);
        host.addPlayerRelationEx(-1.0, "You started a brawl in the tavern");

        local tile = this.pickTile(home).Coords;
        local party = ::World.spawnEntity("scripts/entity/world/player_party", tile.X, tile.Y);
        ::World.State.m.Player = party;
        ::World.Assets.updateLook(5);
        ::World.getCamera().setPos(party.getPos());
        ::Time.scheduleEvent(::TimeUnit.Real, 1000, function (_tag) {
            ::Music.setTrackList(["music/barbarians_02.ogg"], ::Const.Music.CrossFadeTime);
            ::World.Events.fire("event.bard_scenario_intro");
        }, null);
    }

    // The negotiator sets it before us
    function onInit() {
        ::World.Assets.m.RelationDecayBadMult *= ::Bard.Origin.MendMult;
    }

    function onBattleWon(_loot) {
        ::World.Flags.increment("BardBattlesWon");
    }
});
