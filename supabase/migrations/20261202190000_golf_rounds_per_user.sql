-- Golf scorecard: make every round private to the user who created it.
-- Touches public.golf_rounds only. No EasyNotes tables, policies, triggers or auth settings.

begin;

-- Existing rows are test data with no owner.
delete from public.golf_rounds;

alter table public.golf_rounds
  add column user_id uuid not null default auth.uid()
  references auth.users(id) on delete cascade;

-- Remove the old open-access policies.
drop policy if exists "golf read"   on public.golf_rounds;
drop policy if exists "golf insert" on public.golf_rounds;
drop policy if exists "golf update" on public.golf_rounds;
drop policy if exists "golf delete" on public.golf_rounds;

-- Signed-in users only, and only their own rows. (select auth.uid()) is evaluated once per query.
create policy "golf own select" on public.golf_rounds
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "golf own insert" on public.golf_rounds
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "golf own update" on public.golf_rounds
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "golf own delete" on public.golf_rounds
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- Anon gets nothing, not even table privileges.
revoke all on public.golf_rounds from anon;

create index if not exists golf_rounds_user_created_idx
  on public.golf_rounds (user_id, created_at desc);

commit;
