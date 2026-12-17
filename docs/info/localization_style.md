# Localization style

Use this guide when you write or change an in-game string of this mod. The goal is text that a player cannot tell apart from vanilla CK3 text. The guide covers `src/localization/`. The Steam Workshop page and the README use a different voice and are not covered.

## Copy vanilla first

Every rule below comes from one rule: find the vanilla string that does the same job, then match its voice, grammar, markup and punctuation. The vanilla text is in `/ck3/game/localization/english/`. Search it by key type or by meaning:

```sh
grep -rn '_interaction_desc:' /ck3/game/localization/english | grep -i war
grep -rn '"Request ' /ck3/game/localization/english
```

If vanilla already has the exact text that you need, use the vanilla key and write no new string. A reused key changes with vanilla when a patch rewords it, and ck3-tiger reports it if a patch removes it.

| Need | Vanilla key |
|---|---|
| Greeting at the top of a letter | `call_ally.0100.opening` |
| Letter option for good news | `EXCELLENT` ("Excellent!") |
| Acceptance reason: the recipient is losing or winning the war | `OA_AI_LOSING_WAR_REASON`, `OA_AI_WINNING_WAR_REASON` |
| Acceptance reason: opinion | `AI_OPINION_REASON` |

When vanilla does a thing in two ways, use the way that this guide lists.

## File format

- All strings are in `src/localization/english/oma_l_english.yml`. The file is UTF-8 with a BOM, and its first line is `l_english:`. Without the BOM the game ignores the file.
- Each line is one space, then `key:0 "text"`.
- Every new key starts with `oma_`. Keys of acceptance reasons, casus belli names and war names are upper case (`OMA_AI_GREEDY_REASON`, `OMA_FUNDED_ENEMY_WAR_NAME`), as vanilla writes them.
- A string that repeats another string of the mod uses `$key$`. For example, `game_concept_oma_reparations_war:0 "$oma_funded_enemy_cb$"`.
- Spelling is American, as in vanilla: "favor", "honor", "armor".

## Interface text

Interface text is a label or a hover line. It never ends with a period, also when it has more than one sentence.

| Type | Form | Mod example | Vanilla model |
|---|---|---|---|
| Interaction name | Title Case verb phrase | `Offer Military Aid` | — |
| Event title | Title Case noun phrase | `Military Aid` | — |
| Interaction description | Imperative, with no subject. Says what the player does and gets. A side note follows in its own paragraph in `#weak`. | `Fund an [army\|E] for [recipient.GetShortUINamePossessiveNoTooltip] [war\|E] in exchange for [opinion\|E] or a [hook\|E]\n\n#weak The [army\|E] disbands when the [war\|E] ends#!` | `convert_to_religion_interaction_desc`, `request_clerical_chastity_interaction_desc` |
| Send option | The vanilla wording for the same choice | `Request nothing at all`, `Request a [hook_i][weak_hook\|E]` | `pay_treasury_debt_interaction_request_kindness`, `pay_treasury_debt_interaction_request_weak_hook` |
| Send option description | Statement of the result, present tense | `[recipient.GetShortUIName\|U] gains [opinion\|E] of you` | — |
| Blocked reason (`_tt`) | Statement of the fact that blocks the action, present tense | `[recipient.GetShortUIName\|U] no longer leads this [war\|E]` | `purchase_land_no_land_tt` |
| Effect line (`_tt`) | Statement of the result. "You will" for a step that comes next. | `You will fund soldiers for [recipient.GetShortUINamePossessive] [war\|E], the [target.GetName]. You will choose how much aid to pledge next` | `incite_claim_war_use_on_liege_tt` |
| Acceptance reason | `<subject> <predicate>: $VALUE\|=+0$`, or `<noun phrase>: $VALUE\|=+0$` | `[recipient.GetShortUIName\|U] [CharAreIs( recipient )] outnumbered: $VALUE\|=+0$` | `OA_AI_OUTNUMBERED_MINOR_REASON` |
| Opinion modifier | Title Case, past tense, from the view of the character who holds it | `Funded My War`, `Funded My Enemy` | `supported_my_war_opinion` ("Aided My War") |
| Casus belli name | Title Case, `<noun> War` | `Reparations War` | `humiliation_cb` ("Humiliation War") |
| War name | Order, attacker adjective, then `War for <goal> from <defender>` | `[ConcatIfNeitherEmpty('$ORDER\|q$', ' ')][ATTACKER.GetPrimaryTitle.GetAdjective] War for Reparations from [DEFENDER.GetShortUINameNotMe]` | `CLAIM_WAR_NAME` |
| Army name | The sender's possessive name, then "Host" | `[actor.GetTitledFirstNamePossessiveNoTooltip] Host` | `event_troop_default_name` |

## Narrative text

Narrative text is full sentences. Each sentence ends with a period, a question mark or an exclamation mark. Event options are the exception: see the table.

