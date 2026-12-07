-- =====================================================================
-- Условная логика, подзапросы, обобщённые табличные выражения (CTE)
-- и работа с JSONB в PostgreSQL
-- БД: магазин «Охотник и Рыбак»
-- =====================================================================


-- =====================================================
-- Обзор таблиц, с которыми работает модуль
-- =====================================================

-- Таблица category (Категории товаров)
SELECT * FROM category ORDER BY id;

-- Таблица manufacturer (Производители)
SELECT * FROM manufacturer ORDER BY id;

-- Таблица product (Товары)
SELECT * FROM product ORDER BY id;

-- Таблица store (Магазины)
SELECT * FROM store ORDER BY id;

-- Таблица stock (Остатки на складах)
SELECT * FROM stock ORDER BY id;

-- Таблица client (Клиенты)
SELECT * FROM client ORDER BY id;

-- Таблица client_license (Лицензии клиентов)
SELECT * FROM client_license ORDER BY id;

-- Таблица sale (Продажи)
SELECT * FROM sale ORDER BY id;

-- Таблица sale_item (Позиции продаж)
SELECT * FROM sale_item ORDER BY id;



-- =====================================================
-- Раздел 1. Использование оператора CASE
-- =====================================================

-- Запрос 1.1. Категоризация товаров по цене
-- Для каждого товара выводим название, цену и ценовую категорию
SELECT
    name, retail_price,
    CASE
        WHEN retail_price > 30000 THEN 'Дорогой'
        WHEN retail_price BETWEEN 5000 AND 30000 THEN 'Средняя цена'
        WHEN retail_price < 5000 AND retail_price > 0 THEN 'Дешёвый'
        ELSE 'Цена не указана'
    END AS price_category
FROM
    product;

-- Запрос 1.2. Условная агрегация: количество дешёвых и дорогих товаров в каждой категории
-- Для каждой категории считаем, сколько в ней товаров дешевле 5000 руб.
-- и сколько товаров от 5000 руб. и дороже
SELECT
    c.name AS category_name,
    COUNT(CASE WHEN p.retail_price < 5000 THEN 1 ELSE NULL END) AS cheap_products,
    COUNT(CASE WHEN p.retail_price >= 5000 THEN 1 ELSE NULL END) AS expensive_products
FROM
    category AS c
JOIN
    product AS p ON c.id = p.category_id
GROUP BY
    c.name;



-- =====================================================
-- Раздел 2. Использование подзапросов
-- =====================================================

-- Запрос 2.1. Скалярный подзапрос: товары, цена которых выше средней
SELECT
    name, retail_price
FROM
    product
WHERE
    retail_price > (SELECT AVG(retail_price) FROM product);

-- Запрос 2.2. Многострочный подзапрос с IN: клиенты, совершившие покупки в январе 2025 года
SELECT
    full_name, phone
FROM
    client
WHERE
    id IN (
        SELECT client_id
        FROM sale
        WHERE sale_date >= '2025-01-01' AND sale_date < '2025-02-01'
    );

-- Запрос 2.3. Коррелированный подзапрос с EXISTS: клиенты, у которых есть лицензия, выданная в Москве
SELECT
    c.full_name
FROM
    client AS c
WHERE
    EXISTS (
        SELECT 1
        FROM client_license AS cl
        WHERE cl.client_id = c.id
          AND cl.issue_region = 'Москва'
    );

-- Запрос 2.4. Решение задачи 2.3 с помощью JOIN
SELECT DISTINCT
    c.full_name
FROM
    client AS c
JOIN
    client_license AS cl ON c.id = cl.client_id
WHERE
    cl.issue_region = 'Москва';



-- =====================================================
-- Раздел 3. Использование обобщённых табличных выражений (CTE)
-- =====================================================

-- Запрос 3.1. Решение задачи 2.3 через CTE
WITH moscow_clients AS (
    SELECT DISTINCT client_id
    FROM client_license
    WHERE issue_region = 'Москва'
)
SELECT
    c.full_name
FROM
    client AS c
JOIN
    moscow_clients AS mc ON c.id = mc.client_id;

-- Подготовка к запросу 3.2. Добавление иерархии в таблицу category
-- Добавляем в category столбец parent_id, который ссылается на эту же таблицу
ALTER TABLE category ADD COLUMN parent_id INT REFERENCES category(id) ON DELETE CASCADE;

-- Добавляем подкатегории (parent_id = id родительской категории)
INSERT INTO category (name, discription, parent_id) VALUES
('Гладкоствольное оружие', 'Ружья',                (SELECT id FROM category WHERE name = 'Оружие')),
('Нарезное оружие',        'Карабины и винтовки',  (SELECT id FROM category WHERE name = 'Оружие')),
('Патроны для ружей',      'Патроны 12, 16 калибра', (SELECT id FROM category WHERE name = 'Патроны')),
('Зимняя одежда',          'Куртки и костюмы',     (SELECT id FROM category WHERE name = 'Одежда')),
('Прицелы',                'Оптические прицелы',   (SELECT id FROM category WHERE name = 'Оптика')),
('Бинокли',                'Бинокли и дальномеры', (SELECT id FROM category WHERE name = 'Оптика'));

