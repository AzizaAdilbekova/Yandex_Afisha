-- Проверка доступных схем
SELECT schema_name
FROM information_schema.schemata;

-- Список таблиц в схеме afisha
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'afisha';

-- Структура таблиц (колонки и их типы)
SELECT table_name, column_name, data_type
FROM information_schema.COLUMNS 
WHERE table_schema ='afisha'
ORDER BY table_name;

-- Проверка ключей и ограничений
SELECT table_schema, table_name, column_name, constraint_name
FROM information_schema.key_column_usage 
WHERE table_schema = 'afisha';



-- === Проверка количества строк и дубликатов идентификаторов ===

-- Количество строк в purchases
SELECT COUNT(*) FROM afisha.purchases;
-- Уникальные order_id
SELECT COUNT(DISTINCT order_id) FROM afisha.purchases;

-- Поиск дублей order_id
SELECT order_id, COUNT(*) AS cnt
FROM afisha.purchases
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- То же самое для events
SELECT COUNT(*) FROM afisha.events;
SELECT COUNT(DISTINCT event_id) FROM afisha.events;

SELECT event_id, COUNT(*) AS cnt
FROM afisha.events
GROUP BY event_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- Для city
SELECT COUNT(*) FROM afisha.city;
SELECT COUNT(DISTINCT city_id) FROM afisha.city;

SELECT city_id, COUNT(*) AS cnt
FROM afisha.city
GROUP BY city_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- Для venues
SELECT COUNT(*) FROM afisha.venues;
SELECT COUNT(DISTINCT venue_id) FROM afisha.venues;

SELECT venue_id, COUNT(*) AS cnt
FROM afisha.venues
GROUP BY venue_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- Для regions
SELECT COUNT(*) FROM afisha.regions;
SELECT COUNT(DISTINCT region_id) FROM afisha.regions;

SELECT region_id, COUNT(*) AS cnt
FROM afisha.regions
GROUP BY region_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;



-- === Проверка NULL-значений в ключевых колонках ===

SELECT COUNT(*) AS null_order_id
FROM afisha.purchases
WHERE order_id IS NULL;

SELECT COUNT(*) AS null_order_id
FROM afisha.events
WHERE event_id IS NULL;

SELECT COUNT(*) AS null_order_id
FROM afisha.city
WHERE city_id IS NULL;

SELECT COUNT(*) AS null_order_id
FROM afisha.venues
WHERE venue_id IS NULL;

SELECT COUNT(*) AS null_order_id
FROM afisha.regions
WHERE region_id IS NULL;



-- === Проверка целостности связей между таблицами ===

-- purchases.event_id → events.event_id
SELECT COUNT(*) AS broken_links
FROM afisha.purchases p
LEFT JOIN afisha.events e ON p.event_id = e.event_id
WHERE e.event_id IS NULL;

-- events.city_id → city.city_id
SELECT COUNT(*) AS broken_links
FROM afisha.events e
LEFT JOIN afisha.city c ON e.city_id = c.city_id
WHERE c.city_id IS NULL;

-- events.venue_id → venues.venue_id
SELECT COUNT(*) AS broken_links
FROM afisha.events e
LEFT JOIN afisha.venues v ON e.venue_id = v.venue_id
WHERE v.venue_id IS NULL;

-- city.region_id → regions.region_id
SELECT COUNT(*) AS broken_links
FROM afisha.city c
LEFT JOIN afisha.regions r ON c.region_id = r.region_id
WHERE r.region_id IS NULL;



-- === Проверка качества категориальных данных ===

-- Уникальные девайсы
SELECT DISTINCT device_type_canonical
FROM afisha.purchases
ORDER BY 1;

-- Есть ли пробелы вокруг значений
SELECT COUNT(*) AS with_spaces
FROM afisha.purchases
WHERE device_type_canonical IS NOT NULL
  AND device_type_canonical <> TRIM(device_type_canonical);

