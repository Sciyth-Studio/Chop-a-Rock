# Remove Eggs: animals come straight out of rocks

Status: **approved by the user, 2026-11-18** (vault: [[Remove Eggs]]). Not built. Numbers are drafts until the Balance Model pass in step 1 of the build order.

The user's calls (2026-11-18): every break gives an animal (only which animal is random); rarity ladder by zone; the game has real players, so a real migration; Guardian fight removed; free Auto-sell; "Lucky x2!" flash on lucky reveals; base upgrade hatch perk dropped (the base needs a redesign anyway, separate task); Robux replacements are the Double Animals boost and the Lucky Chop pass (no Lucky Rocks); Starter Egg becomes the Mystery Rock; Geode Fall is removed (no Meteor Rocks); the "Chop Rocks For Animals" rename and thumbnails ship with this.

Why: the user is thinking about renaming the game "Chop Rocks For Animals" (the "[Verb] [Thing] For Animals" format, like Throw Food For Animals). That title fits games where the verb hands you the animal, with no egg in between. The user said dropping eggs "would make the game simpler". It would also make the best thumbnails so far (the Pet bursting straight out of a chopped rock) match the game, which is now a hard rule ([[Thumbnails Must Match The Game]]). Outside testers already said rocks and eggs felt like two loops ([[Playtest Feedback Nov 5]]), and this joins them for good.

---

## 1. The new loop

**Today:** train, chop a rock, a black egg flies out and shuffles its look and luck (x1.00 to x10.00), grab it, fight the zone's Guardian on the chop bar, carry it home, place it on one of 8 hatch pads, wait out the hatch timer (30 s Forest to 27 min Ruins), open it, place the Pet in the pen.

