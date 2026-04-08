# RottenPotatoes v1 Build Plan

## 1) Final Product Architecture

### Product shape
- Frontend: SwiftUI iOS app
- Backend: Supabase
- Auth: Supabase Auth
- Database: Postgres via Supabase
- News ingestion: server-side import job into `news_items`, not direct client-to-news-API calls

### App layers

#### SwiftUI layer
Responsible for:
- screen composition
- navigation
- local UI state
- async loading states
- rendering ideological indicators
- sending user actions to the service layer

#### Service layer
Responsible for:
- Supabase auth session handling
- loading lists/detail data
- invoking RPC for ratings
- mapping network rows into app models
- keeping SwiftUI views free of SQL/backend details

#### Supabase layer
Responsible for:
- canonical data storage
- row-level security
- aggregate crowd score writes
- one-rating-per-user enforcement
- index-backed query performance
- future data ingestion from official sources/news pipelines

### Recommended project structure

```text
RottenPotatoesIOS/
  Docs/
    V1_BUILD_PLAN.md
  Supabase/
    schema.sql
  RottenPotatoes/
    App/
      RottenPotatoesApp.swift
      AppEnvironment.swift
      RootTabView.swift
    Models/
      Politician.swift
      ActionRecord.swift
      NewsItem.swift
      UserRating.swift
      Filters.swift
    Services/
      SupabaseClientProvider.swift
      AuthService.swift
      PoliticianService.swift
      RatingService.swift
      NewsService.swift
    Features/
      Home/
        PoliticianListView.swift
      Detail/
        PoliticianDetailView.swift
      Search/
        SearchView.swift
    Components/
      RatingSliderComponent.swift
      IdeologyMeterView.swift
      FilterSortBar.swift
```

### File ownership

#### SwiftUI app files
- `RottenPotatoesApp.swift`: app entry, dependency injection
- `AppEnvironment.swift`: shared service container
- `RootTabView.swift`: tab/navigation shell
- `PoliticianListView.swift`: home list/filter/sort
- `PoliticianDetailView.swift`: profile, action history, rating interaction, news list
- `SearchView.swift`: focused search experience
- `RatingSliderComponent.swift`: reusable score submission control
- `IdeologyMeterView.swift`: visual blue-to-red meter
- `FilterSortBar.swift`: chamber/state/sort controls

#### Supabase-owned logic
- auth users and profile records
- politicians/actions/news persistence
- RLS policies
- unique user rating enforcement
- aggregate crowd score updates
- query indexes

#### SQL / RPC / Edge function split

##### SQL tables + constraints
Use SQL for:
- schema
- foreign keys
- unique constraints
- enums
- indexes
- range checks like score `between -1 and 1`

##### RPC functions
Use RPC for:
- submit/update a user rating
- delete a rating later if supported
- recompute one politician aggregate score atomically

Why: this is the safest place for score math because it runs transactionally and does not trust the client.

##### Edge functions
Use edge functions only for:
- news ingestion from external APIs
- batch seeding/import jobs
- scheduled official data refreshes

Do **not** use edge functions for crowd-score writes in v1. RPC is simpler and safer.

### Data flow
1. SwiftUI screen requests data from service.
2. Service fetches rows from Supabase or calls RPC.
3. Service maps rows into Swift models.
4. Views render models.
5. User rating submits through `RatingService.submitRating(...)`.
6. Service calls Supabase RPC.
7. RPC upserts the rating and recomputes aggregate fields on `politicians`.
8. Client refreshes the politician detail model.

### Deferred from v1
- `congress_sessions` table: defer
- `politician_terms` / `politician_offices`: defer as full history tables

Reason: current v1 can ship with current-office data on `politicians` and current action history. Those historical tables are worth adding when full timeline/history import begins.

---

## 2) Supabase Schema

### Recommended enums
- `party_enum`: `democrat`, `republican`, `independent`, `other`
- `chamber_enum`: `house`, `senate`, `executive`, `other`
- `action_type_enum`: `bill_vote`, `executive_order`, `statement`, `policy_action`, `appointment`, `procedural_vote`, `other`
- `vote_choice_enum`: `yes`, `no`, `abstain`, `signed`, `vetoed`, `issued`, `supported`, `opposed`, `other`

### Profiles
Use Supabase Auth `auth.users` plus app-facing `profiles`.

Columns:
- `id uuid primary key references auth.users(id) on delete cascade`
- `username text not null unique`
- `display_name text`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

Indexes:
- unique index on `username`

