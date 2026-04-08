# RottenPotatoes v1 Seed Pipeline

As of April 4, 2026, the fastest reliable way to seed RottenPotatoes with real data is to combine official executive sources, a practical structured Congress roster source, and Voteview for ideology plus roll-call actions.

## 1) Data Sources

### Executive branch

#### White House administration and cabinet pages
- Source:
  - https://www.whitehouse.gov/administration/
  - https://www.whitehouse.gov/administration/cabinet/
- Best use:
  - president
  - vice president
  - cabinet roster
  - role titles
  - official profile URLs
- Fields we can get cleanly:
  - name
  - current role
  - official administration profile URL
  - some biography text
- Fields we cannot get cleanly in one structured pass:
  - consistent machine-readable IDs
  - consistent image URLs
  - ideology / score
  - normalized state/home metadata

#### Federal Register / National Archives developer data
- Source:
  - https://www.archives.gov/developer
- Best use:
  - presidential documents
  - executive orders
  - recent presidential actions with dates and URLs
- Fields we can get cleanly:
  - title
  - publication date
  - abstract / summary
  - source URL
- Fields we cannot get cleanly:
  - non-presidential cabinet actions across every department in one uniform feed

### Senate + House roster

#### UnitedStates congress-legislators
- Source:
  - https://github.com/unitedstates/congress-legislators
- Best use:
  - current member roster for seed data
  - bioguide IDs
  - party
  - state
  - district
  - term windows
  - official websites
  - social handles
- Fields we can get cleanly:
  - full name
  - bioguide ID
  - chamber
  - state
  - district
  - party
  - current term start/end
  - official member URL
  - some social account handles
- Fields we cannot get cleanly:
  - ideology
  - vote history
  - rich curated biographies
  - universal official headshots

This is not an official government source, but it is the most practical no-key structured roster source for a fast v1 seed.

#### Official verification sources
- Senate official contact/XML page:
  - https://www.senate.gov/senators/senators-contact.htm?OrderBy=state&Sort=A
- House official directory:
  - https://www.house.gov/
- Congress Bioguide IDs reference:
  - https://www.congress.gov/help/field-values/member-bioguide-ids

Use these to validate roster accuracy, not as the primary parser target for v1.

### Ideology + legislative actions

#### Voteview
- Source:
  - https://voteview.com/
  - https://voteview.com/articles/data_help_rollcalls
- Citation:
  - Lewis, Jeffrey B., Keith Poole, Howard Rosenthal, Adam Boche, Aaron Rudkin, and Luke Sonnet (2026). Voteview: Congressional Roll-Call Votes Database. https://voteview.com/
- Best use:
  - `expert_score` from NOMINATE dimension 1
  - House/Senate roll-call actions
  - recent vote/action seeding
- Fields we can get cleanly:
  - ICPSR member ID
  - bioguide ID on many rows
  - chamber
  - congress number
  - party code
  - state
  - NOMINATE dimension 1
  - roll-call date
  - bill number
  - vote question / description
  - ideological midpoint for the vote
- Fields we cannot get cleanly:
  - polished public-facing summaries for every action
  - executive branch ideology
  - full modern photo set

### Practical source decision for v1

For a realistic first seed:
- Executive roster: White House
- President actions: Federal Register
- Congress roster: congress-legislators
- Congress ideology/actions: Voteview

### Source we should not build around for v1

#### ProPublica Congress API
- Documentation page notes it is no longer available as a current API and is now only historical reference:
  - https://projects.propublica.org/api-docs/congress-api/endpoints/
- Decision:
  - do not use as a seed dependency

## 2) Seed Strategy

### Seed only a high-quality subset

Do not attempt full Congress on day one.

Seed:
- President
- Vice President
- core Cabinet roles
- 24 Senators
- 24 Representatives

This gives:
- enough breadth for the UI to feel real
- enough ideological spread to validate scoring
- enough action history to demo the detail page well

