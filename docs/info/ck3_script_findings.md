# CK3 script findings

Facts about the CK3 1.20 script that the mod depends on. Each fact was checked against the vanilla game files. The file references point to the vanilla `game/` folder.

## Choices after the war picker

The war-picker window (`interface = interfere_in_war`, `gui/interaction_interfere_in_war.gui`) shows the war list, the effects, the acceptance and the send button. It has no send-options section, so `send_option` blocks of an interaction with this interface never appear in game. A mod can not add a new interaction interface, and a changed copy of the window would override a vanilla file.

The mod therefore keeps the war picker, picks the army in an event, and opens a second interaction in the standard window for the reward, where send options and the acceptance breakdown work. Events that an interaction triggers keep its saved scopes: `call_ally.0001` (`events/`, triggered from `call_ally_interaction` in `common/character_interactions/00_alliance.txt:340`) reads `scope:actor` and `scope:recipient`. The mod also reads `scope:target`, the picked war, in its event.

`open_interaction_window = { interaction actor recipient }` opens an interaction window from an effect (`events/dlc/ep3/ep3_contract_events.txt:2184`). It takes characters and titles, not a war, so the mod stores the war in a variable on the actor first. Vanilla stores wars in variables the same way (`var:task_contract_war` in `events/dlc/ep3/ep3_contract_events.txt:41`). An interaction with `hidden = yes` stays out of the interaction menu but still opens this way; vanilla uses this for the tribute mission interactions.

An option trigger runs before that option's effects, so the army choice checks each price with a separate script value per size.

## Army bound to a war

`spawn_army` takes `war = <war scope>`. The Seljuk invasion (`common/scripted_effects/01_dlc_fp3_scripted_effects.txt`) uses `war = scope:war` together with `war_keep_on_attacker_victory = yes`. That second flag exists only because the army is removed when the war ends, so an army spawned with `war` and without that flag disbands at the end of the war. This must still be confirmed in game.

Other `spawn_army` parameters used in vanilla: `men_at_arms` (with `type` and `stacks`), `levies`, `location`, `name`, `inheritable`, `uses_supply`, `origin`, `save_scope_as`. The character scope that runs the effect owns the army.

## Pending interactions

The cost of an interaction is taken when it is sent (`common/character_interactions/_character_interactions.info:515`). An AI recipient waits some days before it answers, unless the interaction has `ai_instant_response = yes` (`_character_interactions.info:527`). A recipient that does not answer lets the interaction expire after `CHARACTER_INTERACTION_EXPIRATION_DAYS = 60` days (`common/defines/00_defines.txt:552`).

When an interaction can no longer be sent at the time of the answer, the engine drops it as "no longer valid" (`INTERACTION_NO_LONGER_VALID`). It then runs neither `on_accept` nor `on_decline`, and the interaction has no hook for this case. The only hooks are `on_send`, `on_accept`, `on_decline`, `on_blocked_effect`, `on_auto_accept` and the intermediary hooks (`_character_interactions.info:409-440`). Whether the engine returns the cost of a dropped interaction is not confirmed.

## Adding to vanilla on_actions

A mod can add to a vanilla on_action from its own file, but a second `effect` or `trigger` block for the same on_action is a conflict. The supported way is an `on_actions = { <mod on_action> }` entry, with the effect in the mod's own on_action (`common/on_action/_on_actions.info`, MODDING INFO).

A war end runs exactly one of `on_war_won_attacker`, `on_war_won_defender`, `on_war_white_peace` or `on_war_invalidated` (`common/on_action/war_on_actions.txt`), with `scope:war`. The war is destroyed between that tick and the next (comment at `war_on_actions.txt:1310`). When a war passes to a new defender, for example on the defender's death, `on_war_transferred` fires with `scope:war` (`war_on_actions.txt:3`). Vanilla documents no on_action for a change of attacker.

## Eras and men-at-arms types

- Era trigger: `has_cultural_era_or_later = <era>`, run in culture scope.
- Era keys: `culture_era_tribal`, `culture_era_early_medieval`, `culture_era_high_medieval`, `culture_era_late_medieval`.
- Generic men-at-arms types (`common/men_at_arms_types/00_maa_types.txt`): `light_footmen`, `bowmen`, `light_horsemen`, `pikemen_unit`, `armored_footmen`, `armored_horsemen`, `crossbowmen`, `handgunners`, plus siege types. Cultural and regional types are in the other files of that folder.
- One men-at-arms stack is 100 soldiers (`stack = 100` in `00_maa_types.txt`).

## Stress effects

Vanilla 1.20 has two stress effects: `stress_impact` and `stress_and_fulfillment_impact`. Both take trait keys mapped to stress values. `ck3-tiger` 1.19 does not know `stress_and_fulfillment_impact` and reports it as an error, so the mod uses `stress_impact`.

## Known ck3-tiger false positives

`ck3-tiger` 1.19 reports `on_declared_war expects scope:target_character to be set` for every casus belli that calls the vanilla `on_declared_war` effect. It reports the same warning for 119 vanilla casus belli types, so the warning comes from the depth of its scope analysis, not from the mod. The mod keeps the call for parity with vanilla.
