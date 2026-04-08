create extension if not exists pgcrypto;

create type party_enum as enum ('democrat', 'republican', 'independent', 'other');
create type chamber_enum as enum ('house', 'senate', 'executive', 'other');
create type action_type_enum as enum ('bill_vote', 'executive_order', 'statement', 'policy_action', 'appointment', 'procedural_vote', 'other');
create type vote_choice_enum as enum ('yes', 'no', 'abstain', 'signed', 'vetoed', 'issued', 'supported', 'opposed', 'other');

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null unique,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.politicians (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  role text not null,
  state text,
  bioguide_id text,
  voteview_icpsr integer,
  party party_enum not null,
  bio text,
  photo_url text,
  source_profile_url text,
  official_website_url text,
  chamber chamber_enum not null,
  current boolean not null default true,
  expert_score numeric(4,3),
  expert_score_source text,
  expert_score_confidence numeric(4,3),
  last_score_updated_at timestamptz,
  user_score_average numeric(4,3) not null default 0,
  user_score_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint politicians_expert_score_range check (expert_score is null or expert_score between -1 and 1),
  constraint politicians_expert_confidence_range check (expert_score_confidence is null or expert_score_confidence between 0 and 1),
  constraint politicians_user_score_average_range check (user_score_average between -1 and 1),
  constraint politicians_user_score_count_nonnegative check (user_score_count >= 0)
);

create index if not exists politicians_current_chamber_party_idx on public.politicians (current, chamber, party);
create index if not exists politicians_state_idx on public.politicians (state);
create index if not exists politicians_name_idx on public.politicians (name);
create index if not exists politicians_bioguide_idx on public.politicians (bioguide_id);
create index if not exists politicians_voteview_icpsr_idx on public.politicians (voteview_icpsr);
create index if not exists politicians_expert_score_idx on public.politicians (expert_score);
create index if not exists politicians_user_score_average_idx on public.politicians (user_score_average);

create table if not exists public.actions (
  id uuid primary key default gen_random_uuid(),
  politician_id uuid not null references public.politicians (id) on delete cascade,
  type action_type_enum not null,
  title text not null,
  summary text not null,
  vote vote_choice_enum,
  action_date date not null,
  ideological_score numeric(4,3),
  impact_score numeric(4,3) not null default 0,
  source_url text,
  source_publisher text,
  created_at timestamptz not null default now(),
  constraint actions_ideological_score_range check (ideological_score is null or ideological_score between -1 and 1),
  constraint actions_impact_score_range check (impact_score between 0 and 1)
);

create index if not exists actions_politician_idx on public.actions (politician_id);
create index if not exists actions_politician_date_idx on public.actions (politician_id, action_date desc);
create index if not exists actions_politician_type_date_idx on public.actions (politician_id, type, action_date desc);
create index if not exists actions_impact_score_idx on public.actions (impact_score desc);

create table if not exists public.user_ratings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  politician_id uuid not null references public.politicians (id) on delete cascade,
  score numeric(4,3) not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint user_ratings_score_range check (score between -1 and 1),
  constraint user_ratings_user_politician_unique unique (user_id, politician_id)
);

create index if not exists user_ratings_politician_idx on public.user_ratings (politician_id);
create index if not exists user_ratings_user_idx on public.user_ratings (user_id);

create table if not exists public.news_items (
  id uuid primary key default gen_random_uuid(),
  headline text not null,
  publisher text not null,
  url text not null unique,
  published_at timestamptz not null,
  summary text,
  created_at timestamptz not null default now()
);

create index if not exists news_items_published_at_idx on public.news_items (published_at desc);
create index if not exists news_items_publisher_idx on public.news_items (publisher);

create table if not exists public.politician_news_links (
  politician_id uuid not null references public.politicians (id) on delete cascade,
  news_item_id uuid not null references public.news_items (id) on delete cascade,
  match_reason text,
  created_at timestamptz not null default now(),
  primary key (politician_id, news_item_id)
);

create index if not exists politician_news_links_politician_idx on public.politician_news_links (politician_id);
create index if not exists politician_news_links_news_idx on public.politician_news_links (news_item_id);

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace trigger profiles_touch_updated_at
before update on public.profiles
for each row execute function public.touch_updated_at();

create or replace trigger politicians_touch_updated_at
before update on public.politicians
for each row execute function public.touch_updated_at();

create or replace trigger user_ratings_touch_updated_at
before update on public.user_ratings
for each row execute function public.touch_updated_at();

create or replace function public.recompute_politician_user_score(p_politician_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_average numeric(4,3);
  v_count integer;
begin
  select
    coalesce(avg(score)::numeric(4,3), 0),
    count(*)::integer
  into v_average, v_count
  from public.user_ratings
  where politician_id = p_politician_id;

  update public.politicians
  set
    user_score_average = coalesce(v_average, 0),
    user_score_count = coalesce(v_count, 0),
    updated_at = now()
  where id = p_politician_id;
end;
$$;

create or replace function public.submit_user_rating(p_politician_id uuid, p_score numeric)
returns table (politician_id uuid, user_score_average numeric, user_score_count integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  if p_score < -1 or p_score > 1 then
    raise exception 'score must be between -1.0 and 1.0';
  end if;

  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception 'not authenticated';
  end if;

  insert into public.user_ratings (user_id, politician_id, score)
  values (v_user_id, p_politician_id, p_score)
  on conflict (user_id, politician_id)
  do update
    set score = excluded.score,
        updated_at = now();

  perform public.recompute_politician_user_score(p_politician_id);

  return query
  select p.id, p.user_score_average, p.user_score_count
  from public.politicians p
  where p.id = p_politician_id;
end;
$$;

create or replace function public.delete_user_rating(p_politician_id uuid)
returns table (politician_id uuid, user_score_average numeric, user_score_count integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception 'not authenticated';
  end if;

  delete from public.user_ratings
  where user_id = v_user_id
    and politician_id = p_politician_id;

  perform public.recompute_politician_user_score(p_politician_id);

  return query
  select p.id, p.user_score_average, p.user_score_count
  from public.politicians p
  where p.id = p_politician_id;
end;
$$;

alter table public.profiles enable row level security;
alter table public.politicians enable row level security;
alter table public.actions enable row level security;
alter table public.user_ratings enable row level security;
alter table public.news_items enable row level security;
alter table public.politician_news_links enable row level security;

create policy "profiles are viewable" on public.profiles for select using (true);
create policy "users can update own profile" on public.profiles for update using (auth.uid() = id);
create policy "users can insert own profile" on public.profiles for insert with check (auth.uid() = id);

create policy "politicians are public readable" on public.politicians for select using (true);
create policy "actions are public readable" on public.actions for select using (true);
create policy "news items are public readable" on public.news_items for select using (true);
create policy "politician news links are public readable" on public.politician_news_links for select using (true);
create policy "user ratings are readable" on public.user_ratings for select using (true);
create policy "users can manage own ratings directly if needed" on public.user_ratings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
