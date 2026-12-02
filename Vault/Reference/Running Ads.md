---
description: Step-by-step guide (researched 2026-12-01) to running Roblox Ads Manager campaigns for Chop Rocks For Animals, from no setup to a live campaign and the first two weeks, with what's confirmed, what isn't, and what the user must decide.
type: reference
updated: 2026-12-01
---
# Running Ads

The how-to for [[Launch Checklist]] section 6. Researched 2026-12-01 from the Creator Hub docs and DevForum posts listed at the bottom. Roblox changes this often, so check each **Unconfirmed** item on screen when you get there. Claude never enters payment details or starts a campaign. You do the clicks.

## The one thing to know first
A new game is **only shown to age-checked players aged 16+** until it passes the Roblox Kids and Select evaluation. Our players are around 10, so a Plays campaign run before that mostly buys 16+ players. The order is:

1. Pay the **1,000 Robux** Kids and Select publishing fee. This is the "1,000 Robux for the age gate" in the checklist. It's refundable 90 days after the game becomes eligible. A Roblox Premium/Plus subscription that's 2+ months old can stand in for the fee.
2. Run a small **Qualify for Kids and Select** campaign until the game hits the Highly Engaged Player (HEP) threshold.
3. Then run the main **Plays** campaign: about 16 credits a day for 7 to 14 days.

**HEP threshold, unconfirmed.** The numbers conflict. The Kids and Select doc (2026-12-01) says "100 unique plays by highly engaged age-checked users within a 60-day window". The RDC26 roundup (Sept 2026) said 250 would drop to 100 "this November". A July DevForum update still said 500 to enter, 25 to stay in. Trust the live number on **Creator Hub > game > Publish Settings > Manage Audience**.

A **highly engaged player** has some account age, has played our game, and has bought something anywhere on Roblox in the last 60 days. That's why it costs more per play than a plain Plays campaign.

## Part A: account and game setup (do once, a week before)
These are on the group owner's account (Sciyth Studio).
1. **Verify the email** on the account. This is required for Ads Manager (13+, verified email).
2. **Turn on 2-Step Verification** and **age-check (ID-verify)** the account. Both are required for Kids and Select. This is also [[Launch Checklist]] section 5.
3. **Creator Hub > Creations > Chop Rocks For Animals > Questionnaire.** Fill in the full maturity questionnaire honestly. Kids and Select need the full one, not "Content May Vary".
4. **Places > Start Place > Places/Thumbnails & Video.** Upload the four thumbnails from `assets/Release/Thumbnails/` (1920x1080 PNG; .jpg/.png/.gif/.tga/.bmp accepted; 16:9) and the icon `assets/Release/GameIcon.png`. Set the title to "Chop Rocks For Animals" and write the description.
5. **Make the game public** and check it actually loads for a fresh account.
6. **Group roles:** whoever runs ads needs the group permission **"Create ad campaigns for the group"**. To pay with group Robux or turn on auto-reload, they also need **"Manage and spend group revenue"**.
7. **Kids and Select:** **Publish Settings > Manage Audience**. Pay the 1,000 Robux fee (or confirm Premium covers it) and start the evaluation. Skip expedited review: the fee is 50,000 per the docs or 100,000 Robux per the forum, refundable after 90 days, and not worth it here.

## Part B: ad credits and billing
- Ads are paid in **ad credits**. You can get them three ways:
  - **Card, in USD.** The card holder must be 18+. A $1.00 hold is taken and returned within 7 business days. First-time card users are charged **$5 when the campaign is submitted**. After that you're billed when spend reaches a threshold (example: $100) or on the 1st of the month. **The payment method can't be changed after a campaign is published.**
  - **Robux conversion.** 13+. Permanent, and credits can only be spent in Ads Manager. The current rate is **1 credit = 263 Robux** (was 285 before RDC 2026), per search results quoting the docs. The docs page read on 2026-12-01 gave no number, so it's **unconfirmed**. The checklist says USD, not Robux: 263 Robux costs far more than $1 to buy.
  - **Group credit balance.** A group-owned game can spend the group's credits. Group ad accounts pay with credits only, not a card on the campaign. **Unconfirmed** how USD gets into a group balance; check on screen.
- **1 credit = $1** is in Hud's guide but **unconfirmed** in the docs read. Check the price on the Buy Credits screen.
- Unspent credits come back when a campaign ends. Spend from invalid traffic is reviewed 14 days after the end and refunded about 16 days after.

## Part C: create the campaign, click by click
1. Go to **create.roblox.com/advertise** and click **Start creating**. Pick the **Sciyth Studio** group in the switcher at the top, not your personal account.
2. First time only: **Create campaign**, then pick the time zone (use your own; it sets when daily budgets reset) and **Save**.
3. **Manage Ads > Create Campaign.**
4. **Experience:** pick Chop Rocks For Animals and name the campaign, e.g. `HEP qualify Dec` or `Plays launch wk1`. Leave Advanced options (start place, launch data) alone.
5. **Goal:**
   - The first campaign: **Qualify for Kids and Select.** Expect a higher cost per play. Set it as its own budget. If progress is flat after 3 to 5 days, the docs say fix onboarding. The docs say it stops by itself at the threshold; the June forum post says it doesn't. Watch Manage Audience and end it yourself if needed.
   - The main run: **Plays.**
   - Ignore **Earnings**. It's limited to games that already meet monetization thresholds.
