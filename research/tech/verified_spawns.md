# Verified: spawns, respawn rules, spawn camping, leader and room rules

Status: IN PROGRESS (partial report, updated after each batch). Instance 5. Scripts in
`/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/lab/spawns/`,
outputs in `/home/user/eggnogg/.game/inst/5/out/`.

## Spawn manual (draft)

- The opponent comes back exactly **120 ticks (2 s) after a scripted death, 126 after a real kill** (the kill adds 6 ticks of
  world freeze).
- They appear **64-96 px ahead of you** (in your goal direction), on the **centre of a 16-px floor tile**, **16 px above the
  floor**, falling; they land 7 ticks later, facing you, and **cannot be hit for 15 ticks** (vulnerable from tick +15).
- Only **your x position on the tick they appear** counts. Height, facing, speed, being in the air do not.
- Stand **exactly on a tile boundary** (x divisible by 16) and there are only **two** possible spots: 72 or 88 px ahead
  (50/50). Anywhere else there are three: 25% / 50% / 25%.
- Within 72 px of the exit edge you always make them appear **32-48 px behind you**; 72-104 px from the edge it is a mix.
- Which of the spots is chosen is random (the 3rd random draw of that tick); for a human it cannot be predicted or steered.

## Measured so far

See NOTES in the scratch folder; full sections follow when the batches finish.
