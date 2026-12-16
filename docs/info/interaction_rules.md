# Interaction rules

This document lists every rule of the Offer Military Aid interaction and the vanilla file that each rule copies or reuses. Vanilla paths are relative to the game folder `game/common/`. Mod paths are relative to `src/common/`.

For the script mechanics behind these rules (option flags, `spawn_army` war binding, era keys), see [ck3_script_findings.md](ck3_script_findings.md).

## Who can see it

The interaction is in `character_interactions/oma_interactions.txt`.

| Rule | Vanilla reference |
|---|---|
| Only a player can use it. The AI never sends it. | — |
| The recipient is not the player. | — |
| The recipient holds land, so the army has a capital to spawn at. | — |
| The recipient is at war. | `character_interactions/03_fp2_interactions.txt:3313` (`contract_assistance_interaction`) |
| The recipient is not at war with the player. This also hides it when the player is only an ally of the recipient's enemy. | `character_interactions/03_fp2_interactions.txt:3370` |
| The recipient is in the player's diplomatic range. This is the engine default. | `character_interactions/_character_interactions.info` (`use_diplomatic_range`) |

## Options

| Option | Rule | Vanilla reference |
|---|---|---|
| Size: Small, Medium, Large, Huge | Exactly one size must be selected. Small is selected when the window opens. | `character_interactions/11_gdp_merchant_interactions.txt:129` (manual exclusion) |
| Quality: Professional, Levies | Exactly one quality must be selected. Professional is selected when the window opens. | Same as above |
| Ask for a Favor | Gives a hook instead of opinion. Not available when the game cannot add a favor hook on the recipient. | `character_interactions/00_prison_interactions.txt:2202` (`can_add_hook`) |

## Cost

