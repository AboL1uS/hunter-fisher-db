-- =====================================================================
-- Объекты базы данных: пользовательские функции, хранимые процедуры и транзакции
-- БД: магазин «Охотник и Рыбак»
-- =====================================================================


-- =====================================================
-- Обзор таблиц, с которыми работает модуль
-- =====================================================

-- Таблица manufacturer (Производители)
SELECT * FROM manufacturer ORDER BY id;

-- Таблица product (Товары)
SELECT * FROM product ORDER BY id;

-- Таблица stock (Остатки на складах)
SELECT * FROM stock ORDER BY id;

-- Таблица client (Клиенты)
SELECT * FROM client ORDER BY id;

-- Таблица sale (Продажи)
SELECT * FROM sale ORDER BY id;

-- Таблица sale_item (Позиции продаж)
SELECT * FROM sale_item ORDER BY id;



-- =====================================================
-- Раздел 1. Пользовательские функции
-- =====================================================

-- Запрос 1.1. Скалярная функция: общая выручка по производителю
-- Принимает id производителя и возвращает одно число: сумму всех продаж его товаров.
-- Если производителя нет в базе, функция прерывается с ошибкой.
CREATE OR REPLACE FUNCTION get_manufacturer_revenue(p_manufacturer_id INT)
RETURNS DECIMAL(12, 2) AS $$
DECLARE
    total_revenue DECIMAL(12, 2);
BEGIN
    IF NOT EXISTS (SELECT 1 FROM manufacturer WHERE id = p_manufacturer_id) THEN
        RAISE EXCEPTION 'Производитель с ID % не найден.', p_manufacturer_id;
    END IF;

    -- sale_item -> stock -> product: сумма позиций продаж товаров этого производителя
    SELECT COALESCE(SUM(si.amount), 0.00)
    INTO total_revenue
    FROM sale_item AS si
    JOIN stock   AS st ON st.id = si.stock_id
    JOIN product AS p  ON p.id  = st.product_id
    WHERE p.manufacturer_id = p_manufacturer_id;

    RETURN total_revenue;
END;
$$ LANGUAGE plpgsql;

-- Запрос 1.2. Вызов скалярной функции: выручка каждого производителя
SELECT name, get_manufacturer_revenue(id) AS revenue
FROM manufacturer
ORDER BY revenue DESC;

-- Запрос 1.3. Функция с OUT-параметрами: название, остаток и цена товара по его id
CREATE OR REPLACE FUNCTION get_product_info(
    p_product_id INT,
    OUT p_name  VARCHAR,
    OUT p_stock INT,
    OUT p_price DECIMAL(12, 2)
)
LANGUAGE plpgsql AS $$
BEGIN
    -- Остаток считаем как сумму по всем магазинам
    SELECT p.name, COALESCE(SUM(st.quantity), 0), p.retail_price
    INTO p_name, p_stock, p_price
    FROM product AS p
    LEFT JOIN stock AS st ON st.product_id = p.id
    WHERE p.id = p_product_id
    GROUP BY p.id;

    -- FOUND = false, если SELECT INTO не нашёл строку
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товар с ID % не найден.', p_product_id;
    END IF;
END;
$$;

SELECT * FROM get_product_info(55);

-- Запрос 1.4. Табличная функция (RETURNS TABLE): все товары производителя с ценами
CREATE OR REPLACE FUNCTION get_products_by_manufacturer(p_manufacturer_id INT)
RETURNS TABLE (
    product_id    INT,
    product_name  VARCHAR,
    current_price DECIMAL(12, 2)
)
LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT p.id::INT, p.name::VARCHAR, p.retail_price::DECIMAL(12, 2)
    FROM product AS p
    WHERE p.manufacturer_id = p_manufacturer_id
    ORDER BY p.retail_price DESC;
END;
$$;

SELECT * FROM get_products_by_manufacturer(13);



-- =====================================================
-- Раздел 2. Хранимая процедура с управлением транзакциями
-- =====================================================

