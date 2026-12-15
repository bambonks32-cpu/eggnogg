# Action cancel matrix (EGGNOGG+) -- PARTIAL, being written

Author: cancel-matrix agent, instance 15. Scripts and raw outputs: `lab/cancels/` (`out_*.txt`).
Status: batch 1 (armed matrix, flat floor, opponent far) analysed. Unarmed, situations and focused checks follow.

## Method (short)
For each action A, a baseline run is recorded from a fixed start (lab blob before every tick of A). For each tick t
of A and each input B, the game is reloaded at tick t, B is applied on top of the action's own held inputs (a B that
contains a direction replaces the held direction; `rel` releases everything), and 40 ticks are compared with the
baseline. The cell is the first state that differs (letter + absolute tick of A where it starts); if no state
differs, `v` (position/velocity only), `g` (guard angle only), `o` (only the opponent differs), `.` (identical).
Letters: s stance, r run, j jump, d duck, l slide (duck with 0x88=1), q squashed, p punch, k kick, b stab,
t throw wind-up (0x427000), n stun, X dead. Uppercase = the same state entered again (timer reset).
Inputs: a1/a3/a8/a20 attack held 1/3/8/20 ticks; j1/j10 jump held 1/10; ja jump+attack same tick; u d f b held
(f = toward facing); fj bj uj dj fa ba ua da = direction held + tap; fdj bdj = direction+down held + jump tap;
lr = left+right; ud = up+down; rel = release all.
Compressed rows read `rows:letter@tick` (all those presses come out at the same tick = buffered or locked) or
`rows:letter+0` (comes out on the press tick = immediate).

## Batch 1 findings (armed, flat, opponent 340 px away) -- out_m01_armed.txt

(see full sections below; being written)
