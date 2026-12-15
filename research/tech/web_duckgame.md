# Duck Game Challenge Arcade and comparable challenge modes: research for the EGGNOGG+ training/arcade mod

Compiled 2026-12-15. Research only; no repository files were touched.

## 0. Sources and how reliable they are

- **Primary source (most reliable): the game's own code and data.** DuckGameRebuilt (github.com/TheFlyingFoool/DuckGameRebuilt) is a public, community-maintained rebuild of Duck Game's decompiled C# source. It ships the original `Content` folder, which holds every challenge level (`deps/Content/levels/challenge/*.lev`) and the arcade room (`deps/Content/levels/arcade.lev`). I cloned it read-only, wrote a small parser for the binary `.lev` format, and pulled every challenge's name, story text, goal text, unlock requirement and full trophy table. The raw dump is at `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/research/duckgame_levels_dump.txt` and the parser at `/tmp/claude-0/-home-user-eggnogg/3ee48153-4d43-5b06-8e6e-24cc9bd4dadc/scratchpad/tools/parse_lev.py`. The code files I read are listed in section 1.10.
  - Caveat: Rebuilt tracks the final PC build (post-2020 update). Early 2015 versions had different ticket rules and some different thresholds. A Steam guide notes that the "dev has made some medals harder / easier".
- **Web: search snippets only.** In this cloud session WebFetch could not resolve steamcommunity.com, duckgame.fandom.com or psnprofiles.com, so I could not open those pages. Everything quoted from them comes from WebSearch result summaries. Treat those parts as secondary.
- Labels used below: **[code]** means verified in source or level data. **[web]** means from search results. **[inference]** means my own reasoning.

---

## PART 1: Duck Game Challenge Arcade

### 1.1 History and context
- At launch Duck Game was multiplayer only; the single-player arcade arrived in a November 2014 update [web: Wikipedia].
- The developer, Landon Podbielski, aimed for the game to be "as quick and accessible as possible": one-shot kills and rounds of roughly 10 to 30 seconds [web: GameCritics interview].
- Reviewers call the arcade "difficult single-player challenges" (Nintendo Wire), "more practice than a real mode" (Cog Connected) and "little more than glorified tutorials, with hats as the main reward" (Tech-Gaming). One blog found the arcade camera zoom so extreme it was unplayable [web].
  - Lesson: the arcade is respected as a skill-teaching and mastery layer, not as content in its own right.

### 1.2 Structure of the arcade room [code]
- **A walkable hub.** The arcade is a real level that you walk your duck around in (`ArcadeLevel`). You stand at a cabinet and press a button to open it. The camera zooms to that machine.
- **Cabinets (`ArcadeMachine`)** hold exactly **3 challenges each** (`challenge01..03`). Each cabinet has a name, a light style, a `requirement` and a `respect` value.
  - `requirement` is the number of challenges completed with any trophy (Bronze or better).
  - `respect` is described in the code as "How much Chancy needs to like you before this machine unlocks". It is compared against the "challenge skill index": the sum of trophy levels across all available challenges, divided by 4 × the number of challenges. The levels are Bronze 1, Silver 2, Gold 3, Platinum 4, Developer 5.
  - So some machines need not just more clears but better medals on average.
- **Inside a machine, challenges unlock in order.** Card 1 is always open. Card N opens once card N−1 has any trophy (`ArcadeHUD.UnlockChallenges`).
- **The 10 cabinets in the shipped `arcade.lev`, with their challenges:**

| Cabinet (in-game name) | Unlock rule | Challenge 1 | Challenge 2 | Challenge 3 |
|---|---|---|---|---|
| target missions | open | Step 1: Office Raid | Step 2: Intel | Step 3: Headquarters |
| variety zone | open | obstacle course | death ray 101 | Swing Shoes |
| Chainsaw Racing | 1 trophy | OPEN ROAD | PRO TOUR | grindy 500 |
| Weapon Training | 5 trophies | Grenade Launcher 101 | Magnum Training | Chaingun Jetpack |
| variety zone 2 | 10 trophies + respect 0.2 | Mace Face | Phaser 101 | Swing Shotgun |
| Office Work | 11 trophies | working late | door crasher | industrial shootout |
| super saw duck | 14 trophies + respect 0.3 | Wall Jump 101 | Woah, Spikes! | Super Duck Champ |
| Teleporters | 16 trophies + respect 0.4 | tele twister | labyrinth | duck dodger |
| Variety Zone FINAL | 0 / 0, unlit, basement | ascension | Sniper 101 | Swing Mace |
| Variety Zone FINAL II | 0 / 0, unlit, basement | Gun Jumper | Rebound 101 | Saw Champion |

  - The two FINAL cabinets have no trophy requirement but sit at the bottom of the map (y ≈ 407, below a door). The shop sells "Chancy's Key – The key to the basement, where some tricky machines are!" for 180 tickets, and the Steam achievement "Basement Dweller" is for unlocking the arcade basement.
  - **[inference]** So the FINAL machines are gated by buying the basement key.
- **Unlock moment.** When a machine unlocks, the arcade enters an `UnlockMachine` state. The camera flies to each newly unlocked machine in turn, about 1 second apart, and shows it lighting up.
- **Chancy's special challenges (9).** Each has a `requirement` string such as `B18` (18 Bronze trophies) or `P20` (20 Platinum trophies), plus a `prevchal` (the base challenge it remixes). From the editor tooltip: "Chancy will offer this challenge as a special challenge after PREV is completed, if REQUIRES is met". Every one is a harder twist on a base challenge, pitched in Chancy's voice:

