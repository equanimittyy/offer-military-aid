# Interaction rules

This document lists every rule of the Offer Military Aid interaction and the vanilla file that each rule copies or reuses. Vanilla paths are relative to the game folder `game/common/`. Mod paths are relative to `src/common/`.

For the script mechanics behind these rules (choices after the war picker, `spawn_army` war binding, era keys), see [ck3_script_findings.md](ck3_script_findings.md).

## Who can see it

The interaction is in `character_interactions/oma_interactions.txt`.

| Rule | Vanilla reference |
|---|---|
| Only a player can use it. The AI never sends it. | — |
| The player holds land. | `character_interactions/_character_interactions.info:255` (actor-only checks go in `is_available`) |
| The recipient is not the player. | — |
| The recipient holds land, so the army has a capital to spawn at. | — |
| The recipient is at war. | `character_interactions/03_fp2_interactions.txt:3313` (`contract_assistance_interaction`) |
| The recipient is not at war with the player. This also hides it when the player is only an ally of the recipient's enemy. | `character_interactions/03_fp2_interactions.txt:3370` |
| The recipient is in the player's diplomatic range. This is the engine default. | `character_interactions/_character_interactions.info` (`use_diplomatic_range`) |

## Choices

The player makes three choices in order. The interaction window picks the war. Two events in `src/events/oma_military_aid_events.txt` then pick the army and the reward, because the war-picker window shows no send options. Each event has a cancel option that ends the offer with no effect.