### Politicians
Columns:
- `id uuid primary key default gen_random_uuid()`
- `slug text not null unique`
- `name text not null`
- `role text not null`
- `state text`
- `party party_enum not null`
- `bio text`
- `photo_url text`
- `chamber chamber_enum not null`
- `current boolean not null default true`
- `expert_score numeric(4,3)`
- `expert_score_source text`
- `expert_score_confidence numeric(4,3)`
- `last_score_updated_at timestamptz`
- `user_score_average numeric(4,3) not null default 0`
- `user_score_count integer not null default 0`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

Checks:
- `expert_score between -1 and 1`
- `expert_score_confidence between 0 and 1`
- `user_score_average between -1 and 1`
- `user_score_count >= 0`

Indexes:
- unique index on `slug`
- index on `(current, chamber, party)`
- index on `state`
- index on `name`
- index on `expert_score`
- index on `user_score_average`

### Actions
V1 decision: keep `actions` denormalized per politician record for simplicity. One action row belongs to one politician.

Columns:
- `id uuid primary key default gen_random_uuid()`
- `politician_id uuid not null references politicians(id) on delete cascade`
- `type action_type_enum not null`
- `title text not null`
- `summary text not null`
- `vote vote_choice_enum`
- `action_date date not null`
- `ideological_score numeric(4,3)`
- `impact_score numeric(4,3) not null default 0`
- `source_url text`
- `source_publisher text`
- `created_at timestamptz not null default now()`

Checks:
- `ideological_score between -1 and 1`
- `impact_score between 0 and 1`

Indexes:
- index on `politician_id`
- composite index on `(politician_id, action_date desc)`
- composite index on `(politician_id, type, action_date desc)`
- index on `impact_score desc`

### User ratings
Columns:
- `id uuid primary key default gen_random_uuid()`
- `user_id uuid not null references profiles(id) on delete cascade`
- `politician_id uuid not null references politicians(id) on delete cascade`
- `score numeric(4,3) not null`
- `created_at timestamptz not null default now()`
- `updated_at timestamptz not null default now()`

Checks:
- `score between -1 and 1`

Constraints:
- unique `(user_id, politician_id)`

Indexes:
- unique index on `(user_id, politician_id)`
- index on `politician_id`
- index on `user_id`

### News items
Columns:
- `id uuid primary key default gen_random_uuid()`
- `headline text not null`
- `publisher text not null`
- `url text not null unique`
- `published_at timestamptz not null`
- `summary text`
- `created_at timestamptz not null default now()`

Indexes:
- unique index on `url`
- index on `published_at desc`
- index on `publisher`

### Politician news links
Purpose: many-to-many link between politicians and news items.

Columns:
- `politician_id uuid not null references politicians(id) on delete cascade`
- `news_item_id uuid not null references news_items(id) on delete cascade`
- `match_reason text`
- `created_at timestamptz not null default now()`

Primary key:
- composite primary key `(politician_id, news_item_id)`

Indexes:
- index on `politician_id`
- index on `news_item_id`

### Deferred tables
- `congress_sessions`: defer for v1
- `politician_terms`: defer for v1

These become phase-2 history architecture, not launch blockers.

---

## 3) Aggregate Rating Logic

### Chosen implementation
Use **Supabase RPC function** backed by a single Postgres transaction.

This is the best v1 choice because it:
- guarantees one write path
- prevents clients from directly editing aggregate fields
- keeps aggregate math in the database
- works safely for first rating and update flows
- is simpler than client-side transactions or triggers spread across multiple writes

### Core rule
- one user rating per politician
- user can update that rating later
- `politicians.user_score_average` and `politicians.user_score_count` are recomputed inside the RPC

### Safe flow: first rating
1. Client calls `submit_user_rating(politician_id, score)`.
2. RPC resolves `auth.uid()`.
3. RPC upserts into `user_ratings` on `(user_id, politician_id)`.
4. RPC recalculates average and count from `user_ratings where politician_id = ...`.
5. RPC updates `politicians.user_score_average` and `politicians.user_score_count`.
6. RPC returns the refreshed aggregate.

### Safe flow: rating update
1. Same RPC is called with new score.
2. Existing `user_ratings` row is updated.
3. RPC recomputes aggregate from source-of-truth ratings rows.
4. Politician aggregate fields are updated.
5. RPC returns the refreshed aggregate.

### Safe flow: delete rating later
If supported, use a separate RPC `delete_user_rating(politician_id)`:
1. Resolve `auth.uid()`.
2. Delete the matching `user_ratings` row.
3. Recompute average/count for that politician.
4. If no rows remain, set average to `0` and count to `0`.
5. Return updated aggregate.

### Why not triggers?
Triggers work, but for v1 they spread behavior across hidden write paths and are harder to reason about when debugging rating updates from the app.

