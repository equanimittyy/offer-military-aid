# Offer Military Aid

A Crusader Kings III mod for patch 1.21.x. It adds one character interaction: pay gold to give a ruler at war an army of hired troops. You pick the war in the interaction window, then the army in an event, then the reward in a second window that shows whether the recipient will accept. The army disbands when that war ends.

## In game

- **Armies:** Tiny, Small, Medium, or Large. The price follows vanilla mercenary rates for your cultural era.
- **Reward:** opinion of you, or a favor hook. The hook is available only when the recipient agrees to owe you one.
- **Risk:** the enemy war leader dislikes you. They can declare a Reparations War on you once to demand gold and prestige.

The full rules, with references to the vanilla files, are in [docs/info/interaction_rules.md](docs/info/interaction_rules.md).

## Install

Copy the `src/` folder into your CK3 mod folder as `Offer Military Aid`, together with a matching `.mod` file. Or run `dist.cmd` on Windows, which writes `dist/offer_military_aid_<version>.zip` with the mod folder inside.

## Compatibility

The mod overrides no vanilla file. Every key has the `oma_` prefix.

## License

The mod's own work is under the MIT License. See [LICENSE](LICENSE). The `dist` zip includes the license file and the third-party notices. The third-party items in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) keep their own terms.

Please credit me if you are looking to reuse, redistribute or build on this mod.

## Credits

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