-- Запрос 2.1. Процедура продажи товара со склада
-- Проверяет наличие партии и достаточный остаток, блокирует строку склада (FOR UPDATE),
-- списывает товар, создаёт чек (sale) и позицию чека (sale_item).
-- При успехе вызывает COMMIT, при нарушении бизнес-правил — ROLLBACK и возвращает сообщение.
CREATE OR REPLACE PROCEDURE process_product_sale(
    p_stock_id  INT,           -- ID партии товара на складе
    p_client_id INT,           -- ID покупателя
    p_quantity  INT,           -- продаваемое количество
    OUT p_success BOOLEAN,     -- флаг успеха
    OUT p_message TEXT         -- сообщение о результате
)
LANGUAGE plpgsql AS $$
DECLARE
    current_stock INT;
    current_price DECIMAL(12, 2);
    v_store_id    INT;
    new_sale_id   INT;
BEGIN
    -- FOR UPDATE блокирует строку склада, чтобы два кассира не продали один товар дважды
    SELECT quantity, retail_price, store_id
    INTO current_stock, current_price, v_store_id
    FROM stock WHERE id = p_stock_id
    FOR UPDATE;

    IF NOT FOUND THEN
        p_success := FALSE;
        p_message := 'Ошибка: партия товара с ID ' || p_stock_id || ' не найдена.';
        ROLLBACK;
        RETURN;
    END IF;

    IF current_stock < p_quantity THEN
        p_success := FALSE;
        p_message := 'Ошибка: недостаточно товара. В наличии: ' || current_stock
                     || ', запрошено: ' || p_quantity;
        ROLLBACK;
        RETURN;
    END IF;

    -- 1) списываем товар со склада
    UPDATE stock SET quantity = quantity - p_quantity WHERE id = p_stock_id;

    -- 2) создаём чек (сотрудник 1, оплата картой)
    INSERT INTO sale (receipt_number, payment_type_id, sale_date, discount_percent, store_id, employee_id, client_id)
    VALUES ('P5-' || TO_CHAR(clock_timestamp(), 'HH24MISSMS'), 2, NOW(), 0, v_store_id, 1, p_client_id)
    RETURNING id INTO new_sale_id;

    -- 3) добавляем позицию чека
    INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount)
    VALUES (p_stock_id, new_sale_id, p_quantity, current_price, current_price * p_quantity);

    COMMIT;
    p_success := TRUE;
    p_message := 'Продажа оформлена (чек ' || new_sale_id || '). Остаток: ' || (current_stock - p_quantity);
END;
$$;

-- Запрос 2.2. Остаток партии до продажи
SELECT st.id, p.name, st.quantity
FROM stock AS st JOIN product AS p ON p.id = st.product_id
WHERE st.id = 46;

-- Запрос 2.3. Успешный вызов процедуры: продаём 5 шт.
CALL process_product_sale(46, 1, 5, NULL, NULL);

-- Запрос 2.4. Неудачный вызов: запрашиваем больше, чем есть на складе
CALL process_product_sale(46, 1, 100, NULL, NULL);



-- =====================================================
-- Раздел 3. Атомарная транзакция (COMMIT)
-- =====================================================

-- Запрос 3.1. Состояние «ДО»: остаток партии 46 и количество позиций в чеке 35
SELECT (SELECT quantity FROM stock WHERE id = 46)           AS stock_quantity,
       (SELECT COUNT(*) FROM sale_item WHERE sale_id = 35)  AS items_in_sale;

-- Запрос 3.2. Бизнес-операция: докладываем 2 шт. товара в существующий чек
-- Обе операции (списание со склада и новая позиция чека) выполняются вместе или не выполняются совсем
BEGIN;
    UPDATE stock SET quantity = quantity - 2 WHERE id = 46;
    INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount)
    VALUES (46, 35, 2, 890.00, 890.00 * 2);
COMMIT;

-- Запрос 3.3. Состояние «ПОСЛЕ»: остаток уменьшился на 2, в чеке появилась новая позиция
SELECT (SELECT quantity FROM stock WHERE id = 46)           AS stock_quantity,
       (SELECT COUNT(*) FROM sale_item WHERE sale_id = 35)  AS items_in_sale;



