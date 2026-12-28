-- O dono não pode mudar o próprio papel por add_company_member.
--
-- Antes, adicionar o próprio e-mail como motorista rebaixava quem chamou. Se fosse o único dono, a
-- empresa ficava sem ninguém para cadastrar nada, e não dava para desfazer pelo app. A RLS já impedia
-- isso no update direto de company_members; esta função é security definer e passava por fora.
--
-- create or replace mantém as permissões da função. Nenhum dado é alterado.
-- Erro novo: BC001 (cannot_change_own_role).

create or replace function public.add_company_member(p_company_id uuid, p_email text, p_role public.member_role)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
  v_email text;
  v_member_id uuid;
begin
  if not private.is_owner(p_company_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  select id, email into v_user_id, v_email from auth.users where lower(email) = lower(trim(p_email));
  if v_user_id is null then
    raise exception 'user_not_found' using errcode = 'P0002';
  end if;

  if v_user_id = (select auth.uid()) then
    raise exception 'cannot_change_own_role' using errcode = 'BC001';
  end if;

  insert into public.company_members (company_id, user_id, email, role)
  values (p_company_id, v_user_id, v_email, p_role)
  on conflict (company_id, user_id) do update set role = excluded.role
  returning id into v_member_id;
  return v_member_id;
end;
$$;