| Chancy challenge | Requires | Remix of | Chancy's pitch (verbatim) |
|---|---|---|---|
| Working even later | B6 | working late | "Hmm, do you really need crates to break windows? Bet you cant break all the windows just slammin into em." |
| All Backwards | G6 | obstacle course | "Woah dude have you tried doing the obstacle course backwards?" |
| Spike Shotgun | S8 | Swing Shotgun | "Swing shotgun is way harder when the ground is lava." |
| Duck Dodger V.2.0 | P8 | duck dodger | "Duck Dodger gets you pretty jumpy. It's way more fun in a cramped space." |
| Timing is Hard | S12 | Sniper 101 | "...the sniper challenge is all about timing. Ya think it's a bit too easy though?" (the gun becomes a Death Ray) |
| Turbo Chainsaw | G15 | PRO TOUR | "DUUUDE! I souped up the chainsaw. It is a BEAST now!" |
| Swing Mace Pro | B18 | Swing Mace | "...I bet you can't do it without a helmet on." |
| Grenade Launcher 102 | G24 | Grenade Launcher 101 | "I got bored, so I added some snipers and a jetpack and cool boots." |
| Shortsighted Saws | P20 | Super Duck Champ | "Wow. You are gonna HATE this!" |

- **Totals.** 30 machine challenges + 9 Chancy challenges = **39 challenges**. This matches a Steam thread titled "All 39 Platinum Medals...". Five more challenge levels ship but are unused (Ball And Chain, Open Road (star version), Chainsaw Climbing, Launcher Training, jet arcs), plus two preview duplicates.
- **Other room features.**
  - **Picture frames (`ArcadeFrame`).** Each frame has its own requirement, such as `G11` or `P18`. When you set a new best at Gold or better and a frame is free, the game takes a screenshot of the moment you won and hangs it in a frame on the arcade wall (`ChallengeLevel`, `saveData.frameImage`). Your best moments literally decorate the hub.
  - A hat console and the prize table, which is Chancy's shop.
  - In later versions, the "Plug" / "[QC] WUMP" machine: "Chancy's Sister. Machine behind me plays user challenges, as well as obscenely hard challenges I made myself!", plus a daily "Imported Machine" of workshop challenges.

### 1.3 Trophies (medals) [code]
- **Six tiers per challenge** (`TrophyType`): Baseline (the rules and limits), Bronze, Silver, Gold, Platinum, Developer.
- **The editor tooltips give the design intent verbatim:**
  - Bronze: "This one should be pretty easy."
  - Silver: "You're getting there!"
  - Gold: "Someone should win this when they've become pretty good at your challenge."
  - Platinum: "A hidden trophy that should be pretty tricky to get."
  - Developer: "Your very best score goes here, it should be harder to get than Platinum!"
- **Visibility.** Only Bronze, Silver and Gold are shown, both on the challenge card (`ChallengeCard`) and on the results screen. Platinum and Developer are hidden. The fandom wiki agrees: "Missions will tell you the requirements for achieving Bronze, Silver, and Gold awards, but not the last two" [web]. Steam players complained: "it doesn't even say what the platinum time is" [web].
- **Each tier can require any mix of:** goodies collected, targets broken, time ≤ T (whole seconds plus hundredths). Baseline holds the hard rules: "You must always collect exactly this many goodies", "...knock down exactly this many targets", "Time Limit: You have at most this much time".
- **Two challenge families:**
  - **Race to finish:** time thresholds; Bronze is usually "ANY TIME" (just finish).
  - **Score attack:** a fixed time limit, usually 60 s (30 s for Mace Face, 90 s for the teleporter ones); thresholds are target counts.
  - If thresholds rise as times rise, the code treats it as a "reverse time limit" (survive this long).
- **Win and lose evaluation, every frame (`ChallengeMode.Update`).** Tiers drop off as soon as they become impossible, such as the time passing their limit. When no eligible tiers remain, the challenge ends and awards the best tier won.
  - In score-attack levels, dying after already reaching a tier ends the run with that tier rather than restarting.
  - A "MAX TROPHY" speedrun option ends the run the instant a chosen tier is reached.
- **Developer medal bonus.** Getting any Developer medal unlocks an "ADVANCED" item in the arcade pause menu with "SPEEDRUN SETTINGS". "Speedrun Mode ... will fix the random generator to make target spawns deterministic" (RNG seed 1337), and "MAX TROPHY" (Off/Bronze...Developer) ends a run on reaching that tier. A clock icon shows in the corner while speedrun mode is on.
  - Lesson: deterministic RNG is required for fair times and ghosts.
- **Rewards.** Steam players report "Dev medals give no extra tickets compared to platinum, but you do get a fancy hat with cape if you manage to get all dev medals" [web; the hat part was not verified in code]. Steam achievement "Arcade Master": best trophy in all challenges [web].

### 1.4 Complete challenge list with trophy requirements [code, from the level files]

- Times are seconds ("6.16" means 6 s plus 16 hundredths). "any" means just finish within the baseline limit. Target counts are "N targets within the time limit". Dev = Developer.
- The skill column is my **[inference]** from the goal text, story text and props in each level.

**target missions** (story arc: "We have a 3 step plan for shutting down Corptron")

| Name | Goal text (verbatim) | Rule type | Limit | B / S / G / P / Dev | Props | Skill taught |
|---|---|---|---|---|---|---|
| Step 1: Office Raid | "Break all the targets." | clear all, timed | none | any / 40 / 20 / 16 / 11 s | 24 target ducks, AK47, shotgun, pistols, snubby | route + weapon swapping |
| Step 2: Intel | "Break the targets, Get the Case, Escape." | multi-stage: clear, carry, exit | none | 90 / 40 / 28 / 20 / 14 s | 17 targets, suitcase goody, key, jetpack | sequencing objectives |
| Step 3: Headquarters | "Break all the targets." | clear all | 75 | 75 / 45 / 30 / 22 / 17 s | 19 targets, chaingun, jetpack, boots, key, grenade | everything combined (finale) |

