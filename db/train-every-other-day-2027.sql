-- Поезда 70О/70К и 132О/132Л, график 2026–2027: чётность чисел меняется по месяцам, рейсы идут строго через день.
-- Выполнить после слияния ветки с поддержкой «Через день с … по …», затем «Пересобрать сайт».
update public.trains set freq = 'Через день с 27.12.2026 по 10.12.2027', badge = null where number = '070О';
update public.trains set freq = 'Через день с 26.12.2026 по 11.12.2027', badge = null where number = '070К';
update public.trains set freq = 'Через день с 13.12.2026 по 10.12.2027' where number = '132О';
update public.trains set freq = 'Через день с 26.12.2026 по 11.12.2027' where number = '132Л';
update public.connections set updated_at = now()
where id in (select l.connection_id from public.connection_legs l join public.trains t on t.id = l.train_id
             where t.number in ('070О', '070К', '132О', '132Л'));