The player pays gold when the interaction is sent. If the recipient refuses a hook offer, the gold is given back (see [Acceptance](#acceptance)).

Both qualities send the same number of soldiers.

| Size | Soldiers | Professional: men-at-arms stacks (infantry / pikemen / ranged / cavalry) | Professional: siege stacks |
|---|---|---|---|
| Small | 1,000 | 2 / 2 / 3 / 3 | 1 |
| Medium | 3,000 | 6 / 6 / 9 / 9 | 2 |
| Large | 5,000 | 10 / 10 / 15 / 15 | 3 |
| Huge | 10,000 | 20 / 20 / 30 / 30 | 4 |

One men-at-arms stack is 100 soldiers. One siege stack is 10 engines. Pikemen (`pikemen_unit`) are in every era. The other troop types follow the player's culture era:

| Era | Infantry | Ranged | Cavalry | Siege |
|---|---|---|---|---|
| Tribal | light footmen | bowmen | light horsemen | onager |
| Early medieval | armored footmen | bowmen | light horsemen | onager |
| High medieval | armored footmen | crossbowmen | light horsemen | trebuchet |
| Late medieval | armored footmen | crossbowmen | armored horsemen | trebuchet |

The prices are fixed numbers in the mod. They were calculated once from vanilla mercenary prices and rounded to the nearest 50. Professional price: half the vanilla recruit cost of every stack, with no separate upkeep, as a mercenary company charges for its men-at-arms. Levies price: 7.2 gold per 100 levies, which is 60% of the vanilla rate for mercenary levies. At the full rate, levies cost almost as much as professional troops. Siege engines are the cheapest type, the onager, until the high medieval era, which uses the trebuchet.

| Quality and era | Small | Medium | Large | Huge |
|---|---|---|---|---|
| Professional, tribal | 100 | 350 | 600 | 1,200 |
| Professional, early medieval | 150 | 400 | 700 | 1,350 |
| Professional, high medieval | 150 | 450 | 800 | 1,550 |
| Professional, late medieval | 200 | 650 | 1,050 | 2,050 |
| Levies, every era | 50 | 200 | 350 | 700 |

| Rule | Mod file | Vanilla reference |
|---|---|---|
| Price table | `script_values/oma_script_values.txt` (`oma_aid_gold_cost_value`) | `script_values/00_men_at_arms_values.txt:9-98`, `defines/00_defines.txt:1328-1329` (`LEVY_COST_PER_100_SOLDIERS`, `MAA_COST_RATIO`) |
| Gold taken on send | `oma_interactions.txt` (`cost`) | `character_interactions/_character_interactions.info:520` |
| Gold given back on refusal | `oma_interactions.txt` (`on_decline`) | `character_interactions/00_religious_interactions.txt:4789` (piety refund) |

## Reward band

The reward follows the gold paid, so cheap levies cannot buy the same reward as professionals. Band 0 exists so that Small Levies (50 gold) give less than Small Professional (100 gold or more). The price sets a band, and the band sets the opinion, the enemy penalty and the acceptance bonus.

| Band | Price | Opinion reward | Enemy war leader | Acceptance bonus |
|---|---|---|---|---|
| 0 | under 100 | +10 | −5 | +10 |
| 1 | 100 to 199 | +15 | −10 | +15 |
| 2 | 200 to 599 | +30 | −20 | +30 |
| 3 | 600 to 1,199 | +45 | −30 | +45 |
| 4 | 1,200 or more | +60 | −40 | +60 |

Vanilla war help gives +15 (`opinion_modifiers/00_friendship_opinions.txt:40`, `supported_my_war_opinion`) or +30 (`opinion_modifiers/00_opinion_modifiers.txt:747`, `helped_me_in_time_of_need`). Aiding an enemy gives −20 (`opinion_modifiers/00_friendship_opinions.txt:56`, `supported_my_enemy_opinion`).

## Acceptance

With the opinion reward, the recipient always accepts.

With the hook reward, the recipient decides from the total of the factors below. The player sees "Will accept" or "Will not accept" before sending. The game does not let the player send an offer that an AI recipient will refuse (`character_interactions/_character_interactions.info:800`), so only a human recipient can refuse and trigger the gold refund.

| Factor | Value | Vanilla reference |
|---|---|---|
| Base: owing a favor | −50 | — |
| Value of the aid | See [Reward band](#reward-band) | — |
| Losing a war (enemy war score 25 or more) | +50 | `scripted_triggers/03_fp2_scripted_triggers.txt:193`, `script_values/03_dlc_fp2_script_values.txt:250` |
| Winning all wars (own war score 50 or more) | −50 | `scripted_triggers/03_fp2_scripted_triggers.txt:183`, `script_values/03_dlc_fp2_script_values.txt:248` |
| Opinion of the player | +1 per point | `character_interactions/03_fp2_interactions.txt:3600` (same pattern) |
| Greedy trait | +20 | — |
| Paranoid trait | −20 | — |
| Arrogant trait | −30 | — |

The losing and winning factors reuse the vanilla triggers of `contract_assistance_interaction` and its tooltip text.

## Results

These happen when the recipient accepts.

| Result | Value | Vanilla reference |
|---|---|---|
| Army spawns at the recipient's capital, owned by the recipient | See the Cost table | `scripted_effects/01_dlc_fp3_scripted_effects.txt:1117` (`war = scope:war`) |
| Army disbands when the war ends | — | Same as above |
| Opinion reward: recipient's opinion of the player | By band, fades to 0 over 10 years | See [Reward band](#reward-band) |
| Hook reward: player gets a favor hook on the recipient | Weak hook, expires after 10 years | `hook_types/00_hook_types.txt:16` (`favor_hook`) |
| Enemy war leader's opinion of the player | By band, fades to 0 over 10 years | See [Reward band](#reward-band) |
| Player stress | Generous or compassionate: less stress. Greedy or callous: more stress. Minor amounts. | `character_interactions/00_gift.txt:198` (same traits pattern) |

## Which war

When the recipient fights more than one war, the army joins a war that the recipient leads. If the recipient leads no war, the army joins one of their wars at random. The "enemy war leader" is the leader of the other side in that war.
