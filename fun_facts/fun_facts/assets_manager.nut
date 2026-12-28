local Debug = ::std.Debug, Util = std.Util;

::FunFacts.mh.hook("scripts/states/world/asset_manager", function (q) {
    local function freshFood(_assets) {
        local now = ::Time.getVirtualTimeF(), amount = 0.0;
        foreach (item in _assets.m.Stash.getItems()) {
            if (item != null && item.isItemType(::Const.Items.ItemType.Food) && now < item.getBestBeforeTime())
                amount += item.getAmount();
        }
        return amount;
    }

    q.consumeFood = @(__original) function () {
        // Vanilla eats nothing when not using provisions and no more than the stash holds
        local before = freshFood(this);
        __original();
        local eaten = before - freshFood(this);

        local roster = this.World.getPlayerRoster().getAll();
        local daily = 0.0;
        foreach (bro in roster) daily += bro.getDailyFood();
        if (eaten <= 0 || daily <= 0) return;
        foreach (bro in roster) {
             bro.m.FunFacts.onConsumeFood(bro.getDailyFood() * eaten / daily);
        }
    }
})
