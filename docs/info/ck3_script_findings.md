# CK3 script findings

Facts about the CK3 1.20 script that the mod depends on. Each fact was checked against the vanilla game files. The file references point to the vanilla `game/` folder.

## Two choices in one interaction

A character interaction has no native numeric picker or slider. `send_options_exclusive` applies to every option of the interaction, so one interaction cannot hold two exclusive groups.

Vanilla works around this with `send_options_exclusive = no` and a manual exclusion in each option's `is_valid`: the option is invalid when a sibling flag is set, with the shared tooltip `interactions_general.tt.only_one_request`. Examples: the merchant patron requests (`common/character_interactions/11_gdp_merchant_interactions.txt`, `request_gold` and its siblings) and the ransom gold options in the same file.

The mod uses this pattern. The three tier options exclude each other, and the hook option is an independent toggle. The engine documentation (`_character_interactions.info`) asks for no more than 4 or 5 non-exclusive options visible at one time; the mod shows 4.

`is_shown` must not read other option flags. Only `is_valid` and `starts_enabled` may.

## Cost and acceptance from option flags

- `cost` can read option flags. `common/character_interactions/00_character_interactions.txt` adds influence only when `scope:influence_send_option = yes`. The mod sets the gold cost from the selected tier the same way.
- `auto_accept` accepts a trigger that reads an option flag. `common/character_interactions/00_alliance.txt` auto-accepts when `scope:hook = yes`. The mod auto-accepts when the hook option is not selected.
- The engine takes the `cost` when the interaction is sent, not when it is accepted (`_character_interactions.info`). A refused interaction keeps the payment unless `on_decline` gives it back. Vanilla refunds piety this way in `common/character_interactions/00_religious_interactions.txt`.
- `can_add_hook = { target = ... type = favor_hook }` checks whether a hook can be added. Vanilla uses it in `common/character_interactions/00_prison_interactions.txt`.

## Army bound to a war

`spawn_army` takes `war = <war scope>`. The Seljuk invasion (`common/scripted_effects/01_dlc_fp3_scripted_effects.txt`) uses `war = scope:war` together with `war_keep_on_attacker_victory = yes`. That second flag exists only because the army is removed when the war ends, so an army spawned with `war` and without that flag disbands at the end of the war. This must still be confirmed in game.

Other `spawn_army` parameters used in vanilla: `men_at_arms` (with `type` and `stacks`), `levies`, `location`, `name`, `inheritable`, `uses_supply`, `origin`, `save_scope_as`. The character scope that runs the effect owns the army.

## Eras and men-at-arms types

- Era trigger: `has_cultural_era_or_later = <era>`, run in culture scope.
- Era keys: `culture_era_tribal`, `culture_era_early_medieval`, `culture_era_high_medieval`, `culture_era_late_medieval`.
- Generic men-at-arms types (`common/men_at_arms_types/00_maa_types.txt`): `light_footmen`, `bowmen`, `light_horsemen`, `pikemen_unit`, `armored_footmen`, `armored_horsemen`, `crossbowmen`, `handgunners`, plus siege types. Cultural and regional types are in the other files of that folder.
- One men-at-arms stack is 100 soldiers (`stack = 100` in `00_maa_types.txt`).

## Stress effects

Vanilla 1.20 has two stress effects: `stress_impact` and `stress_and_fulfillment_impact`. Both take trait keys mapped to stress values. `ck3-tiger` 1.19 does not know `stress_and_fulfillment_impact` and reports it as an error, so the mod uses `stress_impact`.

## Known ck3-tiger false positives

`ck3-tiger` 1.19 reports `on_declared_war expects scope:target_character to be set` for every casus belli that calls the vanilla `on_declared_war` effect. It reports the same warning for 119 vanilla casus belli types, so the warning comes from the depth of its scope analysis, not from the mod. The mod keeps the call for parity with vanilla.

`ck3-tiger` 1.19 with `--unused` reports the text key of a `custom_description` effect as unused localization. It counts the key of a `custom_tooltip` as used. Vanilla uses `custom_description` as an effect in scripted effects 70 times, so the report is a gap in the linter. The mod uses `custom_description` where the tooltip must name two characters.
