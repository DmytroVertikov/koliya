-- Дата «Проверено» на страницах маршрутов = самое свежее connections.updated_at среди показанных вариантов.
-- Раньше при обновлении расписания поезда (save_train_stops) варианты не трогались, и дата оставалась старой.
-- Теперь, если расписание поезда реально изменилось (станции, порядок, время), updated_at обновляется у всех вариантов, где поезд есть.
-- Сама по себе галочка «Проверить» (needs_check) расписанием не считается. Выполнить один раз в SQL Editor Supabase.
create or replace function public.save_train_stops(p_train integer, p_stops jsonb)
returns void language plpgsql as $function$
declare
    changed boolean;
begin
    select exists (
               select 1 from jsonb_array_elements(p_stops) x
               left join public.train_stops s on s.id = (x ->> 'id')::integer and s.train_id = p_train
               where s.id is null
                  or (s.seq, s.station_id, s.arr_time, s.arr_day, s.dep_time, s.dep_day) is distinct from (
                       (x ->> 'seq')::smallint, (x ->> 'station_id')::integer, nullif(x ->> 'arr_time', '')::time,
                       coalesce(nullif(x ->> 'arr_day', '')::smallint, 0), nullif(x ->> 'dep_time', '')::time,
                       coalesce(nullif(x ->> 'dep_day', '')::smallint, 0)))
        or exists (
               select 1 from public.train_stops s
               where s.train_id = p_train
                 and s.id not in (select (x ->> 'id')::integer from jsonb_array_elements(p_stops) x where x ->> 'id' is not null))
    into changed;

    delete from public.train_stops
    where train_id = p_train
      and id not in (select (x ->> 'id')::integer from jsonb_array_elements(p_stops) x where x ->> 'id' is not null);
    insert into public.train_stops (id, train_id, seq, station_id, arr_time, arr_day, dep_time, dep_day, needs_check)
    select coalesce((x ->> 'id')::integer, nextval(pg_get_serial_sequence('public.train_stops', 'id'))::integer),
           p_train,
           (x ->> 'seq')::smallint,
           (x ->> 'station_id')::integer,
           nullif(x ->> 'arr_time', '')::time,
           coalesce(nullif(x ->> 'arr_day', '')::smallint, 0),
           nullif(x ->> 'dep_time', '')::time,
           coalesce(nullif(x ->> 'dep_day', '')::smallint, 0),
           coalesce((x ->> 'needs_check')::boolean, false)
    from jsonb_array_elements(p_stops) x
    on conflict (id) do update set
        seq = excluded.seq, station_id = excluded.station_id,
        arr_time = excluded.arr_time, arr_day = excluded.arr_day,
        dep_time = excluded.dep_time, dep_day = excluded.dep_day,
        needs_check = excluded.needs_check;

    if changed then
        update public.connections set updated_at = now()
        where id in (select connection_id from public.connection_legs where train_id = p_train);
    end if;
end $function$;
