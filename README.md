![BaroDrugs](media/banner.jpg)

# BaroDrugs

A drug mod for [Barotrauma](https://barotraumagame.com/) (game version 1.15.41.0).

Life in a submarine under Europa's ice is rough, and someone on board is going to look for a way out. BaroDrugs adds drugs as a full loop instead of a single item: get seeds from a dealer, grow and dry your own, use it or sell it, and live with what it does to you. Marijuana is the first one. More are planned.

### Grow your own

Plant a seed, keep it watered and lit, and harvest the buds.

![A grown plant in a planter](media/plant.jpg)

### Smoke it

Hold the right mouse button. Go easy.

![Smoking a blunt](media/smoke.gif)

### Too much of it

Past a certain point the picture falls apart and your legs stop listening.

![Bad trip](media/badtrip.gif)

### Find the dealer

Look for the purple leaf in outposts.

![The dealer's store](media/store.jpg)

## Installation

1. Subscribe to [LuaCsForBarotrauma](https://steamcommunity.com/sharedfiles/filedetails/?id=2559634234) on the Steam Workshop and enable it. The dealer is written in Lua.
2. Clone this repository into Barotrauma's `LocalMods` folder.
3. Enable **BaroDrugs** in the content package list.

In multiplayer everyone needs the mod.

## Status

Work in progress. Some values are still set for testing: the dealer spawns in every outpost (the target is 40 %) and plants grow much faster than they should.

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

- [ ] Yield quality, 1 to 3 stars: more buds per plant
- [ ] Weed quality, 1 to 3 stars: 1 star is the current effect, better stars add buffs and soften the downsides
- [ ] Seeds keep the quality of their parent plant
- [ ] Deconstructing buds may upgrade the seed, the only way to better quality; odds depend on the current level
- [ ] Deconstructing may also downgrade a seed above 1 star, or destroy the bud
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
