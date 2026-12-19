create table if not exists public.lists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  color_key text not null,
  created_at timestamptz not null default now(),
  constraint lists_title_not_blank check (length(trim(title)) > 0),
  constraint lists_color_key_valid check (color_key in ('violet', 'merah', 'biru', 'kuning', 'hijau', 'pink'))
);

create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  list_id uuid references public.lists(id) on delete set null,
  title text not null,
  detail text not null default '',
  due_date date not null,
  due_time time,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint notes_title_not_blank check (length(trim(title)) > 0)
);

alter table public.lists enable row level security;
alter table public.notes enable row level security;

drop policy if exists "lists select own" on public.lists;
create policy "lists select own"
  on public.lists for select using (auth.uid() = user_id);

drop policy if exists "lists insert own" on public.lists;
create policy "lists insert own"
  on public.lists for insert with check (auth.uid() = user_id);

drop policy if exists "lists update own" on public.lists;
create policy "lists update own"
  on public.lists for update
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "lists delete own" on public.lists;
create policy "lists delete own"
  on public.lists for delete using (auth.uid() = user_id);

drop policy if exists "notes select own" on public.notes;
create policy "notes select own"
  on public.notes for select using (auth.uid() = user_id);

drop policy if exists "notes insert own" on public.notes;
create policy "notes insert own"
  on public.notes for insert with check (auth.uid() = user_id);

drop policy if exists "notes update own" on public.notes;
create policy "notes update own"
  on public.notes for update
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "notes delete own" on public.notes;
create policy "notes delete own"
  on public.notes for delete using (auth.uid() = user_id);

grant select, insert, update, delete on table public.lists to authenticated;
grant select, insert, update, delete on table public.notes to authenticated;

create index if not exists lists_user_idx on public.lists (user_id);
create index if not exists notes_user_due_idx on public.notes (user_id, due_date);

drop trigger if exists notes_set_updated_at on public.notes;
create trigger notes_set_updated_at
  before update on public.notes
  for each row execute function public.set_updated_at();