-- Нормализация device_type_canonical
SELECT LOWER(TRIM(device_type_canonical)) AS norm,
       COUNT(*) AS rows,
       COUNT(DISTINCT device_type_canonical) AS variants
FROM afisha.purchases
GROUP BY LOWER(TRIM(device_type_canonical))
HAVING COUNT(DISTINCT device_type_canonical) > 1
ORDER BY rows DESC;

-- Уникальные валюты
SELECT DISTINCT currency_code
FROM afisha.purchases
ORDER BY 1;

-- Проверка дублей валют после нормализации
SELECT LOWER(TRIM(currency_code)) AS norm,
       COUNT(*) AS rows,
       COUNT(DISTINCT currency_code) AS variants
FROM afisha.purchases
WHERE currency_code IS NOT NULL
GROUP BY LOWER(TRIM(currency_code))
HAVING COUNT(DISTINCT currency_code) > 1
ORDER BY rows DESC;

-- Список городов и регионов
SELECT DISTINCT city_name FROM afisha.city ORDER BY 1;
SELECT DISTINCT region_name FROM afisha.regions ORDER BY 1;

-- Проверка дублей по city_name
SELECT LOWER(TRIM(city_name)) AS norm,
       COUNT(*) AS rows,
       COUNT(DISTINCT city_name) AS variants
FROM afisha.city
GROUP BY LOWER(TRIM(city_name))
HAVING COUNT(DISTINCT city_name) > 1
ORDER BY rows DESC;

-- Проверка дублей по region_name
SELECT LOWER(TRIM(region_name)) AS norm,
       COUNT(*) AS rows,
       COUNT(DISTINCT region_name) AS variants
FROM afisha.regions
GROUP BY LOWER(TRIM(region_name))
HAVING COUNT(DISTINCT region_name) > 1
ORDER BY rows DESC;



-- === Проверка корректности числовых значений ===

-- Неверное количество билетов
SELECT COUNT(*) AS bad_tickets
FROM afisha.purchases
WHERE tickets_count IS NULL OR tickets_count <= 0;

-- Неверная выручка
SELECT COUNT(*) AS bad_money
FROM afisha.purchases
WHERE (revenue < 0) OR (total < 0);

-- Несоответствие created_dt_msk и created_ts_msk
SELECT COUNT(*) AS mismatches
FROM afisha.purchases
WHERE created_dt_msk IS NOT NULL
  AND created_ts_msk IS NOT NULL
  AND DATE(created_ts_msk) <> created_dt_msk;



-- === Группировки и основные метрики ===

-- Популярные event_type_main
SELECT e.event_type_main, COUNT(p.order_id) AS orders_count
FROM afisha.purchases p 
JOIN afisha.events e USING(event_id)
GROUP BY e.event_type_main
ORDER BY orders_count DESC;

-- Заказы по устройствам
SELECT device_type_canonical, COUNT(order_id) AS orders_count
FROM afisha.purchases p 
GROUP BY device_type_canonical 
ORDER BY orders_count DESC;

-- Заказы по валютам
SELECT currency_code, COUNT(order_id) AS orders_count
FROM afisha.purchases p 
GROUP BY currency_code 
ORDER BY orders_count DESC;

-- Заказы по городам
SELECT c.city_name, COUNT(p.order_id) AS orders_count
FROM afisha.purchases p 
JOIN afisha.events e USING (event_id)
JOIN afisha.city c USING (city_id)
GROUP BY c.city_name 
ORDER BY orders_count DESC ;

-- Заказы по регионам
SELECT r.region_name, COUNT(p.order_id) AS orders_count
FROM afisha.purchases p 
JOIN afisha.events e USING (event_id)
JOIN afisha.city c USING (city_id)
JOIN afisha.regions r USING (region_id)
GROUP BY r.region_name 
ORDER BY orders_count DESC ;



-- === Метрики по revenue ===