**variety zone**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| obstacle course | "Collect all the stars." | collect all, timed | 60 | 60 / 20 / 16 / 14 / 13 s | 20 star goodies, springs, crates, windows | movement routing |
| death ray 101 | "Get as many targets as you can and watch the sides!" | score attack | 60 | 15 / 25 / 35 / 40 / 46 targets | 16 targets, HugeLaser (charge-up), jetpack, springs | charged-weapon timing |
| Swing Shoes | "Break as many targets as possible." | score attack | 60 | 12 / 22 / 30 / 35 / 40 | grapple + boots, 7 targets (random) | grapple swinging, stomps |

**Chainsaw Racing**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| OPEN ROAD | "Slide with chainsaw to grind and reach the goal." | reach goal | none | any / 25 / 13 / 9 / 6.16 s | chainsaw, crates, doors, arrow signs | chainsaw slide-grind |
| PRO TOUR | "Reach the finish" | reach goal | none | any / 35 / 23 / 19 / 17.50 s | 66 spikes, springs, waterfalls, danger signs | grind under pressure |
| grindy 500 | "Race as many laps as possible." | laps in time | 60 | 2 / 3 / 4 / 5 / 7 laps | lap goodies, springs, teleporters, keys/doors | consistent looping |

**Weapon Training**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| Grenade Launcher 101 | story: "If you hold down shoot, you can do arc shots" | score attack | 60 | 10 / 18 / 25 / 30 / 45 | grenade launcher, 11 targets | charge-to-lob aiming |
| Magnum Training | "Break all the targets." ("Use kickback to your advantage to hit higher targets!") | clear all | 25 | 25 / 18 / 11 / 7 / 6.50 s | 3 magnums, 11 targets | recoil as movement |
| Chaingun Jetpack | "Break all the targets." | clear all | 30 | 30 / 22 / 18 / 13 / 12 s | chaingun + jetpack, 29 targets, windows | recoil + flight |

**variety zone 2**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| Mace Face | "Break as many targets as possible." (chained to a spiky ball) | score attack | 30 | 8 / 14 / 20 / 25 / 35 | mace collar, 4 random targets | momentum flail control |
| Phaser 101 | "Break as many targets as possible." | score attack | 60 | 20 / 30 / 40 / 45 / 50 | phaser, teleporters, vertical doors | weapon + teleport |
| Swing Shotgun | "Break as many targets as possible." | score attack | 60 | 10 / 18 / 30 / 35 / 40 | grapple + combat shotgun | grapple + aim |

**Office Work**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| working late | "Open all the windows." | destroy all (windows), timed | 60 | any / 45 / 30 / 25 / 17 s | 16 windows, 11 crates | throwing physics props |
| door crasher | "Renovate the office by removing all the doors." | destroy all (doors) | none | 40 / 20 / 14 / 11 / 8 s | 12 doors, shotgun, barrels | environmental destruction |
| industrial shootout | "take down as many targets as you can." | score attack | 60 | 20 / 35 / 50 / 60 / 70 | 39 targets, 7 pistols, shotguns, snipers, grenade | fast weapon cycling |

**super saw duck**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| Wall Jump 101 | "Climb to the goal" ("Check out these cool shoes!") | reach goal | none | any / 25 / 15 / 11 / 6 s | wall boots | wall jumping |
| Woah, Spikes! | "Climb to the goal" | reach goal | 90 | 90 / 40 / 25 / 20 / 18 s | wall boots, saws, rope | wall jump under hazard |
| Super Duck Champ | "Reach the goal" ("only the very best can beat it!") | reach goal | none | any / 40 / 24 / 18 / 12 s | 177 saws, wall boots | precision mastery |

**Teleporters**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| tele twister | "Break as many targets as possible." | score attack | 60 | 10 / 20 / 25 / 28 / 45 | grenades + teleporters | throwing items through teleporters |
| labyrinth | "Break all the targets." | clear all | 90 | 90 / 60 / 40 / 30 / 25 s | 14 teleporters, sword, 22 targets | spatial memory |
| duck dodger | "Break as many targets as possible." ("trapped in a tele-tunnel with killer target ducks!") | score attack, targets shoot back | 90 | 60 / 90 / 125 / 150 / 180 | quad lasers, item spawners | survival + aggression |

**Variety Zone FINAL (basement)**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| ascension | "Ascend to the top of the tower of spikes." (sign: "easy way, or the hard way") | reach goal | none | any / 30 / 18 / 14 / 7 s | jetpack, 223 saws, key/door, EASY/HARD signs | jetpack control; risky shortcut |
| Sniper 101 | "Break as many targets as possible." | score attack | 60 | 10 / 18 / 28 / 32 / 45 | sniper, springs, windows | timing shots |
| Swing Mace | "Break as many targets as possible." | score attack | 60 | 10 / 15 / 20 / 25 / 28 | grapple + mace + helmet | flail + grapple |

**Variety Zone FINAL II (basement)**

| Name | Goal | Rule | Limit | B/S/G/P/Dev | Props | Skill |
|---|---|---|---|---|---|---|
| Gun Jumper | "Reach the goal" ("You can get way higher if you use your gun!") | reach goal | 60 | 60 / 40 / 28 / 24 / 17 s | MagBlaster, in-level `TutorialGunJump` / `TutorialGunCrouchJump` signs | recoil jumping |
| Rebound 101 | "Break as many targets as possible" | score attack | 60 | 25 / 38 / 45 / 52 / 58 | LaserRifle (bouncing beam) | bank shots |
| Saw Champion | "Reach the suitcase." ("You'll need to learn to fly.") | reach goal | none | any / 28 / 18 / 12 / 9.50 s | AK47 + wall boots, 97 saws | recoil flight |

**Chancy specials (thresholds)**

