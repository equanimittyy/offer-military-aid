# Funded enemy casus belli: implementation plan

## Goal

When the player sends military aid, the enemy war leader of the picked war gains a one-use humiliation casus belli (CB) against the player. The rules are in [interaction_rules.md](../info/interaction_rules.md#casus-belli).

## Risks

- The AI decides for itself whether a war is worth declaring. It may rarely or never use this CB. Only in-game testing can show how often.
- The vanilla `humiliation` group excludes some characters (for example theocracies). Those enemy war leaders get the opinion penalty but no CB.

## Steps

1. Test in game with `-debug_mode`, then read `error.log` for `oma_` entries:
   1. Send aid. Take control of the enemy war leader with the `play` console command, and check that the declare-war window shows the CB against the player.
   2. Declare the war. Check that the opinion of the player does not change, and that the CB is gone.
   3. Win the war, and check the prestige and gold changes.
   4. Send aid against the same enemy war leader again during the war, and check that the CB stays unavailable: the war is still running and the 5-year cooldown applies.
   5. Send aid against the same enemy war leader more than 5 years after the declaration, and check that the CB is available again.
   6. Give one character this CB against two players, declare on one, and check that the CB against the other is unavailable until the first war ends.
   7. Remove the opinion modifier with the console, and check that the CB is gone.
2. Delete this plan when the tests pass.
