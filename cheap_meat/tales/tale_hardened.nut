// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_cheap_meat@dev mod_hardened stdlib@dev

// Hardened hooks the Recruiter too: he makes no hires cheaper there, only tryouts.

test("Hardened: half price stays, its Recruiter doesn't touch hires", function (t) {
    local a = ::World.Assets.m;
    local mults = @() [a.HiringCostMult, a.TryoutPriceMult, a.RosterSizeAdditionalMin,
                       a.RosterSizeAdditionalMax];
    local before = mults();
    local recruiter = ::World.Retinue.getFollower("follower.recruiter");
    ::World.Retinue.setFollower(0, recruiter);
    t.eq([before, mults()], [[0.5, 0.5, 0, 0], [0.5, 0.25, 3, 6]],
        "[hire, tryout, roster+min, roster+max] without and with him");
    t.eq(recruiter.m.Effects, ["Makes you pay 50% less for tryouts",
        "Makes between 3 and 6 additional men available to recruit in every settlement"], "effects text");
});
