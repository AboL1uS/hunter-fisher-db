-- =====================================================================
-- Триггеры и курсоры в PostgreSQL
-- БД: магазин «Охотник и Рыбак»
-- =====================================================================


-- =====================================================
-- Подготовка базы данных
-- =====================================================

-- Подготовка 1. Таблица аудита изменений телефона клиента (нужна для триггера 3)
CREATE TABLE IF NOT EXISTS client_audit (
    id          SERIAL PRIMARY KEY,
    client_id   INT,
    full_name   TEXT,
    old_phone   VARCHAR(20),
    new_phone   VARCHAR(20),
    changed_by  TEXT,
    change_date TIMESTAMP DEFAULT NOW()
);

SELECT * FROM client_audit;



-- =====================================================
-- Раздел 1. Триггеры
-- =====================================================

-- ---------- Триггер 1. Сложная валидация (BEFORE INSERT ON sale_item) ----------
-- Бизнес-правило: нельзя продать больше товара, чем есть в партии на складе (stock.quantity).
-- Цена и сумма позиции берутся из склада автоматически, чтобы не продать по старой цене.
-- CHECK этого сделать не может: он не видит данные другой таблицы.

-- Запрос 1.1. Триггерная функция валидации
CREATE OR REPLACE FUNCTION validate_sale_item_insert()
RETURNS TRIGGER AS $$
DECLARE
    stock_quantity INT;
    stock_price    DECIMAL(12, 2);
BEGIN
    SELECT quantity, retail_price
    INTO stock_quantity, stock_price
    FROM stock
    WHERE id = NEW.stock_id
    FOR UPDATE;                     -- защита от «состояния гонки»

    IF stock_quantity < NEW.quantity THEN
        RAISE EXCEPTION 'Недостаточно товара на складе (партия ID %). Доступно: %, требуется: %',
            NEW.stock_id, stock_quantity, NEW.quantity;
    END IF;

    NEW.base_price := stock_price;                   -- актуальная цена
    NEW.amount     := stock_price * NEW.quantity;    -- сумма позиции
    RETURN NEW;                                      -- разрешаем вставку
END;
$$ LANGUAGE plpgsql;

-- Запрос 1.2. Привязка триггера к таблице sale_item
CREATE OR REPLACE TRIGGER trg_validate_sale_item
BEFORE INSERT ON sale_item
FOR EACH ROW
EXECUTE FUNCTION validate_sale_item_insert();

-- Запрос 1.3. Тест 1: пытаемся продать больше, чем есть -> операция прерывается триггером
INSERT INTO sale_item (stock_id, sale_id, quantity)
VALUES (46, 35, 500);

-- Запрос 1.4. Тест 2: продаём 1 шт., цену и сумму не указываем -> триггер подставит их сам
INSERT INTO sale_item (stock_id, sale_id, quantity)
VALUES (46, 35, 1);

SELECT id, stock_id, sale_id, quantity, base_price, amount
FROM sale_item ORDER BY id DESC LIMIT 1;


-- ---------- Триггер 2. Поддержание согласованности (AFTER INSERT/UPDATE/DELETE ON sale_item) ----------
-- Бизнес-правило: остаток на складе (stock.quantity) всегда соответствует продажам:
-- при добавлении позиции товар списывается, при удалении — возвращается,
-- при изменении количества — корректируется на разницу.

-- Запрос 1.5. Триггерная функция обновления остатков
CREATE OR REPLACE FUNCTION update_stock_after_sale_change()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE stock SET quantity = quantity - NEW.quantity WHERE id = NEW.stock_id;
        RETURN NEW;
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE stock SET quantity = quantity - (NEW.quantity - OLD.quantity) WHERE id = NEW.stock_id;
        RETURN NEW;
    ELSE -- DELETE
        UPDATE stock SET quantity = quantity + OLD.quantity WHERE id = OLD.stock_id;
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Запрос 1.6. Привязка триггера к таблице sale_item
CREATE OR REPLACE TRIGGER trg_update_stock_after_sale
AFTER INSERT OR UPDATE OR DELETE ON sale_item
FOR EACH ROW
EXECUTE FUNCTION update_stock_after_sale_change();