| Name | Rule | B / S / G / P / Dev |
|---|---|---|
| Working even later | windows without crates, 60 s | any / 45 / 30 / 25 / 22 s |
| All Backwards | 19 stars, 35 s | 35 / 25 / 20 / 17 / 16 s |
| Spike Shotgun | score, 60 s | 10 / 15 / 20 / 25 / 30 |
| Duck Dodger V.2.0 | score, 90 s | 80 / 120 / 140 / 180 / 200 |
| Timing is Hard | score, 60 s | 8 / 12 / 15 / 20 / 25 |
| Turbo Chainsaw | 3 laps | any / 90 / 70 / 60 / 49 s |
| Swing Mace Pro | score, 60 s | 7 / 10 / 13 / 16 / 20 |
| Grenade Launcher 102 | score, 60 s | 10 / 15 / 20 / 25 / 30 |
| Shortsighted Saws | reach goal | any / 50 / 30 / 22 / 12 s |

**How the thresholds scale relative to the Developer result** [code, computed across all 39 challenges]

| | Bronze | Silver | Gold | Platinum | Developer |
|---|---|---|---|---|---|
| Time challenges (21): threshold ÷ Dev time, median (range) | just finish (any) | 2.65× (1.5–4.3) | 1.75× (1.2–2.6) | 1.29× (1.06–2.0) | 1.0 |
| Score challenges (18): threshold ÷ Dev score, median (range) | 0.33 (0.22–0.43) | 0.50 (0.40–0.66) | 0.68 (0.56–0.80) | 0.83 (0.62–0.90) | 1.0 |

- Rule of thumb from Duck Game itself:
  - Bronze = just complete.
  - Silver ≈ 2.5× dev time, or half the dev score.
  - Gold ≈ 1.75× dev time, or two-thirds of the dev score.
  - Platinum ≈ 1.3× dev time, or 83% of the dev score.
  - Developer = the author's personal best.
- Challenge length: Dev times are 6–25 s and time limits mostly 25–90 s. Score attacks are 30/60/90 s.
- Typical goal-run length: 10–40 s for a decent player.

### 1.5 Moment-to-moment flow [code, `ChallengeLevel.cs`; 60 fps]
1. **Selecting.** Walk to a cabinet and press. A list of three "cards" slides in.
   - Each card shows: a 38×38 thumbnail; the name; the goal text in blue; your best result ("BEST" string); and the Gold, Silver and Bronze requirements with medal icons ("ANY TIME", "0:20.00", "|LIME|25 TARGETS").
   - Earned medals hang off the card as ribbons. A locked card shows "?" characters.
2. **Loading.** The level fades in. The duck spawns with spawn-line effects and a "pullPin" sound. Physics are frozen.
3. **Countdown (about 1 s).** Text in the middle of the screen at 2× scale with a black outline: "GET" (preStartDing), then "READY" (preStartDing), then a "ding". On the ding, physics unfreeze, the timer starts and the music ("Challenging") starts.
   - The same mini-countdown replays after unpausing, so pausing can't be used for a free look.
4. **HUD during play** (corner boxes: black boxes with white text that slide in):
   - **Bottom-right timer.** It counts **down** when there is a time limit, turns red under 10 s and beeps each second for the last few seconds ("cameraBeep"). Otherwise it counts up. Format mm:ss.hh.
   - **Bottom-left counter.** Shown in target or goody challenges: an icon (reticle, star, lap flag or suitcase) plus "n/max" (or just n in open-ended score attacks). Any change pops a "tinyTick".
   - **No live trophy preview** in the HUD. You compare against the thresholds you read on the card.
5. **Death.** Three frames after the duck dies, a restart is queued (unless a tier is already secured; see 1.3). There is a fade of about 0.4 s and the level reloads at double transition speed with no pre-spawn delay. Then the GET/READY countdown runs again.
   - Total death-to-control is roughly 1.5–2 s **[inference from the timer constants]**.
6. **Manual restart.** Through Pause → "RESTART!" (the first item), or on the results screen, where CANCEL = RETRY. There is no dedicated one-button instant restart in the code I read.
7. **Completion.**
   - On the deciding frame the timer stops, the music stops, and either "scoreDing" (win) or "recordStop", a record-scratch (fail), plays.
   - After a beat: "challengeWin", "developerWin" (special jingle) or "challengeLose". The big text reads "WIN!", "WOAH!" (developer) or "LOSE!".
   - The results panel is titled with the challenge name between wing glyphs. It has:
     - A big trophy image (60×58 sprite, frame per tier).
     - "TIME 0:14.22  GOLD": the time in lime if it's a new best, red otherwise, with the tier name in tier colour, or "FAILED!".
     - "BEST 0:13.90" in the colour of your best tier.
     - The Gold, Silver and Bronze thresholds.
   - Buttons: "RETRY" (cancel) and "CONTINUE" (select). The save happens immediately.
8. **Back in the arcade (staged reward sequence, `ArcadeHUD`).** Each step is spaced about 1–2 s apart:
   - The card list returns.
   - On a new best or new trophy, the medal ribbon drops onto the card ("landTV" thunk) and 40 confetti pieces burst with a "dacBang".
   - The tickets count up with a "ching".
   - If the next card unlocked, it plays an unlock animation.
   - When you leave the machine, any newly unlocked cabinets get a camera fly-over and light up.
   - A new Gold+ best can also hang a photo of your run in a wall frame.

### 1.6 Tickets and Chancy's shop [code]
- **Tickets are derived, not stored.** The count is the sum over arcade challenges of: Bronze 15, plus 5 more for Silver, plus 5 more for Gold, plus 12 more for Platinum (`Challenges.valueBronze/Silver/Gold/Platinum`), minus the cost of everything bought.
  - That makes a maximum of **37 tickets per challenge**. Developer adds nothing.
  - Steam threads from 2015 show players confused by ticket totals; the developer replied that awarding was being changed to "depend on challenges passed and unlocks bought" [web].