| Type | Voice | Mod example | Vanilla model |
|---|---|---|---|
| Event description | First person of the player, formal and a little archaic. The closing question is its own paragraph. | `Eager mercenaries await my command to march for [recipient.GetShortUIName].\n\nThe only question remains: how much of my treasury shall I pledge?` | Vanilla event descriptions are mostly first person. |
| Event option | First person of the player. A phrase with no period that gives only the flavor; a `custom_tooltip` on the option gives the numbers. The cancel option is an informal back-out. | `A company of hired swords`, `Actually, on second thought, maybe this isn't such a good idea...` | `bp1_yearly.5306.b` |
| Interaction notification | A letter in the sender's voice, first person, courteous | `I have hired soldiers to fight in your war, if you will have them.` | `pay_treasury_debt_interaction_notification` |
| Letter event description | First person of the sender, one or two sentences, below the vanilla greeting | `I truly appreciate your generous offer of soldiers, but I fear I must decline.` | `char_interaction.0211.desc` |
| Letter option | A short reaction of the player | `Ingrate!`, `A pity.` | `char_interaction.0211.a`, `tour_grounds_events.3017.a` |
| Casus belli outcome | One sentence. Second person in the `_attacker` and `_defender` keys, third person in the general key. The defeat keys reuse the white peace keys with `$key$`. | `You force [defender.GetShortUIName] to pay war reparations for funding your enemy.` | `humiliation_cb_victory_desc_attacker`, `humiliation_cb_victory_desc` |
| Game concept description | A definition that starts "A [concept\|E] that", then one paragraph on the result | `A [casus_belli\|E] that a [war\|E] leader gains against a [ruler\|E] who sent military aid to their enemy.\n\nIf the attacker wins, the defender pays them [gold\|E] and [prestige\|E].` | `game_concept_dissolve_empire_casus_belli_desc` |

## Markup

- Link every game term to its game concept with `[key|E]`: `[war|E]`, `[army|E]`, `[opinion|E]`, `[hook|E]`, `[men_at_arms|E]`, `[siege_weapons|E]`, `[gold|E]`, `[prestige|E]`, `[casus_belli|E]`, `[ruler|E]`. Confirm the key in `/ck3/game/common/game_concepts/` before you use it; a key can also be an `alias` of another concept, as `siege_weapons` is. A mod term that the player must understand gets its own game concept with the `oma_` prefix (`[oma_reparations_war|E]`).
- Write a character as `[scope.GetShortUIName]`, with `|U` at the start of a sentence. The possessive is `GetShortUINamePossessive`. A name that the game stores, such as the army name, uses the `NoTooltip` form.
- `GetShortUIName` shows "you" when the character is the player. A verb or pronoun that agrees with such a character uses a vanilla grammar macro from `/ck3/game/data_binding/character_grammar_macros.txt`:

  | Macro | Player | Other character |
  |---|---|---|
  | `[CharAreIs( c )]` | are | is |
  | `[_s( c )]` | (nothing) | s |
  | `[CharYouSheHe( c )]` | you | she / he |
  | `[CharYouHerHim( c )]` | you | her / him |
  | `[CharYourHerHis( c )]` | your | her / his |

  Example: `[attacker.GetShortUIName|U] force[_s( attacker )] [defender.GetShortUIName] to pay war reparations for funding [CharYourHerHis( attacker )] enemy.`
- Use `GetHerHis` and `GetSheHe` only for a character who can never be the player, such as the recipient in the player's own event. A war name uses `GetShortUINameNotMe`, because a war name never says "you".
- Never hard-code a name that the game localizes by gender, culture or government. Write a trait as `[GetTrait('greedy').GetName( recipient.Self )]` and a councillor as `[ROOT.Char.GetCouncillor('councillor_marshal').GetCouncilTitle]`.
- Put the vanilla icon before its concept, as vanilla does: `[hook_i][weak_hook|E]`.
- A paragraph break is `\n\n`. When an event description has more than one part, the first part ends with `\n\n`.
- A number in prose is digits, with a comma for thousands: "1,000", "10,000". A number in an acceptance reason is `$VALUE|=+0$`.

## Wording

- Keep a hover line short. Say what happens and to whom. Leave validity rules, cooldowns and edge cases to [interaction_rules.md](interaction_rules.md).
- Make every claim true in all cases. If a claim has exceptions, leave it out.
- Match the script exactly. If the script gives the gold to the attacker, the text says who pays whom: `[actor.GetShortUIName] pay[_s( actor )] [CharYouHerHim( oma_enemy_leader )] [gold|E] and [prestige|E]`.
- Do not write what the engine already shows: the gold cost, the acceptance total, and the value of an opinion modifier. Where a vanilla effect describes the change, show it with `show_as_tooltip` instead of custom text.
- Interface text uses the concept term every time: "[army|E]", "[men_at_arms|E]". Narrative text can vary the word: "soldiers", "mercenaries", "hired swords", "host".
- Words that are not game concepts stay lower case in prose: "military aid", "war reparations".
- The register is medieval but plain: "shall", "I fear I must decline", "if you will have them". Use no modern idiom. Use contractions only in informal flavor lines.

## Check

1. Put the new string next to its vanilla model and compare voice, markup and punctuation.
2. Lint with ck3-tiger against `/ck3/game`. It reports unknown keys, game concepts and data functions.
3. Read the string in game with `-debug_mode`. For a string that uses a grammar macro, read it as both characters (use the `play` console command), so that you see the "you" form and the third-person form. Then read `error.log` for localization errors.