### Why not client-side transaction logic?
Too easy to get wrong. Aggregate math should never depend on client trust.

---

## 4) SwiftUI Screen Plan

### App shell
Use `TabView` with:
- `Home`
- `Search`

`PoliticianDetailView` is pushed from list/search.

### Home / PoliticianListView
Loads:
- current politicians list
- filtered by chamber/state/current
- sorted by expert score, crowd score, or name

Components:
- `FilterSortBar`
- `IdeologyMeterView`
- lightweight politician row card

State:
- politicians array
- loading state
- error state
- selected chamber filter
- selected state filter
- selected sort mode

User interactions:
- filter by chamber
- filter by state
- sort list
- tap politician to open detail

### PoliticianDetailView
Loads:
- politician detail
- actions for politician
- linked news items
- current user rating for that politician if signed in

Components:
- hero/profile header
- `IdeologyMeterView` for expert score
- `IdeologyMeterView` for crowd score
- `RatingSliderComponent`
- action history list
- news section

State:
- politician detail model
- actions array
- news array
- current user rating
- submit/loading state
- error state

User interactions:
- submit or update rating
- open source URLs
- open news article URLs
- scroll action history

### SearchView
Loads:
- search results for politicians

Components:
- search text field
- results list using same row card style as home

State:
- query string
- debounced query
- results array
- loading state
- empty state

User interactions:
- type politician name
- tap result to open detail

### RatingSliderComponent
Purpose:
- reusable score submission UI from `-1.0` to `1.0`

Inputs:
- current score
- submission state
- submit callback

State:
- local slider value
- submission in progress

User interactions:
- drag slider
- tap submit/update
- optionally reset to current saved value

### Filter/sort UI
Use `FilterSortBar` with:
- chamber filter
- state filter
- sort selection

Keep it compact and neutral. This should not feel partisan or gamified.

### UI principles
- calm typography
- restrained card design
- blue/red only for ideology indicators and action score accents
- white/light neutral surfaces
- clear source labels
- no meme framing in the actual product UI

---

## 5) Build Order

### Phase 1: schema + seed data
Deliverable:
- Supabase schema applied
- seed data for executive branch + sample House/Senate politicians + sample action rows

Main files:
- `Supabase/schema.sql`
- `Supabase/seed.sql` (next step)

Testable:
- tables exist
- sample queries return seeded rows
- RPC functions work from SQL editor

### Phase 2: Supabase integration in SwiftUI
Deliverable:
- app boots with Supabase client configured
- auth session available
- services can fetch politicians

Main files:
- `RottenPotatoes/App/RottenPotatoesApp.swift`
- `RottenPotatoes/App/AppEnvironment.swift`
- `RottenPotatoes/Services/SupabaseClientProvider.swift`
- `RottenPotatoes/Services/AuthService.swift`
- `RottenPotatoes/Services/PoliticianService.swift`

Testable:
- app launches
- can fetch politician list from Supabase
- auth session state can be read

### Phase 3: list/detail/search
Deliverable:
- Home list works
- Search works
- Detail screen loads politician + actions + news

Main files:
- `Features/Home/PoliticianListView.swift`
- `Features/Search/SearchView.swift`
- `Features/Detail/PoliticianDetailView.swift`
- `Components/IdeologyMeterView.swift`
- `Components/FilterSortBar.swift`
- model files

Testable:
- browse politicians
- search by name
- open detail and see action history

### Phase 4: user ratings
Deliverable:
- signed-in user can rate exactly once per politician
- user can update rating
- crowd aggregate updates correctly

Main files:
- `Services/RatingService.swift`
- `Components/RatingSliderComponent.swift`
- Supabase RPC functions in `schema.sql`

Testable:
- first rating works
- updating rating changes crowd score
- aggregate count is correct

### Phase 5: news integration
Deliverable:
- show recent linked news items in detail view
- simple ingestion path ready for server-side refresh job

Main files:
- `Services/NewsService.swift`
- `news_items` + `politician_news_links`
- edge function later for ingestion

Testable:
- detail page shows linked headlines
- article opens externally

### Phase 6: polish
Deliverable:
- refined loading/empty/error states
- caching
- accessibility labels
- better filtering and sort defaults

Main files:
- all view/component files
- service error handling

Testable:
- smooth navigation
- empty states work
- VoiceOver labels exist for key controls

---

## Recommended minimal v1 schema
- `profiles`
- `politicians`
- `actions`
- `user_ratings`
- `news_items`
- `politician_news_links`

Defer:
- `congress_sessions`
- `politician_terms`

## Single best first coding step
Implement `Supabase/schema.sql` and run seed data against it.

Reason: the app structure, services, and screen work are all cleaner once the data contract is real.
