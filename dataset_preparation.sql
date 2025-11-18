SELECT *,
       created_dt_msk::date - LAG(created_dt_msk) OVER(PARTITION BY user_id ORDER BY created_dt_msk)::date 
AS days_since_prev
FROM afisha.purchases
WHERE -- Фильтруем тип устройства
 device_type_canonical IN ('mobile',
                           'desktop'); 

SELECT -- Выгружаем данные таблицы events:
 e.event_id,
 e.event_name_code AS event_name,
 e.event_type_description,
 e.event_type_main,
 e.organizers, 
 -- Выгружаем информацию о городе и регионе:
 r.region_name,
 c.city_name,
 c.city_id, 
 -- Выгружаем информацию о площадке:
 v.venue_id,
 v.venue_name,
 v.address AS venue_address
FROM afisha.events AS e
LEFT JOIN afisha.venues AS v USING(venue_id)
LEFT JOIN afisha.city AS c USING(city_id)
LEFT JOIN afisha.regions AS r USING(region_id)
WHERE e.event_id IN
    (SELECT DISTINCT event_id
     FROM afisha.purchases
     WHERE -- Фильтруем тип устройства
 device_type_canonical IN ('mobile',
                           'desktop'))
  AND e.event_type_main != 'фильм'; 