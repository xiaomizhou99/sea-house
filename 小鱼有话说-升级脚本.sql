-- ============================================================
-- 深海小屋 · 「小鱼有话说」升级
-- Supabase → SQL Editor → New query → 粘贴 → Run（一次即可）
-- 在之前的建表 / 删除脚本之后执行。
-- ============================================================

-- 1. 给留言表加一个类型字段：note = 粉丝纸团，word = 他留给你们的话
alter table public.sea_notes
  add column if not exists kind text default 'note';

-- 2. 发布一句话（口令在数据库校验，粉丝发不了）
create or replace function public.sea_word(
  pwd        text,
  word_body  text,
  word_emoji text default '🐟'
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if pwd is null or pwd <> '2026' then
    raise exception '口令不对';
  end if;

  if btrim(coalesce(word_body, '')) = '' then
    raise exception '内容不能为空';
  end if;

  insert into public.sea_notes (emoji, name, body, owner, kind)
  values (coalesce(nullif(btrim(word_emoji), ''), '🐟'), '他', btrim(word_body), 'host', 'word');
end;
$$;

grant execute on function public.sea_word(text, text, text) to anon;

-- 3. 删掉一句话（同样校验口令）
create or replace function public.sea_delword(
  pwd   text,
  w_id  bigint
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if pwd is null or pwd <> '2026' then
    raise exception '口令不对';
  end if;

  delete from public.sea_notes
   where id = w_id
     and kind = 'word';
end;
$$;

grant execute on function public.sea_delword(text, bigint) to anon;
-- （注：内容由AI生成）