-- =====================================================
-- Раздел 4. Откат транзакции (ROLLBACK)
-- =====================================================

-- Запрос 4.1. Транзакция с ошибкой: позиция чека с уже существующим id = 1
-- UPDATE выполняется, INSERT нарушает первичный ключ, транзакция переходит в состояние aborted
BEGIN;
    UPDATE stock SET quantity = quantity - 2 WHERE id = 46;
    INSERT INTO sale_item (id, stock_id, sale_id, quantity, base_price, amount)
    VALUES (1, 46, 35, 2, 890.00, 890.00 * 2);
COMMIT;

-- Запрос 4.2. Попытка прочитать данные без ROLLBACK: ошибка «current transaction is aborted»
SELECT quantity FROM stock WHERE id = 46;

-- Запрос 4.3. Явный откат транзакции
ROLLBACK;

-- Запрос 4.4. Проверка после ROLLBACK: остаток не изменился, лишней позиции нет
SELECT (SELECT quantity FROM stock WHERE id = 46)           AS stock_quantity,
       (SELECT COUNT(*) FROM sale_item WHERE sale_id = 35)  AS items_in_sale;



-- =====================================================
-- Раздел 5. Аномалии параллельного доступа
-- (Скрипт А выполняется в первом окне, Скрипт Б — во втором, пока А «спит»)
-- =====================================================

-- 5.1. «Грязное чтение» (READ COMMITTED)
-- Запрос 5.1 (Скрипт А): меняем остаток, ждём 10 секунд и откатываем
BEGIN;
UPDATE stock SET quantity = 9999 WHERE id = 46;
SELECT pg_sleep(10);
ROLLBACK;

-- Запрос 5.1 (Скрипт Б): читаем остаток, пока А не завершился -> видим старое значение, а не 9999
SELECT id, quantity FROM stock WHERE id = 46;

-- 5.2. «Неповторяемое чтение» (READ COMMITTED)
-- Запрос 5.2 (Скрипт А): дважды читаем цену товара в одной транзакции
BEGIN;
SELECT retail_price FROM product WHERE id = 55;
SELECT pg_sleep(10);
SELECT retail_price FROM product WHERE id = 55;
COMMIT;

-- Запрос 5.2 (Скрипт Б): меняем цену, пока А «спит»
UPDATE product SET retail_price = 99999.00 WHERE id = 55;

-- 5.3. Устранение неповторяемого чтения: REPEATABLE READ
-- Запрос 5.3 (подготовка): возвращаем исходную цену
UPDATE product SET retail_price = 890.00 WHERE id = 55;

-- Запрос 5.3 (Скрипт А): работает со снимком данных на начало транзакции
BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT retail_price FROM product WHERE id = 55;
SELECT pg_sleep(10);
SELECT retail_price FROM product WHERE id = 55;
COMMIT;

-- Запрос 5.3 (Скрипт Б): без изменений
UPDATE product SET retail_price = 99999.00 WHERE id = 55;

-- Запрос 5.3 (после): возвращаем исходную цену
UPDATE product SET retail_price = 890.00 WHERE id = 55;

-- 5.4. «Фантомное чтение» (READ COMMITTED)
-- Запрос 5.4 (Скрипт А): дважды считаем количество позиций продаж
BEGIN;
SELECT COUNT(*) FROM sale_item;
SELECT pg_sleep(10);
SELECT COUNT(*) FROM sale_item;
COMMIT;

-- Запрос 5.4 (Скрипт Б): добавляем новую позицию, пока А «спит»
INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount)
VALUES (46, 35, 1, 890.00, 890.00);

-- 5.5. Устранение фантомного чтения: SERIALIZABLE
-- Запрос 5.5 (Скрипт А): SERIALIZABLE
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) FROM sale_item;
SELECT pg_sleep(10);
SELECT COUNT(*) FROM sale_item;
COMMIT;

-- Запрос 5.5 (Скрипт Б): без изменений
INSERT INTO sale_item (stock_id, sale_id, quantity, base_price, amount)
VALUES (46, 35, 1, 890.00, 890.00);
