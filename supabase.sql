-- La semaine à la maison : à exécuter une fois dans Supabase > SQL Editor
create table if not exists public.docs (
  collection text not null,
  id text not null,
  data jsonb not null,
  primary key (collection, id)
);
alter table public.docs enable row level security;
revoke all on public.docs from anon;
grant select, insert, update, delete on public.docs to authenticated;

-- Seul le compte familial a accès (changer l'adresse ici ET dans config.js si besoin)
drop policy if exists famille on public.docs;
create policy famille on public.docs for all to authenticated
  using ((auth.jwt() ->> 'email') = 'famille@maison.local')
  with check ((auth.jwt() ->> 'email') = 'famille@maison.local');

alter publication supabase_realtime add table public.docs;

