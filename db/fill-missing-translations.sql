-- Недостающие переводы: названия двух станций на en/pl.
-- Выполнить в Supabase → SQL Editor, затем «Пересобрать сайт».
-- Заполняются только ПУСТЫЕ поля: введённое вручную не затирается.
-- Формы «в …» (in_*) не нужны: обе станции не бывают пересадочными, а у остальных станций без них
-- плашка показывает «Пересадка: Название».

update public.stations set name_en = 'Berești', name_pl = 'Berești'
  where name_ru = 'Берешть' and coalesce(name_en, '') = '' and coalesce(name_pl, '') = '';
update public.stations set name_en = 'Ungheni-Iași', name_pl = 'Ungheni-Iași'
  where name_ru = 'Унгень-Яссы' and coalesce(name_en, '') = '' and coalesce(name_pl, '') = '';
