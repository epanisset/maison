-- Agenda familial partagé : le compte familial voit tout, les foyers invités voient l'agenda
-- (sauf le privé) et ne modifient que leurs propres entrées.
create table if not exists public.membres (
  uid uuid primary key references auth.users(id) on delete cascade,
  identifiant text not null unique,
  nom text not null
);
create table if not exists public.agenda (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null default auth.uid(),
  qui text not null,
  type text not null check (type in ('maison','rencontre')),
  debut date not null,
  fin date not null,
  titre text not null default '',
  note text not null default '',
  prive boolean not null default false,
  check (fin >= debut)
);
alter table public.membres enable row level security;
alter table public.agenda enable row level security;
revoke all on public.membres, public.agenda from anon;

create policy membres_famille on public.membres for all to authenticated
  using ((auth.jwt() ->> 'email') = 'famille@maison.local')
  with check ((auth.jwt() ->> 'email') = 'famille@maison.local');
create policy membres_moi on public.membres for select to authenticated
  using (uid = auth.uid());

create policy agenda_famille on public.agenda for all to authenticated
  using ((auth.jwt() ->> 'email') = 'famille@maison.local')
  with check ((auth.jwt() ->> 'email') = 'famille@maison.local');
create policy agenda_lire on public.agenda for select to authenticated
  using (exists (select 1 from public.membres m where m.uid = auth.uid()) and (not prive or owner = auth.uid()));
create policy agenda_ajouter on public.agenda for insert to authenticated
  with check (owner = auth.uid() and not prive and qui = (select m.nom from public.membres m where m.uid = auth.uid()));
create policy agenda_modifier on public.agenda for update to authenticated
  using (owner = auth.uid() and exists (select 1 from public.membres m where m.uid = auth.uid()))
  with check (owner = auth.uid() and not prive and qui = (select m.nom from public.membres m where m.uid = auth.uid()));
create policy agenda_supprimer on public.agenda for delete to authenticated
  using (owner = auth.uid() and exists (select 1 from public.membres m where m.uid = auth.uid()));

-- Le compte familial autorise un compte déjà créé dans Authentication > Users
create or replace function public.ajouter_foyer(p_identifiant text, p_nom text)
returns void language plpgsql security definer set search_path = '' as $$
declare v_uid uuid; v_id text := lower(trim(p_identifiant));
begin
  if coalesce(auth.jwt() ->> 'email', '') <> 'famille@maison.local' then raise exception 'interdit'; end if;
  select id into v_uid from auth.users
   where email = case when position('@' in v_id) > 0 then v_id else v_id || '@maison.local' end
     and email <> 'famille@maison.local';
  if v_uid is null then raise exception 'compte introuvable'; end if;
  insert into public.membres (uid, identifiant, nom) values (v_uid, v_id, trim(p_nom))
  on conflict (uid) do update set identifiant = excluded.identifiant, nom = excluded.nom;
end $$;
revoke all on function public.ajouter_foyer(text, text) from public, anon;
grant execute on function public.ajouter_foyer(text, text) to authenticated;

alter publication supabase_realtime add table public.agenda;