- **Chancy** is the shopkeeper NPC (a duck). The shop opens as an unlock tree screen (`UnlockScreen`, `UnlockTree`). Items have prerequisites, and locked ones show teaser lines: "Wonder what this one is?", "I think you're gonna like this one.", "This one is just perfect for you.", "Yeah this ones out of stock."
- **What tickets buy** (the stock list in `Unlocks.cs`):

| Item | Cost (tickets) | Chancy's description (verbatim) |
|---|---|---|
| Moon Gravity | 15 | "Ain't it time you got higher?" |
| Start With Helmet | 20 | "You're tired of being crushed?" |
| Hat Pack 1 | 20 | "Some hats." |
| Start With Shoes | 20 | "The most stylin' unlock around." |
| Presents for Winners | 25 | "It's probably just a rock." |
| Exploding Props | 30 | "Watch where you shoot, OK?." |
| Ammo, Infinite | 35 | "Just shoot. Don't even aim." |
| QWOP Mode | 35 | "Practically impossible." |
| Hat Pack 2 | 40 | "More hats!" |
| Empty Guns Explode | 40 | "Hey, watch your ammo count." |
| Live Grenade On Death | 45 | "Makes death deadly." |
| Start With Jetpack | 50 | "You love it." |
| Chancy's Key (basement) | 180 | "You'll need this for the basement." |
| Ultimate Champion hat | 180 | "A hat only for the very best!" |

  - Nearly every reward is a **multiplayer modifier or cosmetic**. The arcade feeds the main game.
  - Chancy also pitches the special challenges in a jokey voice (table in 1.2) and offers new ones as you progress ("Chancy will show up later on with special challenges for more tickets", per the developer on Steam) [web].

### 1.7 Challenge props and their behaviour [code]
- **TargetDuck.** A wooden duck cutout that pops up. Editor properties:
  - `time` (how long it stays up, or infinite)
  - `autofire` (it can hold and fire a gun at you, as in "duck dodger")
  - `random`, `maxrandom`
  - `dropgun` (drops its gun when hit)
  - `speediness`
  - **Only counts while up.**
  - Hit feedback: a "ting" with random pitch 0.7–0.8 and ±0.2 variation, plus "targetRebound" when shot; 4 wood-debris particles thrown in the bullet's direction; 2 feathers; it drops what it held. Grapple and mace hits play "grappleHook".
- **Sequences (`SequenceItem`, `RandomController`).** Targets and goodies have an `order`. Order-0 items start active. A `RandomController` defines:
  - "Max_Up: How many Targets/Goodies can be active at once"
  - "Delay: The delay (in seconds) before new Targets/Goodies popup"
  - "Continuous: keep popping up forever" (used for score attacks)
  - Ordered/random groups, and waiting on the previous group
  - The challenge flag `random`: "activate a random target sequence whenever all targets are down".
- **Goodies.** Star goody (stars), lap goody (finish flag / lap; also the end goal of reach-goal levels), suitcase goody (carry or reach the case), InvisiGoody (invisible lap trigger). Collecting one plays a collect sound.
- **GoalType ("A special Target goal for your challenge (Destroying Crates, for example)").** Tracks objects to destroy: windows, doors, yellow barrels. Optionally "Penalize_Misses" (points lost when a Destroy object falls off the level). Special modes:
  - Survival: lose if you die.
  - Suicide: win if you die.
  - Butterfingers: lose if you are not holding something; "should be paired with an Equipper!"
- **Equipper / ItemSpawner / FreeSpawn.** These set the loadout. Each challenge is built around one or two items given at spawn: wall boots, jetpack, grapple, chainsaw, mace collar, a specific gun.
- **In-world tutorial props.** `TutorialGunJump` and `TutorialGunCrouchJump` signs in "Gun Jumper"; arrow, up, danger and EASY/HARD signs. Instructions are mostly signposts in the level plus a one-line goal, not text boxes.

### 1.8 What players praise and complain about [web unless noted]
- **Praise:**
  - Variety: "obstacle courses and target practice to chainsaw racing and jetpack-piloting while mowing down ducks with a chaingun" (Nintendo Wire).
  - Short, punchy runs.
  - The jokey flavour text (Chancy, LT. Duck Captain, Dr. Duck, Corptron).
  - It works as weapon practice for the multiplayer.
- **Complaints:**
  - It's hard ("Unlocks through Challenges are too hard to acquire" thread).
  - Platinum and dev targets are hidden, so you can't tell how far off you are.
  - Ticket math was confusing early on.
  - Progress-wipe and arcade bugs (PSN guide: do the arcade in one session).
  - Extreme camera zoom in single player.
  - Hats as rewards felt thin to some ("glorified tutorials").
  - CGMagazine on the core game: "rarely felt in control" amid the chaos, a caution about readability under heavy juice.

### 1.9 How Duck Game makes actions feel good
- **[web]** One-hit kills and 10–30 s rounds (Podbielski); reviewers single out "feathers flying when you shoot".
- **[code]** Across the codebase:
  - `Graphics.flashAdd` (screen flash) is called in 31 places and controller rumble in 71.
  - Many sounds play with randomised pitch.
  - Hits always spawn type-appropriate debris (wood chips for targets, feathers for ducks).
  - Challenge results stack several audio stings (ding, record-scratch, win jingle, special dev jingle).
  - There is a 3-beat start (GET / READY / ding).
  - The HUD ticks on every point.
  - Reward ceremonies are spaced with deliberate pauses (confetti, ribbon thunk, ticket ching, unlock fly-over).
  - The user's own memory notes for this project already cite Duck Game's empty-gun "shake, click, smoke" as the model for out-of-ammo feedback.