INSERT INTO category (name, discription, parent_id) VALUES
('Полуавтоматические ружья', 'Самозарядные ружья', (SELECT id FROM category WHERE name = 'Гладкоствольное оружие')),
('Двуствольные ружья',       'Вертикалки',          (SELECT id FROM category WHERE name = 'Гладкоствольное оружие'));

SELECT id, name, parent_id FROM category;

-- Запрос 3.2. Рекурсивное CTE: вывод всей иерархии категорий с уровнем вложенности
WITH RECURSIVE category_tree AS (
    -- 1. Якорный запрос: корневые категории (у них нет родителя)
    SELECT id, name, parent_id, 0 AS level, name::TEXT AS path
    FROM category
    WHERE parent_id IS NULL

    UNION ALL

    -- 2. Рекурсивный запрос: присоединяем дочерние категории, уровень + 1
    SELECT c.id, c.name, c.parent_id, ct.level + 1, ct.path || ' / ' || c.name
    FROM category AS c
    JOIN category_tree AS ct ON c.parent_id = ct.id
)
SELECT
    LPAD('', level * 4, ' ') || name AS hierarchy,
    level
FROM category_tree
ORDER BY path;



-- =====================================================
-- Раздел 4. Встроенные функции при работе с данными
-- =====================================================

-- Запрос 4.1. Строковые функции и функции даты
SELECT
    -- CONCAT: форматирование ФИО клиента в одну строку
    CONCAT((full_name).last_name, ' ', (full_name).first_name) AS client_name,
    -- UPPER: фамилия заглавными буквами для печати в документах на оружие
    UPPER((full_name).last_name) AS last_name_upper,
    -- AGE + EXTRACT: возраст клиента на текущий день (оружие продаётся с 18 лет)
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, birth_date)) AS age
FROM
    client;

-- Запрос 4.2. Математические функции
SELECT
    id, amount,
    -- ROUND: сумма НДС 20 %, входящая в стоимость позиции, с округлением до копеек
    ROUND(amount * 20 / 120, 2) AS vat,
    -- CEIL: бонусные баллы — 1 балл за каждую начатую 1000 руб.
    CEIL(amount / 1000) AS bonus_points
FROM
    sale_item;



-- =====================================================
-- Раздел 5. Работа с неструктурированными данными (JSONB)
-- =====================================================

-- Подготовка. Создание и наполнение таблицы логов user_logs
CREATE TABLE user_logs (
    log_id SERIAL PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    user_id INT REFERENCES client(id),
    event_data JSONB
);

INSERT INTO user_logs (created_at, user_id, event_data) VALUES
('2025-01-09 19:12', 1, '{"event": "login", "browser": "Chrome", "os": "Windows", "success": true}'),
('2025-01-09 19:20', 1, '{"event": "add_to_cart", "browser": "Chrome", "os": "Windows", "details": {"article": "MP153-001", "quantity": 1}}'),
('2025-01-11 08:05', 2, '{"event": "login", "browser": "Safari", "os": "iOS", "success": false}'),
('2025-01-11 08:07', 2, '{"event": "login", "browser": "Safari", "os": "iOS", "success": true}'),
('2025-01-11 08:15', 2, '{"event": "add_to_cart", "browser": "Safari", "os": "iOS", "details": {"article": "S100-002", "quantity": 1}}'),
('2025-02-03 21:40', 3, '{"event": "login", "browser": "Firefox", "os": "Linux", "success": true}'),
('2025-02-03 21:52', 3, '{"event": "add_to_cart", "browser": "Firefox", "os": "Linux", "details": {"article": "JACKET-004", "quantity": 1}}'),
('2025-02-15 10:10', 1, '{"event": "add_to_cart", "browser": "Edge", "os": "Windows", "details": {"article": "AMMO12-003", "quantity": 4}}');

SELECT * FROM user_logs;

-- Запрос 5.1. Извлечение и фильтрация: клиенты, которые добавляли товары в корзину
-- В CTE оператором @> находим события add_to_cart, оператором ->> достаём артикул товара
WITH cart_events AS (
    SELECT user_id, event_data -> 'details' ->> 'article' AS article
    FROM user_logs
    WHERE event_data @> '{"event": "add_to_cart"}'
)
SELECT
    c.full_name, ce.article
FROM
    cart_events AS ce
JOIN
    client AS c ON c.id = ce.user_id;

-- Запрос 5.2. Модификация: добавление поля "source": "web" во все записи
UPDATE user_logs
SET event_data = event_data || '{"source": "web"}'::jsonb;

SELECT event_data FROM user_logs;

-- Запрос 5.3. Точечное изменение: меняем количество товара в последней записи с 4 на 10
UPDATE user_logs
SET event_data = jsonb_set(
    event_data,            -- 1. Исходный объект
    '{details, quantity}', -- 2. Путь к полю: из details берём quantity
    '10'::jsonb            -- 3. Новое значение
)
WHERE log_id = 8;

SELECT log_id, event_data FROM user_logs WHERE log_id = 8;
