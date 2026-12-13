-- Убираем блок «Аэропорты»: ссылки и тексты заголовка. Выполнить в Supabase → SQL Editor, затем «Пересобрать сайт».
delete from public.home_links where kind = 'airport';
delete from public.ui_texts where key in ('ix.fly.h', 'ix.fly.p');
alter table public.home_links drop constraint if exists home_links_kind_check;
alter table public.home_links add constraint home_links_kind_check check (kind in ('phone', 'buy'));
