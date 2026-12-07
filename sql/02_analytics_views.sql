-- =====================================================================
-- Аналитические запросы: оконные функции, сводные таблицы, представления
-- БД: магазин «Охотник и Рыбак»
-- =====================================================================


-- =====================================================
-- Подготовка базы данных
-- =====================================================

-- Подготовка 1. Расширение ассортимента: у каждого из 5 производителей не менее 5 товаров
-- Для ранжирования нужно отношение «один-ко-многим» manufacturer -> product,
-- где у каждого производителя 5–10 товаров. Добавляем 25 новых товаров.
INSERT INTO product (name, article, category_id, manufacturer_id, unit_id, purchase_price, retail_price, requires_license)
SELECT v.name, v.article,
       (SELECT id FROM category WHERE name = v.category),
       (SELECT id FROM manufacturer WHERE name = v.manufacturer),
       (SELECT id FROM unit WHERE name = 'Штука'),
       v.purchase_price, v.retail_price, v.requires_license
FROM (VALUES
    ('Ружьё МР-27М',                    'MP27-007',  'Оружие',     'Байкал',     30000,  39000, true),
    ('Пневматическая винтовка МР-512',  'MP512-008', 'Оружие',     'Байкал',      5000,   7500, false),
    ('Патроны 16 калибр (25 шт)',       'AMMO16-009','Патроны',    'Байкал',       380,    550, false),
    ('Набор для чистки 12 кал.',        'CLEAN-010', 'Аксессуары', 'Байкал',       600,    950, false),
    ('Чехол для ружья 125 см',          'CASE-011',  'Аксессуары', 'Байкал',      1800,   2900, false),
    ('Карабин Sauer 404',               'S404-012',  'Оружие',     'Sauer',     180000, 235000, true),
    ('Прицел Sauer 3-12x50',            'SSCOPE-013','Оптика',     'Sauer',      35000,  48000, false),
    ('Ремень оружейный Sauer',          'SBELT-014', 'Аксессуары', 'Sauer',       2500,   3900, false),
    ('Патроны .308 Win Sauer (20 шт)',  'S308-015',  'Патроны',    'Sauer',       2400,   3400, false),
    ('Куртка Sauer Hunting Pro',        'SJACK-016', 'Одежда',     'Sauer',      14000,  21000, false),
    ('Ружьё Beretta A400 Xtreme',       'BA400-017', 'Оружие',     'Beretta',   120000, 159000, true),
    ('Ружьё Beretta 686 Silver Pigeon', 'B686-018',  'Оружие',     'Beretta',   170000, 219000, true),
    ('Жилет охотничий Beretta',         'BVEST-019', 'Одежда',     'Beretta',     5200,   7900, false),
    ('Кепка Beretta Tech',              'BCAP-020',  'Одежда',     'Beretta',     1200,   1900, false),
    ('Патроны Beretta 12/70 (25 шт)',   'BAMMO-021', 'Патроны',    'Beretta',      600,    890, false),
    ('Карабин Remington 700',           'R700-022',  'Оружие',     'Remington',  85000, 112000, true),
    ('Патроны Remington .223 (20 шт)',  'RAMMO-023', 'Патроны',    'Remington',   1500,   2200, false),
    ('Брюки охотничьи Remington',       'RPANTS-024','Одежда',     'Remington',   3500,   5600, false),
    ('Рубашка Remington Hunting',       'RSHIRT-025','Одежда',     'Remington',   1800,   2900, false),
    ('Масло оружейное Remington',       'ROIL-026',  'Аксессуары', 'Remington',    450,    750, false),
    ('Карабин CZ 557',                  'CZ557-027', 'Оружие',     'CZ',         70000,  92000, true),
    ('Пневматический пистолет CZ 75D',  'CZ75-028',  'Оружие',     'CZ',          9000,  13500, false),
    ('Прицел коллиматорный CZ',         'CZRED-029', 'Оптика',     'CZ',          7000,  10500, false),
    ('Дальномер лазерный CZ 800м',      'CZRNG-030', 'Оптика',     'CZ',         11000,  16500, false),
    ('Патроны CZ .22 LR (50 шт)',       'CZAMMO-031','Патроны',    'CZ',           900,   1300, false)
) AS v(name, article, category, manufacturer, purchase_price, retail_price, requires_license);

