-- Permite que las cuentas admin registren su propio progreso al entrar en modo Formación.
-- No permite que un administrador lea, cree o cambie progreso de otra persona.
-- Las políticas de estudiantes existentes permanecen intactas.

begin;

do $$
begin
  if not exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname = 'progress'
      and c.relrowsecurity
  ) then
    raise exception 'RLS must be enabled on public.progress before applying admin training progress policies.';
  end if;
end;
$$;

grant select, insert, update on table public.progress to authenticated;

drop policy if exists "Admins can read own training progress" on public.progress;
create policy "Admins can read own training progress"
on public.progress
for select
to authenticated
using (
  user_id = (select auth.uid())
  and (select public.is_admin())
);

drop policy if exists "Admins can insert own training progress" on public.progress;
create policy "Admins can insert own training progress"
on public.progress
for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and (select public.is_admin())
);

drop policy if exists "Admins can update own training progress" on public.progress;
create policy "Admins can update own training progress"
on public.progress
for update
to authenticated
using (
  user_id = (select auth.uid())
  and (select public.is_admin())
)
with check (
  user_id = (select auth.uid())
  and (select public.is_admin())
);

commit;

