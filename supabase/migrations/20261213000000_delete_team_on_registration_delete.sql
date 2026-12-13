-- =====================================================================
-- Delete linked team when a registration is deleted.
--
-- The existing sync trigger only fires on status updates. This adds a
-- separate trigger so that deleting a registration (e.g. from the admin
-- panel) also removes its linked team row, keeping the team count in
-- sync with the registration count.
--
-- Safe to re-run.
-- =====================================================================

create or replace function public.delete_team_on_registration_delete()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from public.teams where registration_id = old.id;
  return old;
end $$;

drop trigger if exists registrations_delete_team on public.registrations;
create trigger registrations_delete_team
  after delete on public.registrations
  for each row
  execute function public.delete_team_on_registration_delete();

revoke all on function public.delete_team_on_registration_delete() from public;
grant execute on function public.delete_team_on_registration_delete() to authenticated;

notify pgrst, 'reload schema';