-- Остатки по новым товарам: оружие — поштучно с серийным номером, остальное — партиями
INSERT INTO stock (store_id, product_id, serial_number, batch_number, expiration_date, purchase_price, retail_price, quantity)
SELECT CASE WHEN p.id % 2 = 0 THEN 1 ELSE 2 END,
       p.id,
       CASE WHEN p.requires_license THEN 'SN-' || LPAD(p.id::text, 4, '0') END,
       'B2025-' || LPAD(p.id::text, 2, '0'),
       NULL,
       p.purchase_price, p.retail_price,
       CASE WHEN p.requires_license THEN 3 ELSE 20 END
FROM product AS p
WHERE p.article IN ('MP27-007','MP512-008','AMMO16-009','CLEAN-010','CASE-011','S404-012','SSCOPE-013',
                    'SBELT-014','S308-015','SJACK-016','BA400-017','B686-018','BVEST-019','BCAP-020',
                    'BAMMO-021','R700-022','RAMMO-023','RPANTS-024','RSHIRT-025','ROIL-026','CZ557-027',
                    'CZ75-028','CZRED-029','CZRNG-030','CZAMMO-031');

SELECT m.name AS manufacturer, COUNT(p.id) AS products_count
FROM manufacturer AS m
JOIN product AS p ON p.manufacturer_id = m.id
GROUP BY m.name
ORDER BY m.name;

-- Подготовка 2. Новые клиенты и продажи за 2025 год (разные месяцы и кварталы)
-- Для оконных функций по времени и сводной таблицы нужно 10–15+ продаж в разных периодах.
INSERT INTO client (phone, email, birth_date, passport_series, passport_number, full_name) VALUES
('+7-916-444-44-44', 'client4@mail.ru', '1995-02-14', '4513', '456789', ROW('Морозов','Алексей','Павлович')::full_name_t),
('+7-916-555-55-55', 'client5@mail.ru', '1982-09-30', '4514', '567890', ROW('Лебедева','Ольга','Сергеевна')::full_name_t),
('+7-916-666-66-66', 'client6@mail.ru', '1970-12-01', '4515', '678901', ROW('Новиков','Сергей','Иванович')::full_name_t);

INSERT INTO sale (receipt_number, payment_type_id, sale_date, discount_percent, store_id, employee_id, client_license_id, client_id)
SELECT v.receipt, v.payment_type_id, v.sale_date::timestamptz, v.discount, v.store_id, v.employee_id, v.license_id,
       (SELECT id FROM client WHERE phone = v.phone)
FROM (VALUES
    ('R-0004', 2, '2025-03-14 12:10:00+03', 0,  1, 1, NULL::int, '+7-916-444-44-44'),
    ('R-0005', 1, '2025-03-28 17:25:00+03', 5,  2, 2, NULL,      '+7-916-555-55-55'),
    ('R-0006', 2, '2025-04-09 10:40:00+03', 0,  1, 1, 2,         '+7-916-222-22-22'),
    ('R-0007', 3, '2025-05-17 15:05:00+03', 10, 2, 2, NULL,      '+7-916-666-66-66'),
    ('R-0008', 2, '2025-06-03 13:30:00+03', 0,  1, 1, 1,         '+7-916-111-11-11'),
    ('R-0009', 1, '2025-06-21 18:50:00+03', 0,  2, 2, NULL,      '+7-916-333-33-33'),
    ('R-0010', 2, '2025-07-12 11:15:00+03', 5,  1, 1, NULL,      '+7-916-444-44-44'),
    ('R-0011', 2, '2025-08-08 16:00:00+03', 0,  1, 2, 2,         '+7-916-222-22-22'),
    ('R-0012', 1, '2025-08-30 12:45:00+03', 0,  2, 1, NULL,      '+7-916-555-55-55'),
    ('R-0013', 2, '2025-09-15 14:20:00+03', 0,  1, 1, 1,         '+7-916-111-11-11'),
    ('R-0014', 3, '2025-10-04 10:05:00+03', 7,  2, 2, NULL,      '+7-916-666-66-66'),
    ('R-0015', 2, '2025-10-25 19:10:00+03', 0,  1, 1, NULL,      '+7-916-333-33-33'),
    ('R-0016', 1, '2025-11-13 11:35:00+03', 0,  2, 2, NULL,      '+7-916-444-44-44'),
    ('R-0017', 2, '2025-12-06 15:55:00+03', 10, 1, 1, 2,         '+7-916-222-22-22'),
    ('R-0018', 2, '2025-12-20 13:00:00+03', 0,  2, 2, NULL,      '+7-916-555-55-55')
) AS v(receipt, payment_type_id, sale_date, discount, store_id, employee_id, license_id, phone);

