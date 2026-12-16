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

The player makes three choices in order, in three windows. The war-picker window shows no send options, so the army is picked in an event, and the reward in a second interaction that uses the standard window.

| Step | Choice | Rule | Vanilla reference |
|---|---|---|---|
| War-picker window (`oma_offer_military_aid_interaction`) | War | The player picks one war from a list, as in vanilla Offer to Join War. Only wars that the recipient leads can be picked. | `character_interactions/00_alliance.txt:2338` (`join_war_interaction`, `interface = interfere_in_war`) |
| Event `oma_military_aid.0001` (`src/events/oma_military_aid_events.txt`) | Army: Tiny, Small, Medium, Large, or cancel | An army is unavailable when the player has less gold than its price. | `game/events/birth_events.txt:2282` (`show_as_unavailable`) |
| Standard window (`oma_military_aid_reward_interaction`) | Reward: "Request nothing at all" (opinion, selected when the window opens) or "Request a weak hook" (favor hook), worded as vanilla `pay_treasury_debt_interaction`. Exactly one is selected. | The hook option is unavailable when the game cannot add a favor hook on the recipient. The offer cannot be sent when the recipient no longer leads the war or holds no land. | `character_interactions/00_prison_interactions.txt:2202` (`can_add_hook`), `game/events/dlc/ep3/ep3_contract_events.txt:2184` (`open_interaction_window`) |

The event stores the war, the recipient and the army on the player as variables for 7 days, then opens the reward window. The reward interaction is hidden (`hidden = yes`), so it never appears in the interaction menu, and closing its window ends the offer. Accepting or refusing the offer removes the variables; otherwise the next offer overwrites them, or they expire. Sending the offer removes the 7-day limit (see [Pending offer](#pending-offer)).

## Pending offer

A sent offer is pending until the recipient answers. An AI recipient answers on the day of sending. A human recipient can take up to 60 days (`CHARACTER_INTERACTION_EXPIRATION_DAYS` in `defines/00_defines.txt:552`).

| Rule | Value |
|---|---|
| One at a time | The player cannot send a new offer while one is pending. The war picker shows the reason. |
| Stored offer | Sending stores the war, the recipient and the army without an expiry date (`oma_mark_aid_pending_effect`). The answer reads them. |
| Dropped offer | If the recipient can no longer accept the offer (the war ended, the recipient no longer leads it or holds no land, or 60 days passed), the player gets the gold back and a letter from the recipient (events `oma_military_aid.0102` and `oma_military_aid.0103`). |
| When the check runs | One day after any war ends or passes to a new defender (`common/on_action/oma_on_actions.txt`), and 61 days after sending. |
| Player dies | The gold is refunded just before the death, so the heir inherits it. No letter is sent. |

## Cost

The player pays gold when the reward window is sent. If the recipient refuses a hook offer, the gold is given back (see [Acceptance](#acceptance)).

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
| Gold taken on send | `oma_interactions.txt` (`cost`) | `character_interactions/_character_interactions.info:520` |
| Gold given back on refusal | `oma_interactions.txt` (`on_decline`) | `character_interactions/00_religious_interactions.txt:4789` (piety refund) |
| Letter from the recipient on refusal (event `oma_military_aid.0101`) | `oma_interactions.txt` (`on_decline`) | `game/events/interaction_events/alliance_interaction_events.txt:96` (`call_ally.0101`) |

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

The war picker is always accepted. With the opinion reward, the reward window is always accepted.

With the hook reward, the recipient decides from the total of the factors below. The reward window shows "Will accept" or "Will not accept" and the breakdown before sending. The game does not let the player send an offer that an AI recipient will refuse (`character_interactions/_character_interactions.info:800`), so only a human recipient can refuse and trigger the gold refund. An AI recipient answers on the day of sending (`ai_instant_response`), so the war cannot end before the answer.

| Factor | Value | Vanilla reference |
|---|---|---|
| Base: owing a favor | −100 | — |
| Size of the army | See [Rewards](#rewards) | — |
| Losing the picked war | +1 per point of enemy war score | `character_interactions/00_war.txt:587` (war score added point for point) |
| Winning the picked war | −1 per point of own war score | Same as above |
| Enemy side 1.25 to 2 times as strong | +9 to +37 | `character_interactions/03_fp2_interactions.txt:3644` (same idea, other tiers) |
| Enemy side 2 to 3 times as strong | +38 to +74 | Same as above |
| Enemy side 3 or more times as strong | +75 | Same as above |
| Recipient's side 1.25 to 2 times as strong | −9 to −37 | Same as above |
| Recipient's side 2 to 3 times as strong | −38 to −74 | Same as above |
| Recipient's side 3 or more times as strong | −75 | Same as above |
| Opinion of the player | +0.5 per point | `character_interactions/03_fp2_interactions.txt:3600` (same pattern) |
| Greedy trait | +20 | — |
| Paranoid trait | −20 | — |
| Arrogant trait | −30 | — |

The losing and winning factors use the tooltip text of the vanilla `contract_assistance_interaction`. The war score comes from `oma_aid_enemy_war_score_value` in `script_values/oma_script_values.txt`. A side's strength is the total `max_military_strength` of every character on that side, as the vanilla `war_attacker_total_strength_value` counts it (`script_values/00_war_values.txt:1055`). The army that the player sends is not counted. Within the strength tiers, the value rises by 37.5 for each full multiple of the other side's strength above equal, and stops at 75. The tiers set only the text shown.

## Results

These happen when the recipient accepts the reward window.

| Result | Value | Vanilla reference |
|---|---|---|
| Army spawns at the recipient's capital, owned by the recipient | See the Cost table | `scripted_effects/01_dlc_fp3_scripted_effects.txt:1117` (`war = scope:war`) |
| Army disbands when the war ends | — | Same as above |
| Opinion reward: recipient's opinion of the player | By army, fades to 0 over 10 years | See [Rewards](#rewards) |
| Hook reward: player gets a favor hook on the recipient | Weak hook, expires after 10 years | `hook_types/00_hook_types.txt:16` (`favor_hook`) |
| Enemy war leader's opinion of the player | By army, fades to 0 over 10 years | See [Rewards](#rewards) |
| Enemy war leader gains a casus belli on the player | See [Casus belli](#casus-belli) | `casus_belli_types/09_mpo_wars.txt:2489` (`humiliation_cb`) |
| Player stress | Generous or compassionate: less stress. Greedy or callous: more stress. Minor amounts. | `character_interactions/00_gift.txt:198` (same traits pattern) |
| Player receives a letter from the recipient that confirms the army (event `oma_military_aid.0100`) | Text depends on the reward | `game/events/interaction_events/alliance_interaction_events.txt:23` (`call_ally.0100`) |

## Which war

The army joins the war that the player picks, which the recipient leads. The "enemy war leader" is the leader of the other side in that war. If the recipient leads no war, no war can be picked and the interaction cannot be sent.

## Casus belli

When the recipient accepts the reward window, the enemy war leader gains the casus belli `oma_funded_enemy_cb` against the player. In game it is called "Reparations War": the enemy war leader demands war reparations for the funded war. It is in `casus_belli_types/oma_casus_belli_types.txt` and copies the mechanics of the vanilla humiliation war (`casus_belli_types/09_mpo_wars.txt:2489`) without its nomad rules. It uses the vanilla retaliation icon. The game concept `oma_reparations_war` (`game_concepts/oma_game_concepts.txt`) explains the war when the player hovers over its name in the reward window.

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

