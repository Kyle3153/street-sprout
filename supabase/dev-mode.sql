-- Street Sprout: one-time setup for Developer Mode.
-- Paste all of this into Supabase (SQL Editor), type your own six digits over PUT-6-DIGITS-HERE, and press Run.
-- Only a scrambled (bcrypt) copy of the passcode is stored. Running it again changes the passcode.
create extension if not exists pgcrypto with schema extensions;
create schema if not exists private;
create table if not exists private.dev_gate(
  id int primary key default 1 check (id = 1),
  hash text not null,
  fails int not null default 0,
  locked_until timestamptz);

do $setup$
declare code text := 'PUT-6-DIGITS-HERE';
begin
  if code !~ '^[0-9]{6}$' then raise exception 'Type your six digits over PUT-6-DIGITS-HERE first, then press Run again.'; end if;
  insert into private.dev_gate(id, hash) values (1, extensions.crypt(code, extensions.gen_salt('bf', 10)))
    on conflict (id) do update set hash = excluded.hash, fails = 0, locked_until = null;
end $setup$;

create or replace function public.dev_unlock(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $fn$
declare g private.dev_gate%rowtype;
begin
  select * into g from private.dev_gate where id = 1 for update;
  if not found then return jsonb_build_object('ok', false, 'setup', true); end if;
  if g.locked_until > now() then
    return jsonb_build_object('ok', false, 'wait', ceil(extract(epoch from g.locked_until - now())));
  end if;
  if p_code ~ '^[0-9]{6}$' and extensions.crypt(p_code, g.hash) = g.hash then
    update private.dev_gate set fails = 0, locked_until = null where id = 1;
    return jsonb_build_object('ok', true);
  end if;
  if g.fails >= 4 then
    update private.dev_gate set fails = 0, locked_until = now() + interval '60 seconds' where id = 1;
    return jsonb_build_object('ok', false, 'wait', 60);
  end if;
  update private.dev_gate set fails = fails + 1 where id = 1;
  return jsonb_build_object('ok', false, 'left', 4 - g.fails);
end $fn$;
revoke all on function public.dev_unlock(text) from public;
grant execute on function public.dev_unlock(text) to anon;