-- Запрос 1.7. Состояние «ДО»: остаток партии 46
SELECT id, quantity FROM stock WHERE id = 46;

-- Запрос 1.8. Тест 1 (INSERT): продаём 3 шт. -> остаток уменьшается на 3
INSERT INTO sale_item (stock_id, sale_id, quantity)
VALUES (46, 35, 3);

SELECT id, quantity FROM stock WHERE id = 46;

-- Запрос 1.9. Тест 2 (DELETE): удаляем эту позицию -> 3 шт. возвращаются на склад
DELETE FROM sale_item
WHERE id = (SELECT MAX(id) FROM sale_item WHERE stock_id = 46 AND quantity = 3);

SELECT id, quantity FROM stock WHERE id = 46;


-- ---------- Триггер 3. Аудит и логирование (AFTER UPDATE ON client) ----------
-- Бизнес-правило: при изменении телефона клиента старый и новый номер, ФИО,
-- пользователь и время изменения сохраняются в таблицу client_audit.

-- Запрос 1.10. Триггерная функция логирования
CREATE OR REPLACE FUNCTION log_client_phone_change()
RETURNS TRIGGER AS $$
BEGIN
    -- срабатывает только если телефон действительно изменился
    IF NEW.phone IS DISTINCT FROM OLD.phone THEN
        INSERT INTO client_audit (client_id, full_name, old_phone, new_phone, changed_by, change_date)
        VALUES (OLD.id,
                (OLD.full_name).last_name || ' ' || (OLD.full_name).first_name,
                OLD.phone, NEW.phone, CURRENT_USER, NOW());
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Запрос 1.11. Привязка триггера к таблице client
CREATE OR REPLACE TRIGGER trg_log_client_phone_change
AFTER UPDATE ON client
FOR EACH ROW
EXECUTE FUNCTION log_client_phone_change();

-- Запрос 1.12. Тест 1: меняем email -> триггер не пишет в журнал
UPDATE client SET email = 'client1_new@mail.ru' WHERE id = 1;
SELECT COUNT(*) FROM client_audit;

-- Запрос 1.13. Тест 2: меняем телефон -> в журнале появляется запись
UPDATE client SET phone = '+7-916-999-99-99' WHERE id = 1;
SELECT * FROM client_audit;



-- =====================================================
-- Раздел 2. Курсоры
-- =====================================================

-- Запрос 2.1. Явный курсор (DECLARE / OPEN / FETCH / CLOSE)
-- Построчно выводим в консоль товары, у которых на складе осталось меньше 5 шт.
DO $$
DECLARE
    low_stock_cursor CURSOR FOR
        SELECT p.name, st.quantity
        FROM stock AS st
        JOIN product AS p ON p.id = st.product_id
        WHERE st.quantity < 5
        ORDER BY st.quantity;
    row_var RECORD;
BEGIN
    OPEN low_stock_cursor;
    LOOP
        FETCH low_stock_cursor INTO row_var;
        EXIT WHEN NOT FOUND;
        RAISE NOTICE 'Товар: %, остаток: % шт.', row_var.name, row_var.quantity;
    END LOOP;
    CLOSE low_stock_cursor;
END;
$$;

-- Запрос 2.2. Неявный курсор (цикл FOR ... IN) в функции, возвращающей таблицу
-- Для каждого клиента формируем ФИО одной строкой и считаем количество его покупок
CREATE OR REPLACE FUNCTION get_clients_formatted()
RETURNS TABLE (client_id_out INT, client_name TEXT, phone_out VARCHAR, purchases BIGINT)
AS $$
DECLARE
    client_row RECORD;
BEGIN
    FOR client_row IN
        SELECT * FROM client ORDER BY id
    LOOP
        client_id_out := client_row.id;
        client_name := (client_row.full_name).last_name || ' ' ||
                       (client_row.full_name).first_name || ' ' ||
                       (client_row.full_name).middle_name;
        phone_out   := client_row.phone;
        SELECT COUNT(*) INTO purchases FROM sale WHERE sale.client_id = client_row.id;
        RETURN NEXT;
    END LOOP;
    RETURN;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM get_clients_formatted();