SELECT 
	COUNT(revenue) AS total_rows,       -- количество строк
	MIN(revenue) AS min_revenue,        -- минимум
	MAX(revenue) AS max_revenue,        -- максимум
	ROUND(AVG(revenue::integer),2) AS avg_revenue,  -- среднее
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY revenue) AS median_revenue, -- медиана
	SUM(CASE WHEN revenue < 0 THEN 1 ELSE 0 END ) AS negative_values,       -- отрицательные значения
	SUM(CASE WHEN revenue = 0 THEN 1 ELSE 0 END ) AS zero_values            -- нулевые
FROM afisha.purchases p ;


-- Разделение revenue по диапазонам
SELECT
	CASE 
		WHEN revenue <100 THEN '0-100'
		WHEN revenue BETWEEN 100 AND 500 THEN '100-500'
		WHEN revenue BETWEEN 500 AND 1000  THEN '500-1000'
		WHEN revenue BETWEEN 1000 AND 5000 THEN '1000-5000'
		ELSE '>5000'
	END AS revenue_range,
	COUNT(*) AS orders_count
FROM afisha.purchases p 
WHERE revenue IS NOT NULL 
GROUP BY revenue_range 
ORDER BY MIN(revenue);


-- Четвертины (квартиль Q1 и Q3)
SELECT
	PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY revenue) AS q1,
	PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY revenue) AS q3
FROM afisha.purchases p ;

-- Выбросы
SELECT *
FROM afisha.purchases
WHERE revenue <116 OR revenue > 809;

-- Средняя выручка по количеству билетов
SELECT tickets_count, ROUND(AVG(revenue::int), 2) AS avg_revenue
FROM afisha.purchases
GROUP BY tickets_count
ORDER BY tickets_count;

-- Поиск подозрительных заказов
SELECT order_id, tickets_count, revenue
FROM afisha.purchases
WHERE (tickets_count >= 5 AND revenue < 100)
   OR (tickets_count = 1 AND revenue > 1000);

-- Пропуски revenue
SELECT COUNT(*) AS missing_revenue
FROM afisha.purchases
WHERE revenue IS NULL;



-- === Временные метрики ===

SELECT
    MIN(created_dt_msk) AS first_date,   -- первая дата
    MAX(created_dt_msk) AS last_date     -- последняя дата
FROM afisha.purchases;

-- Динамика по месяцам (количество заказов)
SELECT
    DATE_TRUNC('month', created_dt_msk) AS month,
    COUNT(order_id) AS orders_count
FROM afisha.purchases
GROUP BY month
ORDER BY month;

-- Динамика по дням недели
SELECT
    EXTRACT(DOW FROM created_dt_msk) AS day_of_week,
    COUNT(order_id) AS orders_count
FROM afisha.purchases
GROUP BY day_of_week
ORDER BY day_of_week;

-- Динамика по часам
SELECT
    EXTRACT(HOUR FROM created_ts_msk) AS hour,
    COUNT(order_id) AS orders_count
FROM afisha.purchases
GROUP BY hour
ORDER BY hour;

-- Выручка по месяцам
SELECT
    DATE_TRUNC('month', created_dt_msk) AS month,
    SUM(revenue) AS total_revenue
FROM afisha.purchases
GROUP BY month
ORDER BY month;



-- === Возрастные ограничения ===

SELECT COUNT(order_id), age_limit
FROM afisha.purchases p 
GROUP BY age_limit;

-- Пропуски tickets_count
SELECT tickets_count
FROM afisha.purchases p 
WHERE p.tickets_count IS NULL ;



-- === Метрики по валютам (расширенные) ===

SELECT
    currency_code,
    COUNT(revenue) AS total_orders,
    ROUND(AVG(revenue::int), 2) AS avg_revenue,
    MIN(revenue) AS min_revenue,
    MAX(revenue) AS max_revenue,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY revenue) AS median_revenue,
    SUM(CASE WHEN revenue < 0 THEN 1 ELSE 0 END) AS negative_values,
    SUM(CASE WHEN revenue = 0 THEN 1 ELSE 0 END) AS zero_values