### 1.10 Code files read (all under /home/user/theflyingfoool/duckgamerebuilt/DuckGame/src/)
- `DuckGame/Special/ChallengeMode.cs`, `ChallengeData.cs`, `Challenges.cs`, `ChallengeLevel.cs`, `GoalType.cs`, `Goody.cs`, `Unlocks.cs`
- `DuckGame/Levels/Challenge/ArcadeLevel.cs`, `ArcadeMachine.cs`, `ArcadeHUD.cs`, `ChallengeCard.cs`, `Chancy.cs`, `UnlockScreen.cs`
- `MonoTime/ChallengeTimer.cs`, `DuckGame/HUD.cs`, `DuckGame/CornerDisplay.cs`, `DuckGame/Stuff/TargetDuck.cs`
- Data: `deps/Content/levels/arcade.lev` and `deps/Content/levels/challenge/*.lev`

---

## PART 2: Comparable designs (the mechanism worth stealing)

**TowerFall Ascension: Trials** [web: TowerFall wiki, Steam threads, reviews]
- Each trial is a small room of straw dummies (and chests) to destroy as fast as possible. "The clock starts once you move", so there is no countdown and you start on your own input.
- Tiers: Gold, then Diamond ("requires use of some advanced techniques in a much shorter time constraint"), then a secret **Red Pearl** for beating the hidden developer time ("The times aren't shown in-game, and you're supposed to find out when you beat them").
- Trial times are tiny (Diamond examples: 3.000 s, 2.500 s). Full Diamond run ≈ 2:24, full dev run ≈ 1:35. The timer shows thousandths.
- Why it works:
  - Rooms are readable at a glance (every target is on screen).
  - Each room is a puzzle of route plus technique (dodge-catching, bolt bounces).
  - Restarts are instant.
  - The hidden top tier creates a discovery moment.
  - Dev times roughly 0.66× Diamond show how far a hidden tier can sit beyond the visible ones.

**Nidhogg 1 and 2 single player** [web]
- N1: a timed ladder of AI opponents (sources say 12 or 16, across four areas). No saves, so it's one sitting and the goal is speed. A beginner takes about 40 minutes.
- The AI is criticised as exploitable or "atrocious".
- N2: a 10-stage arcade where the AI "becomes more aggressive and obtains new behaviors and play-styles in later levels".
- I found no tutorial worth noting.
- Lesson **[inference]**: in a Nidhogg-family game, AI duels make a weak mastery test. Authored, deterministic challenge rooms (targets, gates, scripted dummies) give fairer, comparable times.

**Fighting-game teaching modes** [web, plus general knowledge where marked]
- **Killer Instinct (2013) Dojo:** 32–36 lessons from basic movement to frame traps and reading frame data. Reviewers call it the best at actually teaching beginners. Training adds frame data and hitbox viewers.
- **Skullgirls:** an ordered curriculum: buttons → blocking → throws → meter → combos → ranges and attack height → per-character. Praised because its lessons transfer to other fighting games.
- **Them's Fightin' Herds:** an interactive tutorial covering basic → advanced plus hidden systems (stun boxes, recovery frames), and exposes hitboxes and frame data. A "living, actionable tutorial".
- **Guilty Gear Xrd / Strive Mission mode:** 120+ missions by difficulty, covering mechanics, character interactions and matchups.
  - **[general knowledge, not verified this session]** Missions include a "Demo" playback that shows the CPU doing the task, with an input display, and you retry instantly.
  - Strive's training has a virtual controller and input history [web].
- **Smash "Break the Targets":**
  - N64/Melee: a hand-made course per character that demands that character's signature moves (Mario must use Fireball; Ness must use PK Thunder).
  - Brawl moved to five generic courses with no required moves, and the teaching power was lost.
- **Home-Run Contest [general knowledge]:** a 10 s window to damage a sandbag, then launch it with a bat. One number, one try, a few seconds long. Very replayable.
- Lessons:
  - Demo the exact inputs, then let the player try immediately.
  - One technique per drill; per-character or per-weapon courses that require the signature move.
  - Show hidden systems (frame data, active frames).

**Trackmania** [web]
- Four times per map: Author, Gold, Silver, Bronze. Author is the map-maker's validated run.
- A community view of what the medals mean:
  - Bronze: touching walls a few times without flipping.
  - Silver: clean but a loose line.
  - Gold: clean, good line, little time lost.
- One data point: Author 58.055, Gold 1:02, Silver 1:10, Bronze 1:28 (ratios 1.07, 1.21, 1.52).
- Ghosts of your PB (and others) race alongside you.
- Lesson: anchor every tier to a validated author run; describe tiers by quality of execution.

**Super Meat Boy** [web]
- An A+ par time per level, revealed after a completion. Getting A+ unlocks Dark World variants.
- Deaths don't count against the time; the level is learned, then run clean. Level-select replays show all your attempts at once **[general knowledge]**.
- Lesson: hide the exact top target until you've finished once; tie the remix unlock to time.

**N++** [web]
- A 90 s timer, with gold pickups adding time. One-hit death, infinite lives, instant retry.
- Optional layers of win state: exit, all gold, speed.
- Metanet's GDC talk covers designing one level for both "complete noobs and 10-year veterans".
- Lesson: a single room with several layered goals.

