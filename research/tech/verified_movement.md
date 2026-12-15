# EGGNOGG+ movement: verified in the game (instance 3)

Status: IN PROGRESS (partial report, updated after each batch). Scripts: `<scratch>/lab/movement/v2/`.
Outputs: `/home/user/eggnogg/.game/inst/3/out/<script>@<env>.txt`.

Batches so far: m01 (flat basics), m02 (attacks as movement, 500 px strategies), m03 (wall basics),
m04 (wall-jump range, climb search), m05 (exhaustive wall/shaft grids).

Lab note: the predecessor's way of removing the opponent (`lab.place(1, {x=60})`) does not work: the
opponent ends at x~532 in the centre room and causes fencing-mode walking near the left room edge. I park
the opponent frozen inside the solid ceiling (y=12, 0x0D=120 each tick). The predecessor's shaft numbers
(e06/e07) are unreliable (the test player died mid-climb).

## Key numbers measured so far

| quantity | unarmed | armed |
|---|---|---|
| run top speed (px/tick) | 2.519 | 2.100 |
| run first tick | +0.252 then v=0.9v+0.252 | +0.21 then v=0.9v+0.21 |
| time to 100 / 200 / 500 px running from standstill | 50 / 90 / 209 ticks | 57 / 105 / 247 ticks |
| standing jump: apex / air time | 23.85 px (1.49 tiles) at tick 19 / 36 ticks | same |
| standing jump holding a direction: length | 47.6 px | 47.6 px |
| running jump: apex / length / air time | 22.95 px / 60.1 px / 36 | 23.85 px / 58.2 px / 36 |
| jump hold length 1..40 ticks | apex always 23.85 (no jump cut) | same |
| landing buffer (jump pressed before landing) | fires on the landing tick if pressed 0..9 ticks before | same |
| coyote | jump works on the leave tick and the 5 ticks after (6 ticks) | same |
| stance glide after releasing a full run | 15.4 px, stops after ~30 ticks | 12.8 px |
| slide from full run (hold down) | 61.3 px until |vx|<=1 (36 ticks), stops at 68.6 px (54 ticks) | 44.7 px / 51.9 px |
| slide entry earliest | run tick 6 (run timer > 4), needs |vx| > 1 | needs 7 run ticks (vx 1.07) or you get a duck |
| duck-walk / prone crawl | 0.250 / 0.244 px/tick | same |
| wall jump | vx = 2.00 away, vy -2.60 / -2.05 / -1.68 (1st/2nd/3rd), max 3 per air time | same |
| wall-jump range | feet x less than 6.0 px from the wall face (5.99 works, 6.00 does not) | same |
| wall cling | hangs at vy = 0 forever; pressing away/up does nothing; down slides | same |
| highest wall mounted, single wall, start touching | 1 tile: plain jump; 3 tiles: 41 ticks; 4 tiles: 64 ticks; 5: impossible | same |
| max feet height reachable from the floor with walls | 72.2 px (4.5 tiles) | same |

(Full sections follow as batches complete.)