6. **Audience:** **All Players.** Leave **New Players** for later. Recent and Lapsed need 10,000 and 20,000 players, so they won't be offered yet. **Leave Advanced targeting off** (broad). Don't narrow age, gender, genre or device.
7. **Budget & Duration:** pick **Daily Budget** and enter your number (see Decisions). Set the start date and time and the duration (7 or 14 days). Pick the payment method. Auto-reload adds one day's credits when the balance runs low. Turn it on only if you're paying with credits and don't want the run to stall. Bidding is automatic; there's no CPC or CPM setting.
8. **Creatives:** add up to **10 thumbnails**. Use **Existing** to pick the four already on the game page. Don't use "AI generate": it breaks [[Thumbnails Must Match The Game]] (only real mechanics and Pets). Ads show as a **sponsored tile on Home** and in **search results**. Video tiles were announced in Oct 2026 for "the coming weeks"; that's unconfirmed and we have no video anyway. New uploads go through asset moderation, usually within 48 h, so upload days ahead.
9. **Publish.** Campaign moderation is usually within 24 h (the Oct 2026 post says minutes). You can cancel up to 6 h before a scheduled start.
10. After publishing you can still change the name, budget amount, schedule and creatives. You **can't** change the goal, audience or budget type. To change those, end the campaign and make a new one.

## Part D: the first two weeks
**Don't pause.** Each pause restarts the 24 to 48 h "Learning" period, per the Oct 2026 FAQ. Lower the budget instead of pausing.

| When | What to do |
| --- | --- |
| Day 0 | Campaign shows **Learning**. Do nothing. |
| Days 1-2 | Ignore the numbers. Plays and earnings can take up to 48 h to report and keep accruing for 30 days. |
| Day 3 | First real look in **Ads Manager > Reporting**: Spent, Impressions, Clicks, Plays, **CPP** (cost per play), Playtime. There's no CTR column, so work it out as **Clicks / Impressions**. |
| Day 3-5 | Check the **onboarding funnel** in Creator Hub Analytics ([[Analytics]]). Ship a fix to the step that loses the most players. Keep doing this every day or two. |
| ~10k impressions on a thumbnail | Judge it. Cut anything under **2-3% CTR** (Hud's guide; Roblox gives no number). Reporting doesn't clearly split by thumbnail, so check whether yours does. If not, judge with thumbnail personalization (Part E). |
| Day 7 | Compare day-7 CPP with day 3. Check D1 retention against the [[Target 90th Percentile]] (15.4%). Decide whether to run week 2. |
| Days 7-14 | Watch **Creator Hub > Analytics > Acquisition**: home recommendations vs ad impressions. |
| Day 14 | When home-recommendation impressions pass ad impressions, taper or stop. No home recs after ~2 weeks means fix the game, not the budget. |

Roblox's warning: ads for games that aren't unique can end with no spend and no conversions. Roblox also says retention drives distribution.

## Part E: thumbnail personalization (free, run alongside the ads)
Roblox's built-in thumbnail testing, separate from ads. **Creator Hub > game > Home Page tab > Edit active thumbnails.** Activate 2 to 5 thumbnails (uploads must be under 3 MB at 1920x1080), then **Save changes > Start**. It needs 2 or more active thumbnails, and results start after a few hours. Roblox says it averages about +8.5% qualified play-through rate. Turn on all four. They're all 1.4 to 1.8 MB, under the 3 MB limit.

## Decisions for the user
1. **Budget for the Plays run:** 16 credits/day x 7 days ($112) or x 14 days ($224). Or a different number: Roblox sets no minimum daily budget in the docs read.
2. **Budget for the Kids and Select qualify campaign:** separate. This is a guess, not from Roblox: try about $10 to $20/day for 3 to 5 days and watch Manage Audience.
3. **Start date.** Qualify first, then Plays when Manage Audience shows eligible. Give moderation 1 to 2 days before each start. Don't start the Plays run the day before a holiday you'll be away for, since you need to ship fixes during it.
4. **Payment:** a USD card on your account (18+), or credits on the group balance? Which account runs the ads?
5. **Kids and Select fee:** pay 1,000 Robux, or use a 2+ month old Premium subscription if you have one.

## Unconfirmed / check on screen
- The HEP threshold (100 vs 250 vs 500) and its 60-day window: read Manage Audience.
- 1 credit = $1, and 263 Robux per credit.
- Whether the Kids and Select campaign stops on its own at the threshold.
- Whether a 16+-only game's Plays ads reach under-16 users before eligibility. The docs don't say. The Oct 2026 post says sponsored tiles now show to users 13 and under, but only for games those users can see.
- Whether reporting breaks down by thumbnail.
- Expedited review fee (50,000 vs 100,000 Robux). We're not using it.

## Sources (read 2026-12-01)
- Ads Manager docs, updated 2026-12-01: https://create.roblox.com/docs/en-us/production/promotion/ads-manager.md
- Roblox Kids and Select docs: https://create.roblox.com/docs/production/publishing/kids-and-select
- Thumbnails and personalization docs: https://create.roblox.com/docs/production/publishing/thumbnails
- Kids and Select global launch, 2026-06-16 with July updates: https://devforum.roblox.com/t/roblox-kids-and-select-global-launch-upcoming-updates-to-eligibility-ads-manager-and-expedited-review/4685717
- Ads Manager RDC recap, 2026-10-02: https://devforum.roblox.com/t/ads-manager-rdc-recap-earnings-roas-reporting-incrementality/4909790
- 263 Robux rate (via search results, not read directly): https://devforum.roblox.com/t/ads-for-creators-rdc-recap-and-what%E2%80%99s-next/3929106