**New:** train, chop a rock, **an animal bursts out of every rock you break** (rolled from that zone's odds), it lands with its name, rarity and $/s over its head. Grab it and the zone Guardian comes to fight you, as with eggs today (kept 2026-11-21); win and it goes in your bag. Walk home and place it in the pen, as you do today. No carrying an egg, no pads, no timer.

**Rule: getting an animal is never random; only which animal is.** (User, 2026-11-18: no game they know of randomly decides whether you get a Pet at all. Today every break already drops an egg.)

### What happens on the break
| Break | Animals | Luck on the roll (which animal) |
| --- | --- | --- |
| Normal break (Bad to Great chops) | 1 | from chop skill, as today (`RockService/Session.RecordSkill` averages the rock's chops) |
| Rock broken with a Perfect | 1 | skill luck, as today (Perfect is the top of the skill scale) |
| Master Chop | 1 | today's Master floor (the effect of x5.50 = about x2 luck) |
| Golden Rock | 1 | skill luck + today's Golden bonus |
| Tutorial first chop | the tutorial animal (as today) | fixed |

Chop skill pays off as better animals, not more of them.
- **The reveal:** the animal's black silhouette pops out of the rock, flickers through the zone's animals for about 1.5 s (reusing the egg shuffle's tick sound and pitch ramp), then lights up in its real colours with the in-world label. Epic and above get today's hatch reveal effects and confetti; Legendary and Secret are still announced server-wide. This keeps the egg's best moment (the shuffle) and puts it on the thumbnail's moment (Pet out of the rock).
- **Luck number:** the x1.00 to x10.00 count-up on the egg goes away. The reveal flashes "Lucky x2!" (the rounded luck) only when the roll's luck was above x2 (user, 2026-11-18).
- **Bag full:** the animal still comes out, waits on the ground for 2 min with a "Bag full! Sell Pets" prompt (today's dropped-egg rule), then runs away.
- **Pet sizes, weather modifiers (Eclipsed and the rest), Index entries, Auto Equip, the "New Pet" hotbar popup** all run on the grant exactly as they do after a hatch today.

---

## 2. Every system that depends on eggs

Remove = take it out of the game (code removed or turned off, Studio items moved to `ServerStorage.UIBackup`). Convert = keep the idea, drop the egg. Keep = no change.

### Core loop
| System | Today | Plan |
| --- | --- | --- |
| Egg drops from rocks (`ZoneGeodeService`, `Roll.luau`, `EggDropConfig`, `ZoneGeodeController`) | every break drops an egg, shuffle look and luck, max 4 on the ground | **Convert** into the animal drop above. `Roll.Luck` stays; `Roll.IsRare` and the second look go. |
| Rare egg (second look, ~1 in 5, `rarePets` odds) | better odds | **Remove.** Fold its odds lift into chop-skill luck so skilled chopping still pays off. |
| Zone Guardian fight (`EnemyService`, `EnemyController`, `GuardianBar`, Guardian sounds) | grabbing an egg starts it | **Keep** (user, 2026-11-21, reversing 2026-11-18): grabbing the animal starts the fight ("kids are used to this"). Win or the Guardian flees: the animal goes in the bag. Lose: it stays on the ground to try again. A knocked-out Guardian lets you grab for free. No reward for winning. |
| Retry Fight (`EggRetry` screen, free retry per 24 h, 9 R$ product) | after a lost fight | **Remove.** The fight stays, but a lost fight just leaves the animal on the ground to grab again (user confirmed 2026-11-21: no penalty). |
| Held egg, Drop button (`EggDrop`, `HeldItemController` egg tools, `DropHeld`) | carry eggs home | **Remove.** Held Pets stay. |
| Hatch pads (8 per base, `HatchPads`, `HatchPadInfo`, `Opening`, ready glow) | timers, Place All, auto-place | **Remove.** Take the pads out of `BasePlot` (backup first). |
| Hatch timers, `HatchTiming`, `HatchSeconds` per zone | 30 s to 27 min | **Remove.** Reveal timings in `HatchTiming.RevealSeconds` move to the new reveal. |
| Hatch reveal (`HatchController/Scene`) | flash, burst, Pet with label on the pad | **Convert:** same scene, played at the rock. |
| Odds table (`GeodeConfig.Geodes[zone].Pets`, `HatchOdds`) | egg odds per zone | **Keep** as each zone's animal odds. Keep the key names for now (Index, Lucky and admin read them); rename to `DropConfig` in a later cleanup. |
| Egg models (20 `Model_Egg_*`), egg item icons, `Egg Lineups` | | **Keep in Studio, unused.** No deletions. |

### Luck and boosts
| System | Plan |
| --- | --- |
| 2x Luck pass, Server 2x Luck, Luck potion, chop-skill luck | **Keep.** Luck now moves the animal's rarity at the moment it drops. Blurb changes from "every egg you hatch" to "every animal you find". |
| Odds disclosure (Index detail pane, before ▶ after luck odds on luck cards, `HatchLuck` attribute) | **Keep.** Index pane reads "Odds when an animal comes out of a <zone> rock". Every rock gives one, so no chance line is needed. |
| Hatch potion (eggs hatch 2x faster) | **Convert** to a **Double potion**: every break gives 2 animals for 10 min, counts down while chopping. Needs a new icon and bottle (the current one is an egg bottle). |
| Base upgrade perk "-5% hatch time per level" | **Drop** (user, 2026-11-18). Base upgrades keep the bigger pen and +1 Pet slot. The base needs a redesign without pads; that is its own task, not part of this plan. |
| New: **Auto-sell** toggle (free, user approved) | Every break fills the bag fast with low-rarity animals. A Settings/Bag toggle sells new animals below a chosen rarity on the spot, unless they're new to the Index. |
| Hot Streak, Focus potion | **Keep.** Better chops already raise luck and the Perfect bonus. |

### Events and extras
| System | Plan |
| --- | --- |
| **Starter Egg** (15 min Mystery Egg on your base, opens into the Capybara) | **Convert** to a **Mystery Rock**: same fall, same 15 min in-game timer, same Eclipsed look, then you chop it once and the Capybara bursts out. Same retention hook, and it fits the verb. |
| **Geode Fall** (meteor eggs, Rare+, luck x3-6) | **Remove** (user, 2026-11-18). The Event Clock's weather clock rolls Weather only; `Utils/FallEffects` stays (the Mystery Rock and Boss Chest use it). |
| **Boss Chest** "Boss Egg" (8%, always the boss Pet) | **Convert:** the chest gives the boss Pet directly in the same 8% slot. `BossConfig.EggKey` becomes `PetKey`. |
| Diamond Rock | **Keep.** Optional later: the top damage dealer gets an animal. |
| Weather catch roll, Eclipsed and other modifiers | **Keep**, applied on the drop instead of the hatch. |
| Wild Geode | Already gone in code; nothing to do. Mark the note as history. |

### UI
| Screen | Plan |
| --- | --- |
| Hotbar egg stacks, Bag **Eggs** tab | **Remove.** Bag keeps Pets and Potions tabs. |
| HUD **Egg** button and **Growing Eggs** panel (Grow All) | **Remove.** |
| Egg labels (`UI_EggInfo`), egg prompts (`PromptStat` "[x1.73] Mossy Egg") | **Remove.** Ground animals (bag full) use the Pet prompt. |
| Index | **Keep.** "Hatch" wording becomes "Find". |
| Sell Shop, Pets panel, pen, Active Pets | **Keep.** |
| Tutorial | **Convert** (below). |

### Tutorial
Today: train, chop, grab zone egg, take it home, open and place (5 steps, coached Guardian fight, 13-step funnel).
New: **train, chop (first break always drops the tutorial animal), take it home, place it in the pen.** 4 steps. The coached fight and "Open your egg!" go. Saved step numbers are mapped (old GetGeode / Place / Open all become the new "take it home" step), and the funnel keeps step names with a version tag so old and new data aren't mixed. The 5 min 2x Luck at the end and the Mystery Rock stay.

### Admin, analytics, art
- **Admin:** Spawn Zone Geode, +1 Geode, +1 Lucky Geode, Next Hatch, Pity, Give Starter Egg, Geode Fall become: Next Animal: <rarity>, Give Mystery Rock; the rest go.
- **Analytics:** add an `AnimalFound` custom event (zone, rarity, luck, source: rock / master / golden / boss / mystery) to check the ladder's odds live. Remove the egg and fight steps from the onboarding funnel.
- **Cash Packs and Free Gift** are sized in "geodes of your zone" (3/12/40/150/350, Free Gift 3). The egg price stays a hidden **zone value** number in config so these amounts don't change; rename the field later.
- **Thumbnails and icon:** the Pet-out-of-the-rock thumbnails become accurate the day this ships. Hold any egg imagery. The Hatch potion icon needs new art (Double potion). The rename and the Pet-out-of-the-rock thumbnails ship with this update (user, 2026-11-18).
- **Vault:** new decision note; mark Eggs From Rocks, Eggs Replace Geodes, Geodes As Inventory Items, Starter Egg, Geode Fall, Zone Enemies and Auto Open as superseded where they are.

---

## 3. Monetization

Policy (roblox-monetization skill, Roblox paid random items page): anything bought with Robux that has a random result must show every outcome and its numeric odds before purchase, and when `ArePaidRandomItemsRestricted` is true the item needs one of the listed treatments (an earnable free path, a disclosed fixed sequence, or a guaranteed direct buy). `PassService` already caches this as `RandomItemsRestricted` and hides Lucky Geodes.

| Product | Today | Plan | Revenue effect |
| --- | --- | --- | --- |
| **Skip Hatch** (10 per-zone products, 9 R$) | skip a pad timer | **Off sale.** | Loss. In egg sims this "impatience" spend is often a top earner. |
| **Grow All** (29 R$) | skip every pad | **Off sale.** | Loss. |
| **Retry Fight** (9 R$) | retry a lost Guardian fight | **Off sale.** | Small loss. |
| **Lucky Eggs** (9 first / 49 / 129 / 399 for 1 / 1 / 3 / 10) | Rare+ egg of your zone | **Off sale** (user, 2026-11-18: no Lucky Rocks). Lucky card, its rail slot and Lucky gifts go. Already-bought Lucky Eggs hatch in the migration. | Loss; also removes the game's only paid random item, so the paid-random restriction no longer hides anything. |
| 2x Luck pass (299), Server 2x Luck (169) | luck on hatching | **Keep**, new blurb. | Kept. Luck matters more now: every animal is rolled at the rock. |
| **New: Double Animals boost** | | Timed personal boost, 15 min 19 R$ / 60 min 59 R$, like the Cash and Strength boosts: every break gives 2 animals. Plus a Server Double Animals (99 R$, draft). Fixed, not random. | Replaces most of the Skip Hatch spend: same "I want more Pets now" impulse. |
| **New: Lucky Chop pass** (user approved) | | Permanent: Perfect breaks roll at x2 luck. Rewards skill, kid-friendly. Price draft 199 R$. Odds before ▶ after on the card. | New permanent pass to fill the old Auto Open slot (Auto Open was already pulled 2026-11-03). |
| Cash packs, Free Gift | sized in zone eggs | **Keep**, sized by the hidden zone value. | None. |
| Starter Pack receipt, King Rex | | **Keep.** | None. |
| Gifts catalogue | Lucky 1/3/10 gifts | Remove the Lucky gifts; add Double Animals boost and Lucky Chop pass gifts. | |

**Before setting prices:** the game has live sales, so check the Creator Hub dashboard for how much Skip Hatch, Grow All, Retry Fight and Lucky Eggs earned. That's the revenue the Double Animals boost and Lucky Chop pass need to replace; set their prices from it.

---

## 3b. Game pass audit (2026-11-18)

Sources: `Vault/Reference/Monetization References.md` and the user's `Downloads/09 Monetization.md` notes, [[Monetization Compliance]] (2026-11-05 LihFolk audit), [[Boosts Lead Into Passes]], [[Target 90th Percentile]], the LihFolk note "Paid Random Items and Odds Disclosure in Practice", the roblox-monetization skill, `RobuxShopPlan.md`, and the code (`MonetizationConfig.Passes`, `PassService`, `GeodeService/Luck`).

### The game pass line-up after this change (game page Store tab)
| Pass | Price | What it does | Changes with no eggs |
| --- | --- | --- | --- |
| 2x Luck | 299 | luck x2 on every animal roll | **Worth more:** every animal is rolled with it. |
| 2x Strength | 249 | training x2 | None. |
| 2x Cash | 199 | chop, boss and Diamond Rock cash x2 (not Pet income or selling) | None. |
| Big Backpack | 99 | bag 100 → 200 Pets | **More needed:** 100 slots fill in about 10-12 min of chopping (8-10 animals a min). Free Auto-sell takes away much of that need. |
| VIP | 799 | Luck, Strength, Cash, Backpack, tag, gold name, VIP base | Should include Lucky Chop (below). |
| **Lucky Chop** (new) | 199 draft | Perfect breaks roll at x2 luck | New. |
| Auto Open (2053686145) | 199 | none: pulled from the game 2026-11-03 | **Check it is off sale on Roblox.** The Store tab lists every on-sale pass even if the game ignores it. |

Six live passes fits the notes' 5-8. Prices sit on the notes' core ladder (99-300) with VIP and King Rex (1,499 R$ product) as the high end. The whole shop is well over the notes' 3,000 R$ minimum.

### Findings
1. **Luck passes are now the game's paid random exposure.** With Lucky Eggs off sale, nothing sells a random item directly. But 2x Luck, VIP, Server 2x Luck and Lucky Chop are paid *probability modifiers*, which the paid random items rules cover (LihFolk note, Roblox docs as of October 2026). The rules: state the effect in numbers before purchase, and show each player their true odds while it is active, including a server luck someone else bought. Today the Details button shows "Rare or better x% ▶ y%" and the Index reads the live `HatchLuck` attribute, so both exist. **To do:** reword them for the ladder ("Divine: 1 in 5,000 ▶ 1 in 2,500") and put the Lucky Chop effect on its card too.
2. **Restricted players can still buy luck** (open since the 2026-11-05 audit). `PassService` caches `ArePaidRandomItemsRestricted`, but only the old Lucky Egg card, offers and gifts use it. The Luck pass, VIP, Server 2x Luck, and now Lucky Chop and Double Animals, can all be bought by restricted players (UK and Australia under-18s, Belgium, the Netherlands). The notes warn of a permanent per-country ban. **User decision (2026-11-18): sell restricted players a version without luck.** What that means per product:
   - **VIP:** a second pass, "VIP" for restricted players, with 2x Strength, 2x Cash, Big Backpack and the VIP perks but no luck parts (no 2x Luck, no Lucky Chop). Those parts add up to 547, so about 399 keeps it a real bundle (27% off). The shop shows restricted players this card in place of the normal VIP.
   - **2x Luck, Server 2x Luck, Lucky Chop:** these are only luck, so the luck-free version is empty. Their cards are hidden for restricted players. Boss Luck potions stay as the free path.
   - **Double Animals boost:** its result is random however it is built, so it is hidden for restricted players too. The boss Double potion stays as the free path.
   - **Restricted players who already own a luck pass** keep it working. Roblox only restricts selling, and taking away something bought would be worse.
   - All of this reads the cached `RandomItemsRestricted` in `PassService`, on the server for the grant and on the client for the cards, prompts, offers, run-out cards and gifts.
3. **Double Animals boost is also a paid random item.** It buys extra random animals with Robux, which counts as buying random items indirectly. Its card needs the zone's odds (a link to the Index page is enough), and restricted players need the same treatment as in point 2.
4. **"2x Luck" is not really 2x today, which would count as false advertising.** Under the current 90% group cap, luck above about x2.1 does nothing in Golem Ruins, so a player with good chop luck gets nothing from the pass there. The notes say a "2x" that gives less is false advertising. The rarity ladder's uncapped per-animal luck fixes this. **Keep it uncapped**, and make the blurb literal: "Twice the chance of every rare animal".
5. **Lucky Chop is weak value as drafted.** Perfect breaks are roughly 15-25% of breaks, so the pass is about x1.2 luck on average. It costs 199, against 299 for a flat x2, and overlaps it. Options:
   - **(a) Make it stronger:** Perfect and Master breaks roll at x3 luck.
   - **(b) Make it the entry pass at 99.**
   - **(c) Add it to VIP only.**
   I'd pick (a) at 199, so skilled kids feel it, and add it to VIP (point 6).
6. **VIP is barely a bundle.** Its four passes add up to 846 and VIP is 799, only 6% off; the notes say bundles should be 20-30% cheaper. They also say to add new perks to VIP so owners feel valued. Adding Lucky Chop makes the passes inside it worth 1,045, so 799 is 24% off with no price change. Existing VIP owners get it for free through `Includes`.
7. **Auto Open owners got nothing.** The pass was pulled 2026-11-03. Any real player who bought it has paid for nothing since. **Make-good:** grant Lucky Chop to anyone who owns Auto Open (`UserOwnsGamePassAsync` on 2053686145 at join), and confirm on the Creator Hub that it is off sale. Pass purchases can't be refunded through Roblox, so a grant is the only fix.
8. **Big Backpack vs free Auto-sell.** Auto-sell was approved free and should stay free; kids hate a full bag. Keep Big Backpack selling through the moment of need instead: the "Bag full!" notice and the bag count bar get a "+100" button that opens the pass prompt (the notes' "+ button on a capacity bar"). Option: raise it to +200 slots at 99, since bags fill about 4x faster than with eggs.
9. **The boosts-to-passes funnel needs a permanent twin for Double Animals.** [[Boosts Lead Into Passes]] makes every timed boost end in a "get it forever?" card. Double Animals has no pass to point to. Options:
   - **(a)** No pass: the run-out card offers the 60 min boost.
   - **(b)** A "Double Animals Forever" pass, which would be a strong whale item (about 499-799), but a permanent paid random item, with point 2 applying.
   I'd pick (a) for now and look at the sales data first.
10. **Gifting:** add a gift twin (developer product) for Lucky Chop and for the Double Animals boosts, as every other pass and boost has (`MonetizationConfig.Gifts`). Remove the Lucky gifts.
11. **Already right:** the cards show live prices through `GetProductInfo` (`ShopPrices`), so managed pricing is safe. Passes are checked on the server. The fake-ownership admin tool keeps Studio tests from charging real Robux.

### Recommended pass line-up
2x Luck 299 · 2x Strength 249 · 2x Cash 199 · Big Backpack 99 (+100 or +200) · Lucky Chop 199 (x3 on Perfect and Master breaks) · VIP 799 (now including Lucky Chop). Restricted players see a luck-free VIP at about 399 and no luck products. Auto Open off sale with a make-good. Prices are set from the Creator Hub sales data before launch (section 3).

---

## 4. Save-data migration (runs once, on first join after the update)

Saved today: `Geodes` (counts per egg key, including `Lucky<Zone>`, `Falling<Zone>`, `Boss<Name>` and second looks), `EggLuck` (luck per egg), `HatchPads` (eggs placed, maybe ready), `StarterEgg` (state and seconds left), `RetryCredits` and `FreeRetryAt`, `Tutorial` step.

| Data | Migration |
| --- | --- |
| Eggs in the bag and on pads (all kinds) | **Hatch them all on join**, with their own odds, luck, Lucky / Falling min rarity and boss Pet. Pets go into the bag, over the bag cap if need be (the bag just shows full until they sell some). One summary popup: "Your 7 eggs hatched!" with the Pets in a row, no one-by-one reveals. Legendary / Secret from this are not announced to the server. |
| `EggLuck` | used by the hatch above, then cleared. |
| `HatchPads` | cleared after hatching. |
| `StarterEgg` in progress | becomes the Mystery Rock with the same `SecondsLeft`; opened ones stay opened. |
| `RetryCredits` (paid, 9 R$ each) | each credit becomes 15 min of the Double Animals boost (sold at 19 R$, so nobody loses out), with a notice. |
| `FreeRetryAt`, `SelectedGeode`, `Pity` | cleared. |
| `Tutorial` step | old GetGeode / Place / Open map to the new "take it home" step; a player mid-tutorial holding the tutorial egg gets the tutorial animal. |

Kept `Geodes` and `EggLuck` fields are emptied, not deleted, for one release, so a rollback still loads. Migration is in `PlayerData.Migrate` behind a data version bump, and admin snapshots and presets get the same treatment.

The game has real players (user, 2026-11-18), so this migration is required. Also covered: unfinished Skip Hatch / Grow All receipts that arrive after the update grant the Double Animals boost instead (receipt handlers stay registered).

---

## 5. Balance

Every break gives an animal, so the number of animals is fixed by how fast you break rocks. Rarity odds and Pet income are the levers instead.

From the Balance Model v18 (New Loop tab): seconds per rock (column I) and hatches per minute (column AC). Today the hatch pads and timers cap new Pets; with an animal from every rock, players get this many times more:

| Zone | Seconds per rock | Animals per min, new | Hatches per min today | **More animals** | Legendary + Secret today | Same count per zone |
| --- | --- | --- | --- | --- | --- | --- |
| Forest | 6.2 | 9.7 | 5.27 | **1.8x** | 1.32% | 0.72% |
| Desert | 6.3 | 9.5 | 2.41 | **3.9x** | 1.80% | 0.46% |
| Jungle | 6.4 | 9.4 | 1.58 | **5.9x** | 2.40% | 0.40% |
| Ocean | 6.7 | 9.0 | 1.52 | **5.9x** | 3.60% | 0.61% |
| Snow | 6.9 | 8.7 | 1.08 | **8.1x** | 4.80% | 0.59% |
| Swamp | 7.2 | 8.3 | 0.86 | **9.7x** | 6.00% | 0.62% |
| Savanna | 7.6 | 7.9 | 0.85 | **9.3x** | 6.00% | 0.65% |
| Bamboo | 8.1 | 7.4 | 0.74 | **10.0x** | 6.00% | 0.60% |
| Volcano | 8.7 | 6.9 | 0.57 | **12.1x** | 6.00% | 0.50% |
| Golem Ruins | 9.4 | 6.4 | 0.43 | **14.8x** | 6.00% | 0.41% |

Read it as: a Golem Ruins player gets about 15 animals for every 1 they hatch today.

**Why it is safe:** income comes only from the Pets in the pen (8 earning slots, up to 15 with base upgrades). More animals don't add income by themselves; what matters is how fast the pen fills with good ones. So the fix is to keep the number of each rarity per zone about the same as today:
- **Rarity ladder by zone** (user's idea, 2026-11-18, below): later zones' animals sit higher on the rarity ladder and their top odds get rarer, faster than player luck grows.
- (Earlier options, kept for comparison: divide Epic+ weights by the "more animals" factor with the same six rarities everywhere, so late zones go from 1 in 17 to about 1 in 240; or cut by half that and trim Pet income.)

### Rarity ladder by zone (user approved 2026-11-18; numbers wait for the model)
The user's observation: in other Roblox pet games, rarity climbs with the zone, and as players gain luck, the rarities (and their odds) climb too, so luck never makes a zone trivial.

**Problem today:** every zone has the same six rarities (Common to Secret), and luck multiplies all Rare+ animals together, capped at 90% of the roll (`HatchOdds`, `LuckConfig.LuckyShareCap`). Late zones are already 43% Rare+, so in Golem Ruins **any luck above about x2.1 does nothing**. Luck has nowhere to grow. With 15x more rolls, that gets worse.

**Proposal:**
1. **Ten rarities** (user's list, 2026-11-21, lowest to highest): Common, Uncommon, Rare, Epic, Legendary, **Mythic**, **Cosmic**, Secret, **Eternal**, **Divine**. Five are new (new colours, reveal timings and announcement rules in `RarityConfig`). Secret is no longer the top: Eternal and Divine sit above it.
2. **Each zone's six animals sit higher on the ladder** (only the labels and odds change; the animals stay):

| Zones | Six animals' rarities |
| --- | --- |
| Forest, Desert | Common, Uncommon, Rare, Epic, Legendary, Mythic |
| Jungle, Ocean | Uncommon, Rare, Epic, Legendary, Mythic, Cosmic |
| Snow, Swamp | Rare, Epic, Legendary, Mythic, Cosmic, Secret |
| Savanna, Bamboo Forest | Epic, Legendary, Mythic, Cosmic, Secret, Eternal |
| Volcano, Golem Ruins | Legendary, Mythic, Cosmic, Secret, Eternal, Divine |

The window of six slides up one rarity every two zones (2026-11-21), so every rarity is used and Divine only exists in the last two zones. Server announcements follow each zone's top two animals, not fixed rarity names.

3. **The top two animals are "1 in N"** and N grows by zone, for example 1 in 150 and 1 in 2,000 in the Forest up to 1 in 5,000 and 1 in 100,000 in Golem Ruins (shape only; the model sets N). Rule for the model: at the *typical luck a player has in that zone*, they find about as many top animals per zone visit as today (New Loop AE and AF: about 1 Legendary and 0.3 Secret in Golem Ruins).
4. **Luck multiplies each rare animal's own chance** (the zone's 4th to 6th animals) and takes the difference from the bottom ones, with no 90% group cap. A 1 in 100,000 Secret at x8 luck is still only 1 in 12,500, so luck stays worth having in every zone.
5. **Luck grows along the way:** chop skill (up to about x2), 2x Luck pass, Luck potion, Server 2x Luck, Lucky Chop (Perfect breaks x2). The model needs a "typical luck per zone" column (free player and pass owner) to set each N.

**Why it helps:** it beats both earlier options. Late zones feel rarer and more exciting ("Divine!", "1 in 100,000") instead of just stingy, luck purchases stay worth it, and the thumbnails can show real "1 in N" numbers.

**Costs:** new rarity colours and effects; Index, Sell Shop, Auto-sell picker and announcements read the new tiers; Pet sizes and weather modifiers unchanged. Income per animal stays per zone, so the Pets share checks hold if the counts match.
- **Selling:** many more low-rarity animals get sold. At `PetConfig.SellValueSeconds` (15 s of income) each, selling adds about 1% to Golem Ruins cash (6.4 animals a min x 15 s of Common income vs chop income). Fine as is; the model should count it. Auto-sell keeps it hands-off.
- **More chopping time:** the Guardian fight, walking eggs home and pad refills (model rows 18-20: 40 studs per egg, 12 s refill, 60 s wait) all go, so chop cash per session rises a little and zones run slightly shorter.
- **Index:** Common and Uncommon pages fill much faster; Index cash claims scale per zone, so check they're not paid out too quickly.
- **Starter Egg / King Rex rows** (v13) move to the Mystery Rock unchanged.

---

## 6. Decisions (user, 2026-11-18)

1. **Real players:** yes, so the save migration in section 4 is needed.
2. **Guardian fight:** kept (user, 2026-11-21, reversing 2026-11-18: "there's no pressure anymore"). Animals land on the ground; grabbing one starts the zone Guardian fight, losing leaves it there to retry, no reward for winning.
3. **Auto-sell:** yes, free toggle.
4. **Luck display:** "Lucky x2!" flash on reveals above x2.
5. **Rarity:** the rarity ladder by zone (ten rarities, Common to Divine, from the user's list 2026-11-21, top odds "1 in N" growing by zone, luck uncapped). Confirmed 2026-11-21 after v19 came out flat: odds grow by zone, and free luck must also grow by zone, enough to counteract it. The extra luck is a flat multiplier per zone that players get automatically for being in that zone, with nothing to buy.
6. **Base upgrade hatch perk:** dropped; the base needs a redesign (separate task).
7. **Robux replacements:** Double Animals boost (personal and server) and the Lucky Chop pass. No Lucky Rocks; Lucky Eggs go off sale.
8. **Rename:** "Chop Rocks For Animals" and the thumbnails ship with this change.
9. **Events:** Starter Egg becomes the Mystery Rock; Geode Fall is removed.

---

## 7. Suggested build order


1. **Balance Model v19:** one animal per break, the rarity ladder (typical luck per zone, then each zone's "1 in N"), selling and Auto-sell counted, fight and refill time removed, no base hatch perk. Settle the numbers first.
2. **Rarity ladder in code:** Mythic, Cosmic, Eternal and Divine in `RarityConfig` (ten tiers), the zone luck multiplier per zone, each zone's labels and "1 in N" weights in `GeodeConfig`, the new luck rule in `HatchOdds` (per-animal multiplier, no group cap), odds cards and Index updated.
3. **Core drop behind a switch:** `DropMode = "Egg" | "Animal"` in config. `RockBroken` rolls the animal, plays the silhouette shuffle and reveal at the rock with the "Lucky x2!" flash, grants to the bag (ground fallback when full). Playtest with the switch, so eggs can come back in one line if it feels worse.
4. **Tutorial** rewritten for the 4 steps; funnel version tag. **Built 2026-11-21:** step numbers kept; in Animal mode GetGeode is "Grab your Pet!" (coached Guardian fight kept, since Guardians are back), Place is skipped, Open is "Place your Pet!" at the pen, then Final. Funnel names in Animal mode: GrabAnimal, TakeAnimalHome, PlaceAnimal.
5. **Conversions:** Mystery Rock, Boss Chest Pet, Double potion, Auto-sell. **Built 2026-11-21** behind `DropMode`; see [[Remove Eggs]] build status.
6. **Monetization:** Skip Hatch, Grow All, Retry Fight and Lucky Eggs off sale (receipt handlers kept for late receipts); Double Animals boost products (personal and server) and the Lucky Chop pass created through Open Cloud, priced from the dashboard numbers; shop cards, rail and gifts.
7. **Migration** in `PlayerData.Migrate` with a data version bump; test on admin snapshots of a save with eggs on pads, Lucky Eggs, Falling and Boss eggs, a Starter Egg mid-timer and retry credits. **Built 2026-11-23** as `EggMigrationService` (runs on load in Animal mode; leftover egg data is the marker, no version bump); see [[Remove Eggs]] build status.
8. **Removal pass:** pads out of `BasePlot`, Growing Eggs, Egg HUD button, Eggs tab, EggDrop, EggRetry, egg tools, egg labels and prompts, Guardian hook, Geode Fall (all Studio items to `UIBackup` first); admin buttons; `check.ps1`.
9. **Playtest** (studio-playtest skill), then the vault: superseded notes, system notes, Master Game Plan Decision Log.
10. **Store page:** rename to "Chop Rocks For Animals" and the Pet-out-of-the-rock thumbnails on the same update.

Not in this plan: the base redesign without hatch pads (its own task).