-- Позиции продаж: сумма позиции = цена * количество с учётом скидки чека
INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount, size)
SELECT st.id, s.id, v.qty, st.retail_price,
       ROUND(st.retail_price * v.qty * (100 - s.discount_percent) / 100, 2), NULL
FROM (VALUES
    ('R-0004', 'MP27-007', 1),  ('R-0004', 'AMMO16-009', 4),
    ('R-0005', 'BVEST-019', 1), ('R-0005', 'BCAP-020', 2),
    ('R-0006', 'S404-012', 1),  ('R-0006', 'SSCOPE-013', 1),
    ('R-0007', 'RPANTS-024', 1),('R-0007', 'RSHIRT-025', 2), ('R-0007', 'ROIL-026', 3),
    ('R-0008', 'BA400-017', 1), ('R-0008', 'BAMMO-021', 10),
    ('R-0009', 'CZ75-028', 1),  ('R-0009', 'CZRED-029', 1),
    ('R-0010', 'CZRNG-030', 1), ('R-0010', 'SBELT-014', 1),
    ('R-0011', 'R700-022', 1),  ('R-0011', 'RAMMO-023', 5),
    ('R-0012', 'SJACK-016', 1), ('R-0012', 'CLEAN-010', 2),
    ('R-0013', 'B686-018', 1),  ('R-0013', 'CASE-011', 1),
    ('R-0014', 'MP512-008', 1), ('R-0014', 'CZAMMO-031', 3),
    ('R-0015', 'CZ557-027', 1), ('R-0015', 'S308-015', 3),
    ('R-0016', 'BVEST-019', 1), ('R-0016', 'RPANTS-024', 1),
    ('R-0017', 'MP27-007', 1),  ('R-0017', 'AMMO16-009', 10),
    ('R-0018', 'SJACK-016', 1), ('R-0018', 'BCAP-020', 1)
) AS v(receipt, article, qty)
JOIN sale    AS s  ON s.receipt_number = v.receipt
JOIN product AS p  ON p.article = v.article
JOIN stock   AS st ON st.product_id = p.id;

SELECT s.receipt_number, s.sale_date::date, COUNT(si.id) AS items, SUM(si.amount) AS total
FROM sale AS s
JOIN sale_item AS si ON si.sale_id = s.id
GROUP BY s.id
ORDER BY s.sale_date;



-- =====================================================
-- Раздел 1. Использование ранжирующих функций
-- =====================================================

-- Запрос 1. Три самых дорогих товара у каждого производителя
-- Внутри CTE ранжируем товары по убыванию цены отдельно для каждого производителя
-- (PARTITION BY). DENSE_RANK даёт одинаковым ценам одинаковый ранг без пропусков.
-- Во внешнем запросе оставляем только ранги 1–3.
WITH ranked_products AS (
    SELECT
        p.manufacturer_id,
        m.name AS manufacturer_name,
        p.id AS product_id,
        p.name AS product_name,
        p.retail_price,
        DENSE_RANK() OVER (
            PARTITION BY p.manufacturer_id
            ORDER BY p.retail_price DESC
        ) AS price_rank
    FROM
        product AS p
    JOIN
        manufacturer AS m ON p.manufacturer_id = m.id
)
SELECT *
FROM ranked_products
WHERE price_rank <= 3
ORDER BY manufacturer_name, price_rank;



-- =====================================================
-- Раздел 2. Использование агрегатных оконных функций
-- =====================================================

