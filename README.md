![BaroDrugs](media/banner.jpg)

# BaroDrugs

A drug mod for [Barotrauma](https://barotraumagame.com/) (game version 1.15.41.0).

Life in a submarine under Europa's ice is rough, and someone on board is going to look for a way out. BaroDrugs adds drugs as a full loop instead of a single item: get seeds from a dealer, grow and dry your own, use it or sell it, and live with what it does to you. Marijuana is the first one. More are planned.

### Grow your own

Plant a seed in a planter, keep it watered and lit, and harvest the fresh buds. Dry them in the wall mounted drying rack (3 slots, built from steel and plastic) to get marijuana.

![A grown plant in a planter](media/plant.jpg)

### Roll and smoke

Cigarette paper is fabricated from 2 organic fiber, a blunt from 1 marijuana and 1 paper. Hold the right mouse button to smoke.

The high does not hit at once. Smoke is absorbed over about half a minute, so you can have a second one while you still feel fine and regret it later.

![Smoking a blunt](media/smoke.gif)

There is also the Knoppers Blunt (1 blunt and 2 marijuana). The walls breathe and you can barely see. You should not smoke it.

### Quality

Every seed, bud and blunt carries **cannabis quality** from 1 to 3 stars. It decides how good the high is. Seeds and fresh buds also carry **yield** from 1 to 3 stars, which gives a 0 %, 35 % or 75 % chance of an extra bud. Both are inherited from the seed, shown in the item tooltip, and different qualities do not stack.

The only way to better genes is to deconstruct fresh buds. Each bud turns into a seed or, by bad luck, into organic fiber (10 %, 20 % or 30 %, by its higher value). A seed rolls both values separately:

| | 1★ to 2★ | 1★ to 3★ | 2★ to 3★ | lose a star from 2★ / 3★ |
|---|---|---|---|---|
| Cannabis quality | 12 % | 2 % | 15 % | 15 % / 20 % |
| Yield | 9 % | 1.5 % | 11 % | 15 % / 20 % |

The better one value already is, the harder it gets to raise the other: its upgrade chances are halved next to a 2★ and cut to a fifth next to a 3★. The deconstructor shows the odds for the bud that is next in line.

### The high

| High | What happens |
|---|---|
| below 70 | A good high: **Hyperactivity** (movement, swimming, melee speed) and **In the Flow** (repair speed), but your skills drop a bit |
| 70 to 90 | Bad trip: drunken walk, stumbling, nausea, paranoia with hallucinations, heartbeat in your ears |
| over 90 | Knocked out and trembling |
| over 100 | You forget to breathe. The higher you are, the faster you suffocate |
| 150 | Death |

Better weed is kinder, lasts longer and hits harder when you overdo it:

| | 1★ | 2★ | 3★ |
|---|---|---|---|
| Buffs | +10 % | +20 % | +35 % |
| Skills (good high / bad trip) | -10 / -20 | -5 / -10 | -3 / -5 |
| Screen effects and paranoia | full | weaker | weakest |
| Stumble every | 10-18 s | 20-30 s | 35-50 s |
| Nausea every | 15-20 s | 30-40 s | 60-80 s |
| High wears off (from 70) | 3 min | 4 min | 5 min |
| Knocked out (from 100 to 90) | 1 min | 1.5 min | 2 min |

One blunt smoked in one go lands you in a short bad trip. Two in a row will probably kill you unless someone helps.

Only one quality is active at a time. When a better one kicks in, the weaker high is gone.

![Bad trip](media/badtrip.gif)

### Find the dealer

Look for the purple leaf in outposts. The dealer sells seeds and marijuana, and is the only one who buys them.

![The dealer's store](media/store.jpg)

## Installation

1. Subscribe to [LuaCsForBarotrauma](https://steamcommunity.com/sharedfiles/filedetails/?id=2559634234) on the Steam Workshop and enable it. Quality, smoking and the dealer are written in Lua.
2. Clone this repository into Barotrauma's `LocalMods` folder.
3. Enable **BaroDrugs** in the content package list.

## Status

Work in progress, built and tested in singleplayer. Multiplayer sync is not handled yet.

Some values are still set for testing: the dealer spawns in every outpost (the target is 40 %) and plants grow faster than they should.

If the Lua scripts are not running (check the F3 console), blunts do nothing and deconstructing a bud gives nothing. Run `cl_reloadluacs` or restart the game.

## Roadmap

### Marijuana

- [x] Dried marijuana
- [x] Cigarette paper, crafted from organic fiber
- [x] Blunt
- [x] Knoppers Blunt, the one you should not smoke
- [x] High effect with skill penalties
- [x] Bad trip when you smoke too much: stumbling, nausea, hallucinations, knockout
- [x] Custom status icons and smoke particles

### Growing

- [x] Marijuana seeds and a custom plant
- [x] Fresh buds, deconstructable for more seeds
- [x] Wall mounted drying rack with 3 slots
- [ ] Compost for excess material

### Dealer

- [x] Dealer NPC that can appear in outposts
- [x] Own store, the only place to buy seeds and sell marijuana
- [x] Custom map icon

### Quality

- [x] Yield, 1 to 3 stars: more buds per plant
- [x] Cannabis quality, 1 to 3 stars
- [x] Seeds pass both values to their buds, and buds keep quality through drying and rolling
- [x] Deconstructing buds is the way to better seeds, with a risk of downgrade or losing the bud
- [x] Odds shown in the deconstructor
- [x] Quality stars in item tooltips, separate stacks per quality

### Effects and overdose

- [x] Delayed onset: smoke is absorbed over time
- [x] Buffs that grow with quality: Hyperactivity and In the Flow
- [x] Skill penalties, screen effects, stumbling and nausea that depend on quality
- [x] Overdose: suffocation and death
- [ ] Medicine that pulls you out of an overdose, a job for the doctor

### Side effects and addiction

- [ ] Random side effects per drug, each with its own chance
- [ ] Unresponsiveness and input delay
- [ ] Marijuana addiction, much slower than morphine
- [ ] Marijuana as an alternative to opioids
- [ ] Substitute drug for getting clean: expensive or hard to make, no buffs, milder downsides
- [ ] Withdrawal: vomiting, psychosis, fake enemies on board and on sonar
- [ ] Hangover
- [ ] Pills for hangover and side effects

### Missions and consequences

- [ ] Cargo salvage mission
- [ ] Smuggling mission
- [ ] Police or dirty cops (still an open idea): pay the fine or fight, and they may rob your sub
- [ ] Bad reputation means they bust you on the spot

### More gear and drugs

- [ ] Bongs and water pipes
- [ ] Drug based recipes (painkillers) for the medical fabricator
- [ ] Handheld, wall mounted drug fabricator
- [ ] Basic drug fabricator adds 20 percentage points to the seed upgrade odds, the upgraded one 35
- [ ] Combining drugs into new ones
- [ ] Mixing drugs with ethanol or morphine
- [ ] Harder drugs with overdoses
