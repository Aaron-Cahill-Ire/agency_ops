# Workflow: Pre-Pitch Research

Research and preparation workflow for pitching a prospective client. Run this before the first meeting with a prospect.

**Time estimate:** 45–90 minutes depending on the prospect's complexity and available public information.

---

## What this workflow produces

A research document you can use to walk into a pitch meeting informed. Not a polished deck — a working document with enough context to have a credible conversation about the prospect's paid media needs.

## Step 1: Prospect profile

Start by gathering basic information. Ask Claude Code:

> "Research [prospect company name] — tell me about their business, products, target market, and any public information about their marketing approach."

Claude Code will use web search and public sources. Supplement with anything the prospect has shared directly (their website, a brief, an RFP).

Document in a new file: `prospects/<prospect-name>/research.md`

## Step 2: Competitive landscape

> "Who are [prospect]'s main competitors in [their market]? How do those competitors advertise on Meta and Google?"

Use Meta Ad Library (publicly accessible) to check competitor ad activity:
- Are competitors running Meta ads? What kind (video, static, carousel)?
- What messaging angles are they using?
- How long have their current ads been running? (Longevity suggests effectiveness.)

Document findings in the research file.

## Step 3: Estimate their setup needs

Based on what you've learned, estimate:

**Platforms they likely need:**
- Meta Ads — almost always yes for B2C, depends for B2B
- Google Ads — Search is almost always yes; Shopping if they sell products online
- LinkedIn — relevant for B2B with a $50+/day minimum budget threshold

**Tracking they likely need:**
- GTM web container (if they don't have one)
- Server-side tagging via Stape (if they want cleaner attribution)
- GA4 setup or audit (check if they have it by viewing page source)

**Estimated monthly budget range:**
- Based on their market, product price point, and competitor activity

## Step 4: Prepare talking points

Structure your research into talking points for the meeting:

1. **What we know about their business** — shows you did homework
2. **What their competitors are doing** — shows market awareness
3. **What we'd recommend they start with** — shows expertise
4. **What it would cost** — shows honesty (budget range, not a padded estimate)
5. **What the first month looks like** — shows a clear path forward

## Step 5: Estimate onboarding

If they say yes, what does week 1 look like? Reference `workflows/onboard-new-client.md` to set expectations:

- 1–2 hours for toolkit setup (their accounts, tracking access)
- Week 1: tracking audit, campaign structure review, first brief
- Week 2: first optimisation cycle, establish baseline
- Month 1: weekly cadence running, first monthly review

---

## After the meeting

If the prospect becomes a client:
1. Move `prospects/<prospect-name>/` to `clients/<prospect-name>/`
2. Rename `research.md` or incorporate relevant parts into `CLIENT.md`
3. Follow `workflows/onboard-new-client.md`

If the prospect passes:
- Keep the research file for future reference. Prospects sometimes come back.