-- Запрос 2. Выручка магазинов по месяцам с нарастающим итогом
-- Сначала в CTE считаем выручку каждого магазина за каждый месяц.
-- Затем SUM() OVER складывает суммы с первого месяца до текущего (кумулятивная сумма),
-- PARTITION BY — отдельно для каждого магазина, ORDER BY — в порядке месяцев.
WITH monthly_sales AS (
    SELECT
        st.name AS store_name,
        DATE_TRUNC('month', s.sale_date)::DATE AS sale_month,
        SUM(si.amount) AS monthly_amount
    FROM
        sale AS s
    JOIN sale_item AS si ON si.sale_id = s.id
    JOIN store AS st ON st.id = s.store_id
    GROUP BY
        st.name, sale_month
)
SELECT
    store_name,
    sale_month,
    monthly_amount,
    SUM(monthly_amount) OVER (
        PARTITION BY store_name
        ORDER BY sale_month
    ) AS running_total
FROM
    monthly_sales
ORDER BY
    store_name, sale_month;



-- =====================================================
-- Раздел 3. Использование функции смещения
-- =====================================================

-- Запрос 3. Выручка за месяц и за предыдущий месяц (LAG)
-- В CTE считаем общую выручку за каждый месяц.
-- LAG(amount) берёт значение из предыдущей строки, т.е. за прошлый месяц.
-- У первого месяца предыдущего нет (NULL), поэтому выводим месяцы начиная со второго.
WITH total_monthly_sales AS (
    SELECT
        DATE_TRUNC('month', s.sale_date)::DATE AS sale_month,
        SUM(si.amount) AS amount
    FROM
        sale AS s
    JOIN sale_item AS si ON si.sale_id = s.id
    GROUP BY
        sale_month
),
with_previous AS (
    SELECT
        sale_month,
        amount AS current_month,
        LAG(amount) OVER (ORDER BY sale_month) AS previous_month
    FROM
        total_monthly_sales
)
SELECT *
FROM with_previous
WHERE previous_month IS NOT NULL
ORDER BY sale_month;



-- =====================================================
-- Раздел 4. Построение сводной таблицы
-- =====================================================

-- Запрос 4.1. Выручка по категориям товаров за каждый квартал 2025 года (SUM + CASE)
-- Строки — категории, столбцы — кварталы. EXTRACT(QUARTER ...) достаёт номер квартала,
-- CASE пропускает в сумму только продажи нужного квартала, остальные дают 0.
SELECT
    c.name AS category_name,
    SUM(CASE WHEN EXTRACT(QUARTER FROM s.sale_date) = 1 THEN si.amount ELSE 0 END) AS "Q1",
    SUM(CASE WHEN EXTRACT(QUARTER FROM s.sale_date) = 2 THEN si.amount ELSE 0 END) AS "Q2",
    SUM(CASE WHEN EXTRACT(QUARTER FROM s.sale_date) = 3 THEN si.amount ELSE 0 END) AS "Q3",
    SUM(CASE WHEN EXTRACT(QUARTER FROM s.sale_date) = 4 THEN si.amount ELSE 0 END) AS "Q4"
FROM
    sale AS s
JOIN sale_item AS si ON si.sale_id = s.id
JOIN stock AS st ON st.id = si.stock_id
JOIN product AS p ON p.id = st.product_id
JOIN category AS c ON c.id = p.category_id
GROUP BY
    c.name
ORDER BY
    c.name;

-- Запрос 4.2. Та же сводная таблица с помощью crosstab (расширение tablefunc)
-- Подключаем расширение tablefunc, в котором есть функция crosstab.
CREATE EXTENSION IF NOT EXISTS tablefunc;

-- 1-й запрос внутри crosstab возвращает данные в «длинном» виде: категория, квартал, сумма.
-- 2-й запрос задаёт список столбцов (кварталы 1–4).
-- В AS ct(...) перечисляем названия и типы столбцов результата.
SELECT *
FROM crosstab(
    'SELECT c.name, EXTRACT(QUARTER FROM s.sale_date), SUM(si.amount)
     FROM sale AS s
     JOIN sale_item AS si ON si.sale_id = s.id
     JOIN stock AS st ON st.id = si.stock_id
     JOIN product AS p ON p.id = st.product_id
     JOIN category AS c ON c.id = p.category_id
     GROUP BY 1, 2
     ORDER BY 1, 2',
    'SELECT generate_series(1, 4)'
) AS ct(category_name VARCHAR, "Q1" NUMERIC, "Q2" NUMERIC, "Q3" NUMERIC, "Q4" NUMERIC);



