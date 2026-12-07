-- =====================================================================
-- EBD IEADFAZ-Ebenezer · estrutura do banco no Supabase
-- Cole este script inteiro no SQL Editor do Supabase e clique em "Run".
-- Pode rodar de novo sem problema: ele não apaga dados.
-- =====================================================================

-- 1) Dados do sistema (turmas, pessoas, chamadas, finanças, mensagens…)
create table if not exists public.docs (
  col        text        not null,
  id         text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid        default auth.uid(),
  primary key (col, id)
);
alter table public.docs replica identity full;

-- 2) Perfis de acesso (um por usuário do login)
create table if not exists public.perfis (
  user_id       uuid primary key references auth.users(id) on delete cascade,
  email         text not null,
  nome          text not null default '',
  perfil        text not null default 'professor'
                check (perfil in ('master','secretaria','professor')),
  turma_ids     text[] not null default '{}',
  ativo         boolean not null default false,
  ultimo_acesso timestamptz,
  criado_em     timestamptz not null default now()
);
alter table public.perfis replica identity full;

-- 3) Funções de apoio para as regras de acesso
create or replace function public.eh_ativo() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from perfis where user_id = auth.uid() and ativo)
$$;

create or replace function public.eh_master() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from perfis where user_id = auth.uid() and ativo and perfil = 'master')
$$;

create or replace function public.registrar_acesso() returns void
language sql security definer set search_path = public as $$
  update perfis set ultimo_acesso = now() where user_id = auth.uid()
$$;

grant execute on function public.eh_ativo(), public.eh_master(), public.registrar_acesso() to authenticated;

-- 4) Todo novo cadastro ganha um perfil SEM acesso, até o master liberar.
--    O e-mail do master já entra liberado como master.
create or replace function public.novo_usuario() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  eh_dono boolean := lower(new.email) = 'eliabespessoal@gmail.com';
begin
  insert into perfis (user_id, email, nome, perfil, ativo)
  values (new.id, lower(new.email), coalesce(new.raw_user_meta_data->>'nome', ''),
          case when eh_dono then 'master' else 'professor' end, eh_dono)
  on conflict (user_id) do nothing;
  return new;
end $$;

drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users
  for each row execute function public.novo_usuario();

-- Caso o master já tenha se cadastrado antes deste script:
insert into public.perfis (user_id, email, nome, perfil, ativo)
select id, lower(email), coalesce(raw_user_meta_data->>'nome', ''), 'master', true
from auth.users where lower(email) = 'eliabespessoal@gmail.com'
on conflict (user_id) do update set perfil = 'master', ativo = true;

-- 5) Regras de acesso (Row Level Security)
alter table public.docs   enable row level security;
alter table public.perfis enable row level security;

drop policy if exists docs_ler      on public.docs;
drop policy if exists docs_inserir  on public.docs;
drop policy if exists docs_alterar  on public.docs;
drop policy if exists docs_apagar   on public.docs;
create policy docs_ler     on public.docs for select to authenticated using (public.eh_ativo());
create policy docs_inserir on public.docs for insert to authenticated with check (public.eh_ativo());
create policy docs_alterar on public.docs for update to authenticated using (public.eh_ativo()) with check (public.eh_ativo());
create policy docs_apagar  on public.docs for delete to authenticated using (public.eh_ativo());

drop policy if exists perfis_ler     on public.perfis;
drop policy if exists perfis_alterar on public.perfis;
drop policy if exists perfis_apagar  on public.perfis;
create policy perfis_ler     on public.perfis for select to authenticated using (public.eh_ativo() or user_id = auth.uid());
create policy perfis_alterar on public.perfis for update to authenticated using (public.eh_master()) with check (public.eh_master());
create policy perfis_apagar  on public.perfis for delete to authenticated using (public.eh_master() and user_id <> auth.uid());

-- 6) Atualização em tempo real (todos veem as mudanças na hora)
do $$ begin
  begin alter publication supabase_realtime add table public.docs;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.perfis; exception when duplicate_object then null; end;
end $$;
