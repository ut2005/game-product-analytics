/* Проект «Секреты Тёмнолесья»
 * Автор: Федор Бондаренко
 * Дата: 18.01.2026
 */

-- Часть 1. Исследовательский анализ данных
-- Задача 1. Исследование доли платящих игроков

-- 1.1. Доля платящих пользователей по всем данным:
SELECT
    COUNT(*) AS total_users,
    SUM(u.payer)::int AS paying_players,
    ROUND(AVG(u.payer::numeric), 3) AS proportion_paying_players
FROM fantasy.users u;

-- 1.2. Доля платящих пользователей в разрезе расы персонажа:
SELECT
    r.race,
    SUM(u.payer)::int AS paying_players,
    COUNT(*) AS total_players,
    ROUND(AVG(u.payer::numeric), 3) AS pay_proportion
FROM fantasy.users u
JOIN fantasy.race r ON r.race_id = u.race_id
GROUP BY r.race
ORDER BY pay_proportion DESC;

-- Задача 2. Исследование внутриигровых покупок

-- 2.1. Статистические показатели по полю amount:
SELECT
    COUNT(*) AS rows_in_events,
    COUNT(e.amount) AS total_count,
    SUM(e.amount) AS total_sum,
    MIN(e.amount) AS min_amount,
    MAX(e.amount) AS max_amount,
    ROUND(AVG(e.amount)::numeric, 2) AS avg_amount,
    PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY e.amount) AS median_amount,
    ROUND(STDDEV_SAMP(e.amount)::numeric, 2) AS standard_deviation
FROM fantasy.events e
WHERE e.amount IS NOT NULL;

-- 2.2. Аномальные нулевые покупки:
SELECT
    COUNT(*) FILTER (WHERE e.amount = 0) AS total_zero_purchase,
    COUNT(*) FILTER (WHERE e.amount IS NOT NULL) AS total_purchase,
    ROUND(
        (COUNT(*) FILTER (WHERE e.amount = 0))::numeric
        / NULLIF(COUNT(*) FILTER (WHERE e.amount IS NOT NULL), 0),
        6
    ) AS zero_purchase_proportion
FROM fantasy.events e;

-- 2.3. Популярные эпические предметы:
WITH item_stats AS (
    SELECT
        i.game_items,
        COUNT(*) AS total_items_purchase,
        COUNT(DISTINCT e.id) AS total_buyers
    FROM fantasy.events e
    JOIN fantasy.items i ON i.item_code = e.item_code
    WHERE e.amount > 0
    GROUP BY i.game_items
),
totals AS (
    SELECT
        SUM(total_items_purchase) AS sum_items
    FROM item_stats
),
buyers_total AS (
    SELECT
        COUNT(DISTINCT e.id)::numeric AS unique_buyers
    FROM fantasy.events e
    WHERE e.amount > 0
)
SELECT
    s.game_items,
    s.total_items_purchase,
    ROUND(s.total_items_purchase::numeric / NULLIF(t.sum_items, 0), 4) AS item_proportion,
    ROUND(s.total_buyers::numeric / NULLIF(b.unique_buyers, 0), 3) AS buyers_proportion
FROM item_stats s
CROSS JOIN totals t
CROSS JOIN buyers_total b
ORDER BY s.total_items_purchase DESC;

-- Часть 2. Решение ad hoc-задачи
-- Задача: Зависимость активности игроков от расы персонажа:

WITH race_agg AS (
    SELECT
        r.race,
        COUNT(DISTINCT u.id) AS total_players,
        SUM(u.payer)::int AS paying_players,
        COUNT(DISTINCT CASE WHEN e.amount > 0 THEN u.id END) AS buyers,
        COUNT(*) FILTER (WHERE e.amount > 0) AS purchases,
        SUM(e.amount) FILTER (WHERE e.amount > 0) AS total_costs
    FROM fantasy.users u
    JOIN fantasy.race r
      ON r.race_id = u.race_id
    LEFT JOIN fantasy.events e
      ON e.id = u.id
    GROUP BY r.race
)
SELECT
    race,
    total_players,
    buyers,
    ROUND(buyers::numeric / NULLIF(total_players, 0), 3) AS share_of_all,
    ROUND(paying_players::numeric / NULLIF(buyers, 0), 3) AS share_of_payers,
    ROUND(purchases::numeric / NULLIF(buyers, 0), 3) AS avg_of_purchases,
    ROUND(total_costs::numeric / NULLIF(purchases, 0), 3) AS avg_cost_of_one_purchase,
    ROUND(total_costs::numeric / NULLIF(buyers, 0), 3) AS avg_cost_of_purchases_person
FROM race_agg
ORDER BY paying_players DESC;
