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

A good high makes you quicker on your feet and at repairs, at the cost of some skill. A blunt also heals a bit of damage (10, 14 or 18 points by its quality), a weak alternative to morphine.

![A bad trip ending in a fall](media/fall.gif)

### Quality

Every seed, bud and blunt carries **cannabis quality** from 1 to 3 stars. It decides how good the high is. Seeds and fresh buds also carry **yield** from 1 to 3 stars, which gives a 0 %, 35 % or 75 % chance of an extra bud. Both are inherited from the seed, shown in the item tooltip, and different qualities do not stack.

The only way to better genes is to deconstruct fresh buds. Each bud turns into a seed or, by bad luck, into organic fiber (10 %, 20 % or 30 %, by its higher value). A seed rolls both values separately:

| | 1★ to 2★ | 1★ to 3★ | 2★ to 3★ | lose a star from 2★ / 3★ |
|---|---|---|---|---|
| Cannabis quality | 12 % | 2 % | 15 % | 15 % / 20 % |
| Yield | 9 % | 1.5 % | 11 % | 15 % / 20 % |

The better one value already is, the harder it gets to raise the other: its upgrade chances are halved next to a 2★ and cut to a fifth next to a 3★. The deconstructor shows the odds for the bud that is next in line.

Better weed gives a stronger buff, a smaller skill penalty, milder screen effects and a longer high. When you overdo it, its side effects are more likely and worse.

Qualities add up. When you smoke a better blunt, the high you already have becomes the better one and keeps growing; a weaker blunt adds to the better high.

### Bad trip

Above 70 High you are in a bad trip: cold sweat, a drunken walk, a heartbeat and a picture that wobbles and splits into colours. It gets worse at 90 and again at 110, and it stays until the whole high is over. The buffs fade and do not come back. Above 90 you pass out, above 100 you stop breathing and 150 kills you.

On the way over 70 each side effect is rolled once (1★ / 2★ / 3★):

| Side effect | Chance | Lasts |
|---|---|---|
| Nausea | always | 30–60 s |
| Delayed input | 40 / 50 / 60 % | 30–60 s |
| Stumbling | 30 / 40 / 50 % | 30–60 s |
| Clumsiness (skills) | 30 / 40 / 50 % | 30–60 s |
| Psychosis | 20 / 30 / 40 % | 3 min |

When it is all over, a hangover slows you down for 30, 45 or 60 seconds.

### Addiction

Every blunt adds to a marijuana addiction, much slower than opiates and separate from them. From 20 up it feeds a withdrawal: shaking, nausea, a slow walk and, when it gets bad, delayed input. Smoking eases it for a while. The way out is to stop and sit through it.

![A crew member under purple light](media/purple.gif)

### Find the dealer

The dealer is where everything starts: they sell seeds and marijuana, and are the only one who buys them. Every quality is a separate item with its own price.

**They don't offer everything.** Each visit the stock is rolled again, and the better the variant, the rarer it is. The odds are the same as for getting that level from a 1★ bud: marijuana is on offer 86 % of the time at 1★, 12 % at 2★ and 2 % at 3★. For seeds the cannabis and yield chances multiply, so a 3★ / 3★ seed is something you breed rather than buy.

**They are not in every outpost.** Each time you start a round in an outpost there is a 40 % chance they show up. If you don't see them, the mod is not broken, you were just unlucky. Try the next outpost.

When they are there, look for the purple leaf. They usually stand in the crew quarters; in an outpost without them, in a hallway or somewhere else inside.

![The dealer and the purple leaf marker, above their head and at the edge of the screen](media/dealer.jpg)

![Buying from the dealer](media/shop.gif)

## Installation

1. Subscribe to [LuaCsForBarotrauma](https://steamcommunity.com/sharedfiles/filedetails/?id=2559634234) on the Steam Workshop and enable it. Quality, smoking and the dealer are written in Lua.
2. Clone this repository into Barotrauma's `LocalMods` folder.
3. Enable **BaroDrugs** in the content package list.

## Status

Work in progress, built and tested in singleplayer. Multiplayer is only partly tested and never with a second player, see [TODO_TESTING.md](TODO_TESTING.md). Feedback is welcome.

If the Lua scripts are not running (check the F3 console), blunts do nothing and deconstructing a bud gives nothing. Run `cl_reloadluacs` or restart the game.

## Roadmap

### Marijuana

- [x] Dried marijuana
- [x] Cigarette paper, crafted from organic fiber
- [x] Blunt
- [x] Knoppers Blunt, the one you should not smoke
- [x] High effect with skill penalties
- [x] Bad trip when you smoke too much, lasting until the high is over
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
- [x] Buffs that grow with quality, lost in a bad trip
- [x] Skill penalties and screen effects that depend on quality
- [x] Overdose: suffocation and death
- [ ] Medicine that pulls you out of an overdose, a job for the doctor

### Side effects and addiction

- [x] Random side effects, each with its own chance
- [x] Input delay: movement, aiming, turrets and the helm
- [x] Marijuana addiction and withdrawal
- [x] Smoking heals a bit, a weak alternative to opioids
- [x] Hangover
- [ ] Hallucinations: fake enemies on board and on sonar
- [ ] Pills for the hangover and side effects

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
