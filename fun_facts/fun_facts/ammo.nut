::FunFacts.mh.hook("scripts/items/weapons/weapon", function (q) {
    q.consumeAmmo = @(__original) function () {
        __original();
        ::FunFacts.s2ff(this).onConsumeAmmo(this.m.AmmoCost);
    }
})

::FunFacts.mh.hook("scripts/items/ammo/ammo", function (q) {
    q.consumeAmmo = @(__original) function () {
        __original();
        ::FunFacts.s2ff(this).onConsumeAmmo(this.m.AmmoCost);
    }
})