-- =====================================================
-- Раздел 5. Создание модифицируемого представления
-- =====================================================

-- Запрос 5. Представление с товарами только производителя Beretta
-- Представление построено по одной таблице без JOIN, GROUP BY и агрегатов,
-- поэтому оно модифицируемое.
CREATE OR REPLACE VIEW beretta_products AS
SELECT
    id, name, article, category_id, manufacturer_id, unit_id,
    purchase_price, retail_price, requires_license
FROM
    product
WHERE
    manufacturer_id = (SELECT id FROM manufacturer WHERE name = 'Beretta');

SELECT * FROM beretta_products;



-- =====================================================
-- Раздел 6. Модификация данных через представление
-- =====================================================

-- Запрос 6.1. Добавление записи через представление (INSERT)
INSERT INTO beretta_products (name, article, category_id, manufacturer_id, unit_id,
                              purchase_price, retail_price, requires_license)
VALUES ('Чехол для ружья Beretta', 'BCASE-032',
        (SELECT id FROM category WHERE name = 'Аксессуары'),
        (SELECT id FROM manufacturer WHERE name = 'Beretta'),
        (SELECT id FROM unit WHERE name = 'Штука'),
        4500, 6900, false);

-- Проверяем, что запись появилась в основной таблице product
SELECT * FROM product WHERE article = 'BCASE-032';

-- Запрос 6.2. Удаление записи через представление (DELETE)
DELETE FROM beretta_products
WHERE article = 'BCASE-032';

-- Проверяем, что запись удалена из основной таблицы product
SELECT * FROM product WHERE article = 'BCASE-032';



-- =====================================================
-- Раздел 7. Создание немодифицируемого аналитического представления
-- =====================================================

-- Запрос 7. Аналитическое представление: сводка по производителям
-- Объединяет таблицы manufacturer и product, использует COUNT, AVG и GROUP BY,
-- поэтому изменять данные через него нельзя (только чтение).
CREATE OR REPLACE VIEW manufacturer_summary AS
SELECT
    m.name AS manufacturer_name,
    COUNT(p.id) AS total_products,
    COALESCE(ROUND(AVG(p.retail_price), 2), 0) AS average_price
FROM
    manufacturer AS m
LEFT JOIN
    product AS p ON m.id = p.manufacturer_id
GROUP BY
    m.name;

SELECT * FROM manufacturer_summary;



-- =====================================================
-- Раздел 8. Использование аналитического представления в запросах
-- =====================================================

-- Запрос 8. Производители, у которых средняя цена товаров выше 30 000 руб.
SELECT
    manufacturer_name, average_price, total_products
FROM
    manufacturer_summary
WHERE
    average_price > 30000
ORDER BY
    average_price DESC;



-- =====================================================
-- Раздел 9. Создание и обновление материализованного представления
-- =====================================================

-- Запрос 9.1. Материализованное представление: общая сумма покупок каждого клиента
CREATE MATERIALIZED VIEW total_sales_by_client AS
SELECT
    c.id AS client_id,
    (c.full_name).last_name AS last_name,
    (c.full_name).first_name AS first_name,
    SUM(si.amount) AS total_spent
FROM
    client AS c
JOIN sale AS s ON s.client_id = c.id
JOIN sale_item AS si ON si.sale_id = s.id
GROUP BY
    c.id, c.full_name;

SELECT * FROM total_sales_by_client;

-- Запрос 9.2. Новая покупка клиента Новикова: материализованное представление не изменилось
INSERT INTO sale (receipt_number, payment_type_id, sale_date, store_id, employee_id, client_id)
VALUES ('R-0019', 2, '2025-12-27 12:00:00+03', 1, 1,
        (SELECT id FROM client WHERE phone = '+7-916-666-66-66'));

INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount)
VALUES ((SELECT st.id FROM stock AS st JOIN product AS p ON p.id = st.product_id WHERE p.article = 'SSCOPE-013'),
        (SELECT id FROM sale WHERE receipt_number = 'R-0019'),
        1, 48000, 48000);

SELECT * FROM total_sales_by_client;

-- Запрос 9.3. Обновление материализованного представления
REFRESH MATERIALIZED VIEW total_sales_by_client;

SELECT * FROM total_sales_by_client;