**Celeste** [web]
- Each mechanic is introduced in a low-risk space, then escalated and combined.
- Optional collectibles sit in harder side rooms.
- B-sides remix chapters at higher difficulty; golden strawberries require a whole chapter without dying.
- Assist mode is available.
- Lesson: one idea per room; remix rooms (Duck Game's Chancy specials do the same); an all-in-one deathless tier as the ultimate challenge.

**Dustforce** [web]
- Two independent grades: Completion (all dust cleaned) and Finesse (combo never broken; a hit, dying or idling breaks it). SS = S in both. S ranks earn keys that unlock levels.
- Lesson: grade execution quality, not just time. "No hit, never idle" maps well to a sword game.

**Rocket League custom training packs** [web]
- A pack is a playlist of single shots. Reset restarts the shot instantly. Mirror flips a shot to the weak side. Car start position and rotation can be varied.
- Community packs are curated by the developer.
- Lesson: drills as packs of 5–10 micro-scenarios; mirrored variants (EGGNOGG has two facing directions).

**Mirror's Edge time trials** [web]
- Courses are split into sections, each with three qualifying times (1–3 stars). A red ghost of your best (or a downloaded ghost) runs with you.
- The dev mode stripped out combat "to make it purely about movement and iteratively improving". Finding the optimal route is the fun.
- "Runner vision" shows a guide path that is "often not the fastest".
- Lesson: section splits plus a ghost; the guide path shows an easy route, and mastery means finding a faster one.

**Neon White** [web; sources conflict on exact gates]
- Medals: Bronze, Silver, Gold, Ace, plus a secret Red medal for beating the developers' times.
- Medals unlock "insight". Two accounts:
  - A Steam guide: gift and medal info at 1, ghosts at 2, hint at 3, leaderboard at 4.
  - Other guides: ghost at Silver, a shortcut hint at Gold, leaderboard at Ace.
- Every level has at least one big shortcut, so Ace is reachable.
- Designer Ben Esposito: "We struggled to generate 'fair' medal times", and they had to imagine newcomers. The developers became "too good", so the dev-time medal was made secret. Players still got all the secret medals soon after launch.
- Lessons:
  - Each medal should unlock the next learning aid (ghost → hint → leaderboard).
  - Design the shortcut that makes the top visible tier possible.
  - Hide the dev tier.
  - Expect a dev time to be beaten fast unless it's near-TAS.

**Spelunky / SpeedRunners** [general knowledge, not verified this session]
- Spelunky 2 dailies: one attempt, same seed for everyone, leaderboard.
- SpeedRunners: race-to-goal against rivals and ghosts.
- Lesson: a fixed seed for fairness.

**Speedrun UX** [web: LiveSplit community]
- Split timers. Gold split = your best-ever segment, even in a bad run. Sum of Best = the sum of best segments, your theoretical perfect run. PB comparisons per split (green/red deltas).
- Other standard practice tools **[general knowledge]**: input displays, slow motion, save states, instant restart, practice-from-section.

---

## PART 3: Recommendations for the EGGNOGG+ challenge arcade (opinionated)

**Structure and pacing**
1. **Groups of three.** Use cabinet-style groups of 3 challenges, unlocked in order. A new group opens on a total trophy count (Duck Game: 0, 0, 1, 5, 10, 11, 14, 16), and later groups also need an average-medal quality bar, like Duck Game's `respect`. That stops players skipping depth by grinding Bronzes. [1.2]
2. **Each challenge is built around one technique or one item.** Examples: stance-height parry, thrust, throw, slide-under, kick-disarm, punch, wall/door use. Name it like Duck Game's "101" levels ("Throw 101"). The capstone of each group combines its three techniques, like "Step 3: Headquarters". [1.4, Smash N64/Melee targets, Celeste]
3. **Short runs.** Goal-runs of 8–30 s at Gold. Dev times of 5–20 s. Score attacks of 30 s, never more than 60 s. Duck Game's dev times are 6–25 s; TowerFall's Diamond times are 2–3 s. [1.4, Part 2]
4. **Two challenge families with one shared HUD.** "Clear or reach as fast as possible" (time tiers) and "as many as possible in N seconds" (count tiers). This is Duck Game's whole design space and it is enough. [1.3]
5. **Remix challenges as a second layer.** After a base challenge has Silver or better, a host character offers a harder twist in a single funny line: "Throw 101... but the floor is lava", "Parry gauntlet without a sword". Gate them on medal counts (B6 … P20). [1.2 Chancy table, Celeste B-sides]

**Medal thresholds (five tiers)**

6. **Map the five requested tiers onto Duck Game's ladder:** Bronze, Silver, Gold, Platinum (hidden until earned), Developer/"Nogg" (hidden). This is easy → almost impossible. [1.3]
7. **Derive thresholds from a validated developer time `D`, recorded deterministically.**
   - Time challenges: Bronze = finish (or ≤ a generous hard limit, about 4–5×D); Silver ≈ 2.5×D; Gold ≈ 1.7×D; Platinum ≈ 1.25×D; Developer = D.
   - Count challenges: about 33% / 50% / 68% / 83% / 100% of the dev score.
   - These are Duck Game's medians. Then adjust by hand per level. [1.4 ratio table]
8. **Make Developer genuinely near-perfect.** It should be the author's best after real practice, close to a TAS. Neon White's devs found their visible times weren't fair and their secret ones fell fast; TowerFall dev times are about 0.66× Diamond. If you have a TAS time `T`, set Developer at T plus 3–8%. [Neon White, TowerFall]
9. **Design the shortcut that makes Platinum possible.** For each level, author at least one risky skip or tech line, as Neon White guarantees for Ace. Visible tiers should be reachable on the intended route; Platinum and Developer need the skip. [Neon White, ascension's "easy way / hard way" sign]
10. **Show three tiers, hide two.** Show Bronze, Silver and Gold up front. Reveal Platinum's number once Gold is earned, so players aren't left blind (a Duck Game complaint), and keep Developer secret until beaten (a TowerFall Red Pearl discovery moment). [1.3, 1.8]
11. **Store hundredths, award on exact comparison, and show the delta to the next tier on the results screen** (for example "GOLD −0.42"). Duck Game shows only the tier list; adding the delta fixes the "how far off am I" complaint. [1.5, 1.8]

**Start, fail, restart**

12. **Restart in under 0.5 s.** Use one dedicated button (for example holding Select, or a jump+attack chord) usable mid-run and on the results screen. Duck Game's death-to-control of about 1.5–2 s is too slow for a "very tight" feel; Rocket League, N++ and Meat Boy all reset almost instantly. [1.5, Part 2]
13. **Start the timer on first input** (TowerFall), not after a countdown. Optionally play a very short 2-beat "READY / ding" only on first entry. If you keep a countdown, never replay it on instant restart. Duck Game replays "GET/READY" every attempt, which adds dead time. [1.5, TowerFall]
14. **Death or failure is a fast, juicy, non-punishing beat:** a record-scratch-style sting, a quick freeze, then straight back to the start. In count challenges, a death after reaching a tier should bank that tier (Duck Game does this). [1.3, 1.5]
15. **Make every run deterministic** (fixed seeds, scripted dummy timings), so ghosts and times are comparable. Duck Game added this as "Speedrun Mode" after the fact. Build it in from the start. [1.3]

**Presenting goals without text**

16. **One-line goal plus iconography.** The goal box shows the target type icon (dummy, gate, flag, egg) and the count ("0/12"), like Duck Game's reticle, star and suitcase icons. Show the medal times next to medal icons. Story text is optional flavour. [1.5]
17. **Teach in the level, not in menus.** Use small in-world signs or arrows (Duck Game's TutorialGunJump signs, arrow and danger signs) and a first room that is only that technique at low risk, then escalate (Celeste). [1.7, Celeste]
18. **Every target is visible on the first screen, or its direction is pointed out.** TowerFall rooms fit on one screen. EGGNOGG's horizontal scrolling means you need an edge arrow for off-screen targets. [inference]

**Teaching a technique (show → try → test)**

19. **Three-step drill per technique:**
    - (a) A demo ghost performs it while an input display shows the exact presses (GG mission "demo" style).
    - (b) A practice room with unlimited retries and an optional slow motion (50%) toggle.
    - (c) The scored challenge.
    - [Fighting-game modes, speedrun practice tools]
20. **Unlock aids with medals, Neon White style:** Bronze unlocks your own PB ghost; Silver unlocks the Gold-tier "route hint" ghost; Gold reveals the Platinum time and a developer-route ghost; Platinum unlocks the developer ghost race. Each medal gives you the tool to earn the next. [Neon White]
21. **Optional input display and split timer overlay for speedrunners:** live delta to your PB ghost, gold segments, and Sum of Best when a challenge has checkpoints. [LiveSplit, Mirror's Edge sections]

**Reward loop and juice**

22. **Stage the reward ceremony in beats about 0.5–1 s apart:**
    - The win sting ("WIN!"; a special "WOAH!" jingle for Developer)
    - The results panel with big medal art and lime/red time colouring
    - Back on the challenge list: the medal drops onto the card with a thunk, confetti and a sound
    - The currency counts up with ticks
    - The next challenge unlocks with its animation
    - A new group's cabinet lights up with a camera pan
    - Duck Game spaces these deliberately; copy the rhythm. [1.5 step 8]
23. **Hit feedback on every target**, in the game's own white-primitive style:
    - A pitched "ting" with random ±0.2 pitch
    - Debris thrown along the hit direction
    - A one-frame flash
    - A HUD tick
    - Rising pitch on combos or streaks
    - Freeze frames only on the final target. (The user's stored direction asks that feedback live on the object itself, not as HUD icons.) [1.7; user memory]
24. **A "snapshot wall."** On a new Gold+ best, save a screenshot of the winning frame and show it in the challenge hub. It's cheap and very satisfying. [1.2 ArcadeFrame]
25. **A meaningful currency sink.** Tickets (Duck Game: 15/5/5/12 per tier, max 37) should buy things players want in versus play: cosmetics, mutators (moon gravity, start with a thrown sword), arena variants, and a "basement" of brutal challenges. Avoid hats-only rewards; reviewers called those thin. [1.6, 1.8]
26. **Sound states for the timer:** red text and a per-second beep in the last 5–10 s of a limit, and a distinct "new best pace" cue when you're ahead of your PB ghost at a split. [1.5]

**Readability and what to avoid**

27. **Keep the camera stable and not over-zoomed.** One reviewer found Duck Game's single-player zoom unplayable. Fix the framing per challenge. [1.8]
28. **Keep juice from hiding the information the player needs** (the CGMagazine "not in control" critique; the academic warning that juice can hide what matters). Keep targets, the player and the threat high-contrast. Shake at most 2–4 px and only on kills or big hits. [1.8, 1.9]
29. **Avoid opaque currency maths and hidden progress loss.** Derive tickets from medals the way Duck Game ultimately did, so nothing is ever lost, and save after every run. [1.6, 1.8]
30. **Don't make the AI-duel ladder the mastery test.** Nidhogg's AI arcade is criticised as exploitable. Use scripted dummies and gates for scored challenges, and keep AI duels as a separate, unscored "gauntlet". [Nidhogg]
31. **Mirror every drill.** Offer each challenge facing left and facing right, as Rocket League mirrors shots. Two-sided games create weak-side habits. [Rocket League]
32. **Add a "golden" meta-goal per group:** all three challenges back-to-back without dying or restarting (Celeste golden strawberry; Duck Game's `Next` property supports challenge-rush chaining). [Celeste; ChallengeMode.Next]

## Things not verified (blocked fetches)
- Exact text of the Steam "Medal Requirements" guide and the fandom wiki Challenge Arcade page. I used the game data instead.
- Whether all-Developer medals award a caped hat (claimed on Steam).
- The exact Neon White insight gates (sources conflict).
- Whether Guilty Gear missions have demo playback with an input display (from memory).
- Trackmania's default medal formula (one example only).
- If needed, allow these hosts in network settings to verify: steamcommunity.com, duckgame.fandom.com, psnprofiles.com.