### Politicians population strategy

#### Executive
Use a curated roster array sourced from White House administration pages. This is intentionally small and explicit because the roster is small and we want stable role labels.

#### Senate / House
Use `congress-legislators` current roster and join to Voteview by Bioguide ID.

Subset selection:
- keep a short priority list of prominent members
- fill remaining slots by ideological spread from Voteview:
  - strong left / right
  - moderates
  - leadership

This avoids seeding a random list that feels arbitrary.

### Actions population strategy

#### Congress members
Use Voteview current-congress roll calls.

For each selected House or Senate member:
- pull recent non-procedural votes
- join votes to roll-call descriptions
- keep top 3 actions that have:
  - usable title text
  - usable date
  - usable ideological midpoint

This gives real, recent, structured actions quickly.

#### President
Use recent Federal Register presidential documents.

For v1:
- keep top 3 recent executive-order style records
- source URL goes to the official document

#### Vice President + Cabinet
For v1 under a short timeline, seed:
- one confirmed office-entry `appointment` action from White House material for each official
- optionally add more later where we have structured prior congressional history or department feeds

That is the one area where completeness is intentionally deferred in favor of accuracy.

### Expert score strategy

#### Congress members
Use Voteview `nominate_dim1` directly.

Store:
- `expert_score = nominate_dim1`
- `expert_score_source = "initial_model_v1"`
- `expert_score_confidence = 0.65`
- `last_score_updated_at = seed run timestamp`

#### Executive members with prior congressional record
If a matched Voteview history row exists, use the most recent NOMINATE score and tag it as:
- `expert_score_source = "initial_model_v1"`
- `expert_score_confidence = 0.55`

#### Executive members without Voteview history
Use an initial administration-party baseline:
- Republican administration cabinet baseline: `+0.55`
- Republican vice president baseline: `+0.70`
- Republican president baseline: `+0.82`

Confidence:
- cabinet baseline: `0.30`
- vice president baseline: `0.45`
- president baseline: `0.45`

This is intentionally conservative and explicitly labeled as a low/medium-confidence v1 model seed.

## 3) Minimum good-enough action record for v1

A usable action record should have:
- `title`
- `summary`
- `type`
- `vote` or stance
- `ideological_score`
- `impact_score`
- `action_date`
- `source_url`
- `source_publisher`

### Minimum bar

#### Good enough title
- congressional example:
  - `On Passage of H.R. 42`
  - or `Agreed to Confirmation of Nomination`
- executive example:
  - `Executive Order on ...`

#### Good enough summary
- 1–2 sentences max
- plain-English rewrite from source title/description
- enough to understand what changed

#### Good enough type
- `bill_vote`
- `executive_order`
- `appointment`
- `statement`
- `policy_action`

#### Good enough stance
Map to the existing `vote` enum:
- `yes`
- `no`
- `abstain`
- `issued`
- `supported`
- `opposed`

#### Good enough ideological score
- for congressional actions:
  - use Voteview roll-call midpoint if available
- for presidential docs:
  - use a conservative manual score only if source framing is clear
  - otherwise leave null

#### Good enough source URL
- must point to an official or canonical record
- for Congress:
  - Congress.gov URL when available from Voteview roll-call JSON
- for President:
  - Federal Register URL
- for White House appointment actions:
  - White House announcement or administration page

## 4) Fastest path: empty DB to usable app in under 2 hours

1. Apply `schema.sql`.
2. Run the seed script against Supabase with a service role key.
3. Seed:
   - executive roster
   - 24 senators
   - 24 representatives
   - 3 Voteview actions per selected legislator
   - 3 presidential actions from Federal Register
   - 1 appointment action per VP/cabinet official
4. Point SwiftUI list/detail screens at:
   - `politicians`
   - `actions`
5. Defer:
   - full historical congress
   - full news ingestion
   - full cabinet action normalization

That gets the app to a credible, demoable state quickly with real data and clear provenance.