FROM afisha.purchases
WHERE currency_code IS NOT NULL
GROUP BY currency_code
ORDER BY total_orders DESC;



-- === Разные дополнительные проверки ===

-- Количество уникальных городов и регионов
SELECT COUNT(DISTINCT c.city_id),
	COUNT(DISTINCT r.region_id)
FROM afisha.city c 
JOIN afisha.regions r using(region_id);

-- Количество событий и кодов событий
SELECT COUNT(event_id),
COUNT(event_name_code)
FROM afisha.events e;

-- Количество заказов по service_name
SELECT DISTINCT service_name,
count(order_id)
FROM afisha.purchases p 
GROUP BY p.service_name;



-- === Метрики по валютам с пользователями ===

SELECT currency_code,
    SUM(revenue) AS total_revenue,
    COUNT(order_id) AS total_orders,
    AVG(revenue) AS avg_revenue_per_order,
    COUNT(DISTINCT user_id) as total_users
FROM afisha.purchases
GROUP BY currency_code
ORDER BY total_revenue DESC;



-- Отключение synchronize_seqscans (важно для корректности)
WITH set_config_precode AS (
  SELECT set_config('synchronize_seqscans', 'off', true)
)

-- Статистика по девайсам (только rub)
SELECT device_type_canonical,
    SUM(revenue) as total_revenue,
    COUNT(order_id) as total_orders,
    AVG(revenue) as avg_revenue_per_order,
    ROUND(SUM(revenue)::int / (SELECT SUM(revenue) FROM afisha.purchases WHERE currency_code='rub')::numeric,3) as revenue_share
FROM afisha.purchases
WHERE currency_code = 'rub'  
GROUP BY device_type_canonical
ORDER BY revenue_share  DESC;



-- Метрики по event_type_main (rub)
SELECT 
    e.event_type_main,
    SUM(p.revenue) as total_revenue,
    COUNT(p.order_id) as total_orders,
    AVG(p.revenue) as avg_revenue_per_order,
    COUNT(DISTINCT e.event_name_code) as total_event_name,
    AVG(p.tickets_count) as avg_tickets,
    SUM(p.revenue) / SUM(p.tickets_count) as avg_ticket_revenue,
    ROUND(SUM(p.revenue)::numeric / (SELECT SUM(revenue)::int FROM afisha.purchases WHERE currency_code='rub'),3) as revenue_share
FROM afisha.purchases p 
LEFT JOIN afisha.events e USING (event_id)
WHERE currency_code = 'rub'
GROUP BY e.event_type_main
ORDER BY total_orders DESC; 



-- === Метрики по неделям ===

SELECT 
    DATE_TRUNC('week', created_dt_msk)::date as week,
    SUM(revenue) as total_revenue,
    COUNT(order_id) as total_orders,
    COUNT(DISTINCT user_id) as total_users,
    SUM(revenue) / COUNT(order_id) as revenue_per_order
FROM afisha.purchases
WHERE currency_code = 'rub'
GROUP BY week
ORDER BY week;



-- === ТОП регионов по выручке ===

SELECT 
    r.region_name,
    SUM(p.revenue) as total_revenue,
    COUNT(p.order_id) as total_orders,
    COUNT(DISTINCT p.user_id) as total_users,
    SUM(p.tickets_count) as total_tickets,
    SUM(p.revenue) / SUM(p.tickets_count) as one_ticket_cost
FROM afisha.purchases p 
LEFT JOIN afisha.events e USING(event_id)
LEFT JOIN afisha.city c USING (city_id)
LEFT JOIN afisha.regions r USING(region_id)
WHERE p.currency_code = 'rub'
GROUP BY r.region_name
ORDER BY total_revenue DESC
LIMIT 7;
