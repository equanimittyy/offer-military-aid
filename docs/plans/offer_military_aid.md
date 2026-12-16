# Offer Military Aid: implementation plan

## Goal

A Crusader Kings III (CK3) mod. The player pays gold to give a ruler at war an army of special hired troops. The army disbands when that war ends. The player picks the reward: opinion or a hook.

| Reward | Acceptance | Effect |
|---|---|---|
| Opinion | Always accepted (auto-accept) | Opinion of the player, scaled by tier |
| Hook | The recipient must accept (AI decides) | A favor hook on the recipient |

## Target

- CK3 1.20.x (latest patch at the time of writing: 1.20.0.3). `supported_version = "1.20.*"`.
- English localization only for the first release.

## Repo layout

The mod lives in a subfolder, so `docs/` and `.claude/` are never shipped to the Steam Workshop.

```
offer_military_aid/                 # the mod root (descriptor.mod points here)
  descriptor.mod
  thumbnail.png
  common/
    character_interactions/oma_interactions.txt
    opinion_modifiers/oma_opinion_modifiers.txt
    script_values/oma_script_values.txt
    scripted_effects/oma_scripted_effects.txt
    scripted_triggers/oma_scripted_triggers.txt
  localization/english/oma_l_english.yml   # UTF-8 with BOM, or the game ignores it
docs/info/                          # reference docs for decided things
docs/plans/                         # this file
```

Every key uses the `oma_` prefix, so the mod does not collide with vanilla or other mods. The mod overrides no vanilla file.

## Design

### Interaction

- Shown on a ruler who is at war, in the player's diplomatic range, and not the player.
- Not valid when the player fights on the opposite side of the selected war.
- Cost: gold, paid by the actor (`cost = { gold = ... }`), so the UI shows the price and greys out the button when the player cannot pay.
- AI does not use the interaction in the first release.

### Tiers

One interaction. The player picks the tier from three send options that exclude each other, and ticks a fourth option to ask for a hook instead of opinion. The gold cost uses vanilla scaled gold values (`minor_gold_value`, `medium_gold_value`, `major_gold_value`), so the price follows the game era and economy.

| Tier | Size | Opinion reward |
|---|---|---|
| Small | about 3 stacks | +20 |
| Medium | about 6 stacks | +40 |
| Large | about 9 stacks | +60 |

Numbers are placeholders until balance testing.

### Troop composition

The composition follows the cultural era of the actor's culture (tribal, early medieval, high medieval, late medieval), checked with `has_cultural_era_or_later`. A later era replaces light troops with heavier types. Each tier and era pair maps to one scripted effect that calls `spawn_army`, so the table of compositions lives in one file.

The units use vanilla men-at-arms types (for example `light_footmen`, `armored_footmen`, `bowmen`, `crossbowmen`, `light_horsemen`, `armored_horsemen`), so vanilla balance and era innovations apply. Era scaling comes from the type choice, not from custom stats.

### Army lifetime

The army spawns with `spawn_army` at the recipient's capital, with `war = <selected war>` and `inheritable = no`. The `war` parameter disbands the army when that war ends, so the mod needs no on_action or polling.

War selection: when the recipient fights more than one war, use the war where the recipient is the primary attacker or defender. If none, use the first war in which the player is not an enemy.

### Reward

- Opinion: a custom opinion modifier `oma_military_aid_opinion` with decay. `add_opinion` sets the value from the tier.
- Hook: the actor gains a favor hook on the recipient (`add_hook = { type = favor_hook }`). Not valid when the actor already has a hook on the recipient.
- `auto_accept` is true only when the opinion option is picked.
- AI acceptance for the hook (`ai_accept`) weighs: tier size, how badly the recipient is losing the war (war score), opinion of the actor, and personality traits (greedy, paranoid, proud).

### Side effects

- The enemy war leader of the selected war gains a negative opinion of the actor (`oma_funded_enemy_opinion`), scaled by tier.
- Stress: the actor loses stress when generous or compassionate, and gains stress when greedy or callous. Use the vanilla `stress_impact` effect.

AI rulers do not use the interaction in the first release.

## Technical findings

The spike against the vanilla files settled the open risks. The results are in [ck3_script_findings.md](../info/ck3_script_findings.md). In short:

- The tier picker is three tier options that exclude each other through `is_valid`, plus one hook toggle. A real slider would need a GUI override, so it is not used.
- `cost` and `auto_accept` read the option flags.
- `spawn_army` with `war =` binds the army to the war. Disbanding at the end of the war is still to be confirmed in game.

## Validation

- Static check: `ck3-tiger` (a CK3 script linter, open source on GitHub) over the mod folder. It catches bad keys, scopes and localization.
- In-game check: launch with `-debug_mode`, then read `Documents/Paradox Interactive/Crusader Kings III/logs/error.log` for `oma_` entries.
- Manual test cases:
  1. Opinion option: auto-accepted; gold leaves the actor; army spawns at the recipient's capital; opinion added.
  2. Hook option: AI refuses at low weight and accepts at high weight; hook added only on accept; gold paid only on accept.
  3. War ends (white peace, win, loss): army disbands.
  4. Recipient in two wars: army is tied to the expected war.
  5. Player on the enemy side: interaction not shown.
  6. Not enough gold: interaction greyed out with a cost tooltip.

## Steps

1. Install the `ck3-tiger` binary from its GitHub releases into `/workspace/temp/tools/`.
2. Scaffold the mod folder and `descriptor.mod`.
3. Script values, opinion modifiers and the era composition effects.
4. Interaction, scripted triggers, side effects.
5. Localization.
6. Lint with `ck3-tiger`, then run the manual test cases in game.