| Step | Choice | Rule | Vanilla reference |
|---|---|---|---|
| Interaction window | War | The player picks one war from a list, as in vanilla Offer to Join War. Only wars that the recipient leads can be picked. | `character_interactions/00_alliance.txt:2338` (`join_war_interaction`, `interface = interfere_in_war`) |
| Event `oma_military_aid.0001` | Army: Tiny, Small, Medium, Large | An army is unavailable when the player has less gold than its price. | `game/events/birth_events.txt:2282` (`show_as_unavailable`) |
| Event `oma_military_aid.0002` | Reward: opinion or a favor hook | The hook is unavailable when the game cannot add a favor hook on the recipient, or when the recipient would refuse (see [Acceptance](#acceptance)). Both rewards are unavailable when the recipient no longer leads the war, or the player can no longer pay. | `character_interactions/00_prison_interactions.txt:2202` (`can_add_hook`) |

## Cost

The player pays gold when the player picks the reward in the second event. The events do not pause the game, so the gold is checked again at that point.

Every army is men-at-arms with siege engines.

| Army | Soldiers | Men-at-arms stacks (infantry / pikemen / ranged / cavalry) | Siege stacks |
|---|---|---|---|
| Tiny | 1,000 | 2 / 2 / 3 / 3 | 1 |
| Small | 2,500 | 5 / 5 / 8 / 7 | 2 |
| Medium | 5,000 | 10 / 10 / 15 / 15 | 3 |
| Large | 10,000 | 20 / 20 / 30 / 30 | 4 |

One men-at-arms stack is 100 soldiers. One siege stack is 10 engines. Pikemen (`pikemen_unit`) are in every era. The other troop types follow the player's culture era:

| Era | Infantry | Ranged | Cavalry | Siege |
|---|---|---|---|---|
| Tribal | light footmen | bowmen | light horsemen | onager |
| Early medieval | armored footmen | bowmen | light horsemen | onager |
| High medieval | armored footmen | crossbowmen | light horsemen | trebuchet |
| Late medieval | armored footmen | crossbowmen | armored horsemen | trebuchet |

The prices are fixed numbers in the mod. They were calculated once from vanilla mercenary prices and rounded to the nearest 50. Each price is half the vanilla recruit cost of every stack, with no separate upkeep, as a mercenary company charges for its men-at-arms. Siege engines are the cheapest type, the onager, until the high medieval era, which uses the trebuchet.

| Era | Tiny | Small | Medium | Large |
|---|---|---|---|---|
| Tribal | 100 | 300 | 600 | 1,200 |
| Early medieval | 150 | 350 | 700 | 1,350 |
| High medieval | 150 | 400 | 800 | 1,550 |
| Late medieval | 200 | 500 | 1,050 | 2,050 |

| Rule | Mod file | Vanilla reference |
|---|---|---|
| Price table | `script_values/oma_script_values.txt` (`oma_<army>_aid_gold_cost_value`) | `script_values/00_men_at_arms_values.txt:9-98`, `defines/00_defines.txt:1329` (`MAA_COST_RATIO`) |
| Gold taken on the reward choice | `scripted_effects/oma_scripted_effects.txt` (`oma_send_aid_effect`, `remove_short_term_gold`) | `activities/activity_types/chariot_race.txt` (`remove_short_term_gold`) |

## Rewards

Each army has a fixed reward. The hook acceptance bonus is the same number as the opinion reward.

| Army | Opinion reward | Enemy war leader | Hook acceptance bonus |
|---|---|---|---|
| Tiny | +10 | −10 | +10 |
| Small | +20 | −20 | +20 |
| Medium | +30 | −30 | +30 |
| Large | +50 | −50 | +50 |

Vanilla war help gives +15 (`opinion_modifiers/00_friendship_opinions.txt:40`, `supported_my_war_opinion`) or +30 (`opinion_modifiers/00_opinion_modifiers.txt:747`, `helped_me_in_time_of_need`). Aiding an enemy gives −20 (`opinion_modifiers/00_friendship_opinions.txt:56`, `supported_my_enemy_opinion`), and abandoning an ally in war gives −40 (`opinion_modifiers/00_opinion_modifiers.txt:1004`, `abandoned_me_opinion`). The enemy penalty is the same size as the opinion reward for every army, so aid never earns more ill will than good will. Large goes above all vanilla war opinions because it costs over 1,000 gold and 10,000 troops can decide a war.

## Acceptance

The interaction itself is always accepted. The opinion reward is always available.

The hook reward is available only when the total of the factors below is 0 or more (`oma_aid_hook_acceptance_value` in `script_values/oma_script_values.txt`). There is no random roll, so the player knows the answer before paying. The factors are the ones the interaction used for its `ai_accept` before the choices moved to events.

| Factor | Value | Vanilla reference |
|---|---|---|
| Base: owing a favor | −50 | — |
| Size of the army | See [Rewards](#rewards) | — |
| Losing the picked war (enemy war score 25 or more) | +50 | `scripted_triggers/03_fp2_scripted_triggers.txt:193`, `script_values/03_dlc_fp2_script_values.txt:250` |
| Winning the picked war (own war score 50 or more) | −50 | `scripted_triggers/03_fp2_scripted_triggers.txt:183`, `script_values/03_dlc_fp2_script_values.txt:248` |
| Opinion of the player | +1 per point | `character_interactions/03_fp2_interactions.txt:3600` (same pattern) |
| Greedy trait | +20 | — |
| Paranoid trait | −20 | — |
| Arrogant trait | −30 | — |

The losing and winning factors reuse the vanilla triggers of `contract_assistance_interaction` and its tooltip text.

## Results

These happen when the player picks a reward.

| Result | Value | Vanilla reference |
|---|---|---|
| Army spawns at the recipient's capital, owned by the recipient | See the Cost table | `scripted_effects/01_dlc_fp3_scripted_effects.txt:1117` (`war = scope:war`) |
| Army disbands when the war ends | — | Same as above |
| Opinion reward: recipient's opinion of the player | By army, fades to 0 over 10 years | See [Rewards](#rewards) |
| Hook reward: player gets a favor hook on the recipient | Weak hook, expires after 10 years | `hook_types/00_hook_types.txt:16` (`favor_hook`) |
| Enemy war leader's opinion of the player | By army, fades to 0 over 10 years | See [Rewards](#rewards) |
| Enemy war leader gains a casus belli on the player | See [Casus belli](#casus-belli) | `casus_belli_types/09_mpo_wars.txt:2489` (`humiliation_cb`) |
| Player stress | Generous or compassionate: less stress. Greedy or callous: more stress. Minor amounts. | `character_interactions/00_gift.txt:198` (same traits pattern) |

## Which war

The army joins the war that the player picks, which the recipient leads. The "enemy war leader" is the leader of the other side in that war. If the recipient leads no war, no war can be picked and the interaction cannot be sent.

## Casus belli

When the player picks a reward, the enemy war leader gains the casus belli `oma_funded_enemy_cb` against the player. In game it is called "Reparations War": the enemy war leader demands war reparations for the funded war. It is in `casus_belli_types/oma_casus_belli_types.txt` and copies the mechanics of the vanilla humiliation war (`casus_belli_types/09_mpo_wars.txt:2489`) without its nomad rules. It uses the vanilla retaliation icon. The game concept `oma_reparations_war` (`game_concepts/oma_game_concepts.txt`) explains the war when the player hovers over its name in the reward options.

| Rule | Value |
|---|---|
| Valid while | The enemy war leader has the "Funded My Enemy" opinion of the player (10 years). Declaring the war does not remove the opinion. |
| Uses | One. Declaring adds the player to the `oma_used_funded_enemy_cb` list of the enemy war leader. New aid against the same enemy war leader removes the player from that list, so the CB is available again. |
| Cooldown | 5 years against the same player, counted from the declaration. New aid does not shorten it. Other targets are not affected. |
| One war at a time | An enemy war leader who is already the attacker in a war with this casus belli cannot declare a second one. |
| AI reach | Any target. The AI is not limited to neighbors. |
| Group | `humiliation`. The vanilla group rules apply, so for example a theocracy gets no casus belli (`casus_belli_groups/00_casus_belli_groups.txt:219`). |
| Declaration cost | 75 prestige, scaled by `common_cb_prestige_cost_multiplier` |
| Attacker wins | The player pays the attacker the player's `medium_gold_value` (6 months of income, capped by era). The player loses major prestige, and the attacker gains major prestige. |
| White peace | The attacker loses minor prestige. |
| Player wins | The attacker pays reparations and loses major prestige, as in the vanilla humiliation war. |

