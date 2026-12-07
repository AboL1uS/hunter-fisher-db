-- DROP SCHEMA public;

-- CREATE SCHEMA public AUTHORIZATION pg_database_owner;  -- схема public уже есть в новой БД

-- COMMENT ON SCHEMA public IS 'standard public schema';

-- ФИО одним полем (составной тип)
CREATE TYPE public.full_name_t AS (
	last_name varchar(100),
	first_name varchar(100),
	middle_name varchar(100));

-- DROP TYPE public."repair_status_t";

CREATE TYPE public."repair_status_t" AS ENUM (
	'accepted',
	'in_progress',
	'completed',
	'cancelled');

-- DROP TYPE public."reservation_status_t";

CREATE TYPE public."reservation_status_t" AS ENUM (
	'active',
	'completed',
	'expired',
	'cancelled');

-- DROP TYPE public."supply_status_t";

CREATE TYPE public."supply_status_t" AS ENUM (
	'new',
	'processing',
	'completed',
	'cancelled');

-- DROP SEQUENCE public.category_id_seq;

CREATE SEQUENCE public.category_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.category_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.category_id_seq TO postgres;

-- DROP SEQUENCE public.client_id_seq;

CREATE SEQUENCE public.client_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.client_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.client_id_seq TO postgres;

-- DROP SEQUENCE public.client_license_id_seq;

CREATE SEQUENCE public.client_license_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.client_license_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.client_license_id_seq TO postgres;

-- DROP SEQUENCE public.country_id_seq;

CREATE SEQUENCE public.country_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.country_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.country_id_seq TO postgres;

-- DROP SEQUENCE public.employee_id_seq;

CREATE SEQUENCE public.employee_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.employee_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.employee_id_seq TO postgres;

-- DROP SEQUENCE public.gun_repair_id_seq;

CREATE SEQUENCE public.gun_repair_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.gun_repair_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.gun_repair_id_seq TO postgres;

-- DROP SEQUENCE public.license_type_id_seq;

CREATE SEQUENCE public.license_type_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.license_type_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.license_type_id_seq TO postgres;

-- DROP SEQUENCE public.manufacturer_id_seq;

CREATE SEQUENCE public.manufacturer_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.manufacturer_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.manufacturer_id_seq TO postgres;

-- DROP SEQUENCE public.manufacturer_phone_id_seq;

CREATE SEQUENCE public.manufacturer_phone_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.manufacturer_phone_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.manufacturer_phone_id_seq TO postgres;

-- DROP SEQUENCE public.payment_type_id_seq;

CREATE SEQUENCE public.payment_type_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.payment_type_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.payment_type_id_seq TO postgres;

-- DROP SEQUENCE public.product_id_seq;

CREATE SEQUENCE public.product_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.product_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.product_id_seq TO postgres;

-- DROP SEQUENCE public.reservation_id_seq;

CREATE SEQUENCE public.reservation_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.reservation_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.reservation_id_seq TO postgres;

-- DROP SEQUENCE public.sale_id_seq;

CREATE SEQUENCE public.sale_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.sale_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.sale_id_seq TO postgres;

-- DROP SEQUENCE public.sale_item_id_seq;

CREATE SEQUENCE public.sale_item_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.sale_item_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.sale_item_id_seq TO postgres;

-- DROP SEQUENCE public.size_chart_id_seq;

CREATE SEQUENCE public.size_chart_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.size_chart_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.size_chart_id_seq TO postgres;

-- DROP SEQUENCE public.stock_id_seq;

CREATE SEQUENCE public.stock_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.stock_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.stock_id_seq TO postgres;

-- DROP SEQUENCE public.store_id_seq;

CREATE SEQUENCE public.store_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.store_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.store_id_seq TO postgres;

-- DROP SEQUENCE public.store_phone_id_seq;

CREATE SEQUENCE public.store_phone_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.store_phone_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.store_phone_id_seq TO postgres;

-- DROP SEQUENCE public.supplier_id_seq;

CREATE SEQUENCE public.supplier_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.supplier_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.supplier_id_seq TO postgres;

-- DROP SEQUENCE public.supplier_phone_id_seq;

CREATE SEQUENCE public.supplier_phone_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.supplier_phone_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.supplier_phone_id_seq TO postgres;

-- DROP SEQUENCE public.supply_id_seq;

CREATE SEQUENCE public.supply_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.supply_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.supply_id_seq TO postgres;

-- DROP SEQUENCE public.supply_item_id_seq;

CREATE SEQUENCE public.supply_item_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.supply_item_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.supply_item_id_seq TO postgres;

-- DROP SEQUENCE public.unit_id_seq;

CREATE SEQUENCE public.unit_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.unit_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.unit_id_seq TO postgres;

-- DROP SEQUENCE public.write_off_id_seq;

CREATE SEQUENCE public.write_off_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.write_off_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.write_off_id_seq TO postgres;

-- DROP SEQUENCE public.write_off_item_id_seq;

CREATE SEQUENCE public.write_off_item_id_seq
	INCREMENT BY 1
	MINVALUE 1
	MAXVALUE 2147483647
	START 1
	CACHE 1
	NO CYCLE;

-- Permissions

ALTER SEQUENCE public.write_off_item_id_seq OWNER TO postgres;
GRANT ALL ON SEQUENCE public.write_off_item_id_seq TO postgres;
-- public.category определение

-- Drop table

-- DROP TABLE public.category;

CREATE TABLE public.category ( id serial4 NOT NULL, "name" varchar(150) NOT NULL, discription text NULL, parent_category varchar(150) NULL, CONSTRAINT category_pkey PRIMARY KEY (id));

-- Permissions

ALTER TABLE public.category OWNER TO postgres;
GRANT ALL ON TABLE public.category TO postgres;


-- public.client определение

-- Drop table

-- DROP TABLE public.client;

CREATE TABLE public.client ( id serial4 NOT NULL, phone varchar(30) NOT NULL, email varchar(150) NULL, birth_date date NULL, passport_series bpchar(4) NULL, passport_number bpchar(6) NULL, full_name public.full_name_t NOT NULL, CONSTRAINT chk_client_birth CHECK (((birth_date IS NULL) OR (birth_date < CURRENT_DATE))), CONSTRAINT chk_client_email CHECK (((email IS NULL) OR ((email)::text ~~ '%@%'::text))), CONSTRAINT client_pkey PRIMARY KEY (id), CONSTRAINT uq_client_passport UNIQUE (passport_series, passport_number), CONSTRAINT uq_client_phone UNIQUE (phone));

-- Permissions

ALTER TABLE public.client OWNER TO postgres;
GRANT ALL ON TABLE public.client TO postgres;


-- public.country определение

-- Drop table

-- DROP TABLE public.country;

CREATE TABLE public.country ( id serial4 NOT NULL, "name" varchar(100) NOT NULL, code bpchar(3) NOT NULL, CONSTRAINT chk_country_code CHECK ((code ~ '^[A-Z]{3}$'::text)), CONSTRAINT country_pkey PRIMARY KEY (id));

-- Permissions

ALTER TABLE public.country OWNER TO postgres;
GRANT ALL ON TABLE public.country TO postgres;


-- public.employee определение

-- Drop table

-- DROP TABLE public.employee;

CREATE TABLE public.employee ( id serial4 NOT NULL, login varchar(60) NOT NULL, "password" varchar(255) NOT NULL, is_active bool DEFAULT true NOT NULL, hire_date date NOT NULL, full_name public.full_name_t NOT NULL, CONSTRAINT chk_employee_hire CHECK ((hire_date <= CURRENT_DATE)), CONSTRAINT employee_pkey PRIMARY KEY (id), CONSTRAINT uq_employee_login UNIQUE (login));

-- Permissions

ALTER TABLE public.employee OWNER TO postgres;
GRANT ALL ON TABLE public.employee TO postgres;


-- public.license_type определение

-- Drop table

-- DROP TABLE public.license_type;

CREATE TABLE public.license_type ( id serial4 NOT NULL, "name" varchar(200) NOT NULL, validity_month int2 NOT NULL, requires_renewal bool DEFAULT false NOT NULL, CONSTRAINT chk_license_validity CHECK ((validity_month > 0)), CONSTRAINT license_type_pkey PRIMARY KEY (id));

-- Permissions

ALTER TABLE public.license_type OWNER TO postgres;
GRANT ALL ON TABLE public.license_type TO postgres;


-- public.payment_type определение

-- Drop table

-- DROP TABLE public.payment_type;

CREATE TABLE public.payment_type ( id serial4 NOT NULL, "name" varchar(80) NOT NULL, code varchar(10) NOT NULL, CONSTRAINT payment_type_pkey PRIMARY KEY (id), CONSTRAINT uq_payment_type_code UNIQUE (code));

-- Permissions

ALTER TABLE public.payment_type OWNER TO postgres;
GRANT ALL ON TABLE public.payment_type TO postgres;


-- public.store определение

-- Drop table

-- DROP TABLE public.store;

CREATE TABLE public.store ( id serial4 NOT NULL, inn varchar(20) NOT NULL, "name" varchar(200) NOT NULL, address text NOT NULL, email varchar(150) NULL, CONSTRAINT chk_store_email CHECK (((email IS NULL) OR ((email)::text ~~ '%@%'::text))), CONSTRAINT store_pkey PRIMARY KEY (id), CONSTRAINT uq_store_inn UNIQUE (inn));

-- Permissions

ALTER TABLE public.store OWNER TO postgres;
GRANT ALL ON TABLE public.store TO postgres;


-- public.supplier определение

-- Drop table

-- DROP TABLE public.supplier;

CREATE TABLE public.supplier ( id serial4 NOT NULL, "name" varchar(200) NOT NULL, inn varchar(20) NOT NULL, email varchar(150) NULL, website varchar(250) NULL, product_type varchar(150) NULL, CONSTRAINT chk_supplier_email CHECK (((email IS NULL) OR ((email)::text ~~ '%@%'::text))), CONSTRAINT supplier_pkey PRIMARY KEY (id), CONSTRAINT uq_supplier_inn UNIQUE (inn));

-- Permissions

ALTER TABLE public.supplier OWNER TO postgres;
GRANT ALL ON TABLE public.supplier TO postgres;


-- public.unit определение

-- Drop table

-- DROP TABLE public.unit;

CREATE TABLE public.unit ( id serial4 NOT NULL, "name" varchar(50) NOT NULL, okei_code bpchar(3) NOT NULL, short_name varchar(20) NOT NULL, CONSTRAINT unit_pkey PRIMARY KEY (id));

-- Permissions

ALTER TABLE public.unit OWNER TO postgres;
GRANT ALL ON TABLE public.unit TO postgres;


-- public.client_license определение

-- Drop table

-- DROP TABLE public.client_license;

CREATE TABLE public.client_license ( id serial4 NOT NULL, client_id int4 NOT NULL, license_number varchar(50) NOT NULL, license_type_id int4 NOT NULL, issue_date date NOT NULL, expiration_date date NOT NULL, weapon_category varchar(100) NULL, issue_region varchar(150) NULL, CONSTRAINT chk_license_dates CHECK ((expiration_date > issue_date)), CONSTRAINT client_license_pkey PRIMARY KEY (id), CONSTRAINT uq_client_license_number UNIQUE (license_number), CONSTRAINT fk_client_license_client FOREIGN KEY (client_id) REFERENCES public.client(id), CONSTRAINT fk_client_license_type FOREIGN KEY (license_type_id) REFERENCES public.license_type(id));

-- Permissions

ALTER TABLE public.client_license OWNER TO postgres;
GRANT ALL ON TABLE public.client_license TO postgres;


-- public.manufacturer определение

-- Drop table

-- DROP TABLE public.manufacturer;

CREATE TABLE public.manufacturer ( id serial4 NOT NULL, "name" varchar(200) NOT NULL, country_id int4 NOT NULL, CONSTRAINT manufacturer_pkey PRIMARY KEY (id), CONSTRAINT fk_manufacturer_country FOREIGN KEY (country_id) REFERENCES public.country(id));

-- Permissions

ALTER TABLE public.manufacturer OWNER TO postgres;
GRANT ALL ON TABLE public.manufacturer TO postgres;


-- public.manufacturer_phone определение

-- Drop table

-- DROP TABLE public.manufacturer_phone;

CREATE TABLE public.manufacturer_phone ( id serial4 NOT NULL, manufacturer_id int4 NOT NULL, phone_number varchar(30) NOT NULL, CONSTRAINT manufacturer_phone_pkey PRIMARY KEY (id), CONSTRAINT uq_manufacturer_phone UNIQUE (manufacturer_id, phone_number), CONSTRAINT fk_manufacturer_phone_manufacturer FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturer(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.manufacturer_phone OWNER TO postgres;
GRANT ALL ON TABLE public.manufacturer_phone TO postgres;


-- public.product определение

-- Drop table

-- DROP TABLE public.product;

CREATE TABLE public.product ( id serial4 NOT NULL, "name" varchar(250) NOT NULL, article varchar(50) NOT NULL, category_id int4 NOT NULL, manufacturer_id int4 NOT NULL, unit_id int4 NOT NULL, purchase_price numeric(12, 2) NOT NULL, retail_price numeric(12, 2) NOT NULL, requires_license bool DEFAULT false NOT NULL, CONSTRAINT chk_product_margin CHECK ((retail_price >= purchase_price)), CONSTRAINT chk_product_purchase CHECK ((purchase_price >= (0)::numeric)), CONSTRAINT chk_product_retail CHECK ((retail_price >= (0)::numeric)), CONSTRAINT product_pkey PRIMARY KEY (id), CONSTRAINT uq_product_article UNIQUE (article), CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES public.category(id), CONSTRAINT fk_product_manufacturer FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturer(id), CONSTRAINT fk_product_unit FOREIGN KEY (unit_id) REFERENCES public.unit(id));

-- Permissions

ALTER TABLE public.product OWNER TO postgres;
GRANT ALL ON TABLE public.product TO postgres;


-- public.reservation определение

-- Drop table

-- DROP TABLE public.reservation;

CREATE TABLE public.reservation ( id serial4 NOT NULL, client_id int4 NOT NULL, product_id int4 NOT NULL, reservation_date date NOT NULL, expiration_date date NOT NULL, status public."reservation_status_t" DEFAULT 'active'::reservation_status_t NOT NULL, client_license int4 NULL, CONSTRAINT chk_reservation_dates CHECK ((expiration_date >= reservation_date)), CONSTRAINT reservation_pkey PRIMARY KEY (id), CONSTRAINT fk_reservation_client FOREIGN KEY (client_id) REFERENCES public.client(id), CONSTRAINT fk_reservation_client_license FOREIGN KEY (client_license) REFERENCES public.client_license(id), CONSTRAINT fk_reservation_product FOREIGN KEY (product_id) REFERENCES public.product(id));

-- Permissions

ALTER TABLE public.reservation OWNER TO postgres;
GRANT ALL ON TABLE public.reservation TO postgres;


-- public.sale определение

-- Drop table

-- DROP TABLE public.sale;

CREATE TABLE public.sale ( id serial4 NOT NULL, receipt_number varchar(50) NOT NULL, payment_type_id int4 NOT NULL, sale_date timestamptz DEFAULT now() NOT NULL, discount_percent numeric(5, 2) DEFAULT 0 NOT NULL, store_id int4 NOT NULL, employee_id int4 NOT NULL, client_license_id int4 NULL, client_id int4 NULL, CONSTRAINT chk_sale_discount CHECK (((discount_percent >= (0)::numeric) AND (discount_percent <= (100)::numeric))), CONSTRAINT sale_pkey PRIMARY KEY (id), CONSTRAINT uq_sale_receipt UNIQUE (receipt_number), CONSTRAINT fk_sale_client FOREIGN KEY (client_id) REFERENCES public.client(id), CONSTRAINT fk_sale_client_license FOREIGN KEY (client_license_id) REFERENCES public.client_license(id), CONSTRAINT fk_sale_employee FOREIGN KEY (employee_id) REFERENCES public.employee(id), CONSTRAINT fk_sale_payment_type FOREIGN KEY (payment_type_id) REFERENCES public.payment_type(id), CONSTRAINT fk_sale_store FOREIGN KEY (store_id) REFERENCES public.store(id));

-- Permissions

ALTER TABLE public.sale OWNER TO postgres;
GRANT ALL ON TABLE public.sale TO postgres;


-- public.size_chart определение

-- Drop table

-- DROP TABLE public.size_chart;

CREATE TABLE public.size_chart ( id serial4 NOT NULL, product_id int4 NOT NULL, "size" varchar(50) NOT NULL, quantity int4 DEFAULT 0 NOT NULL, color varchar(80) NULL, CONSTRAINT chk_size_chart_qty CHECK ((quantity >= 0)), CONSTRAINT size_chart_pkey PRIMARY KEY (id), CONSTRAINT fk_size_chart_product FOREIGN KEY (product_id) REFERENCES public.product(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.size_chart OWNER TO postgres;
GRANT ALL ON TABLE public.size_chart TO postgres;


-- public.stock определение

-- Drop table

-- DROP TABLE public.stock;

CREATE TABLE public.stock ( id serial4 NOT NULL, store_id int4 NOT NULL, product_id int4 NOT NULL, serial_number varchar(100) NULL, batch_number varchar(100) NULL, expiration_date date NULL, purchase_price numeric(12, 2) NOT NULL, retail_price numeric(12, 2) NOT NULL, quantity int4 DEFAULT 0 NOT NULL, CONSTRAINT chk_stock_purchase CHECK ((purchase_price >= (0)::numeric)), CONSTRAINT chk_stock_qty CHECK ((quantity >= 0)), CONSTRAINT chk_stock_retail CHECK ((retail_price >= (0)::numeric)), CONSTRAINT stock_pkey PRIMARY KEY (id), CONSTRAINT fk_stock_product FOREIGN KEY (product_id) REFERENCES public.product(id), CONSTRAINT fk_stock_store FOREIGN KEY (store_id) REFERENCES public.store(id));

-- Permissions

ALTER TABLE public.stock OWNER TO postgres;
GRANT ALL ON TABLE public.stock TO postgres;


-- public.store_phone определение

-- Drop table

-- DROP TABLE public.store_phone;

CREATE TABLE public.store_phone ( id serial4 NOT NULL, store_id int4 NOT NULL, phone_number varchar(30) NOT NULL, CONSTRAINT store_phone_pkey PRIMARY KEY (id), CONSTRAINT uq_store_phone UNIQUE (store_id, phone_number), CONSTRAINT fk_store_phone_store FOREIGN KEY (store_id) REFERENCES public.store(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.store_phone OWNER TO postgres;
GRANT ALL ON TABLE public.store_phone TO postgres;


-- public.supplier_phone определение

-- Drop table

-- DROP TABLE public.supplier_phone;

CREATE TABLE public.supplier_phone ( id serial4 NOT NULL, supplier_id int4 NOT NULL, phone_number varchar(30) NOT NULL, CONSTRAINT supplier_phone_pkey PRIMARY KEY (id), CONSTRAINT uq_supplier_phone UNIQUE (supplier_id, phone_number), CONSTRAINT fk_supplier_phone_supplier FOREIGN KEY (supplier_id) REFERENCES public.supplier(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.supplier_phone OWNER TO postgres;
GRANT ALL ON TABLE public.supplier_phone TO postgres;


-- public.supply определение

-- Drop table

-- DROP TABLE public.supply;

CREATE TABLE public.supply ( id serial4 NOT NULL, invoice_number varchar(50) NOT NULL, supply_date date NOT NULL, employee_id int4 NOT NULL, status public."supply_status_t" DEFAULT 'new'::supply_status_t NOT NULL, supplier_id int4 NOT NULL, CONSTRAINT supply_pkey PRIMARY KEY (id), CONSTRAINT uq_supply_invoice UNIQUE (invoice_number), CONSTRAINT fk_supply_employee FOREIGN KEY (employee_id) REFERENCES public.employee(id), CONSTRAINT fk_supply_supplier FOREIGN KEY (supplier_id) REFERENCES public.supplier(id));

-- Permissions

ALTER TABLE public.supply OWNER TO postgres;
GRANT ALL ON TABLE public.supply TO postgres;


-- public.supply_item определение

-- Drop table

-- DROP TABLE public.supply_item;

CREATE TABLE public.supply_item ( id serial4 NOT NULL, supply_id int4 NOT NULL, product_id int4 NOT NULL, batch_number varchar(100) NULL, quantity int4 NOT NULL, purchase_price numeric(12, 2) NOT NULL, expiration_date date NULL, serial_number varchar(100) NULL, CONSTRAINT chk_supply_item_price CHECK ((purchase_price >= (0)::numeric)), CONSTRAINT chk_supply_item_qty CHECK ((quantity > 0)), CONSTRAINT supply_item_pkey PRIMARY KEY (id), CONSTRAINT fk_supply_item_product FOREIGN KEY (product_id) REFERENCES public.product(id), CONSTRAINT fk_supply_item_supply FOREIGN KEY (supply_id) REFERENCES public.supply(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.supply_item OWNER TO postgres;
GRANT ALL ON TABLE public.supply_item TO postgres;


-- public.write_off определение

-- Drop table

-- DROP TABLE public.write_off;

CREATE TABLE public.write_off ( id serial4 NOT NULL, created_at timestamptz DEFAULT now() NOT NULL, store_id int4 NOT NULL, employee_id int4 NOT NULL, "comment" text NULL, CONSTRAINT write_off_pkey PRIMARY KEY (id), CONSTRAINT fk_write_off_employee FOREIGN KEY (employee_id) REFERENCES public.employee(id), CONSTRAINT fk_write_off_store FOREIGN KEY (store_id) REFERENCES public.store(id));

-- Permissions

ALTER TABLE public.write_off OWNER TO postgres;
GRANT ALL ON TABLE public.write_off TO postgres;


-- public.write_off_item определение

-- Drop table

-- DROP TABLE public.write_off_item;

CREATE TABLE public.write_off_item ( id serial4 NOT NULL, write_off_id int4 NOT NULL, stock_id int4 NOT NULL, quantity int4 NOT NULL, CONSTRAINT chk_write_off_item_qty CHECK ((quantity > 0)), CONSTRAINT write_off_item_pkey PRIMARY KEY (id), CONSTRAINT fk_write_off_item_stock FOREIGN KEY (stock_id) REFERENCES public.stock(id), CONSTRAINT fk_write_off_item_write_off FOREIGN KEY (write_off_id) REFERENCES public.write_off(id) ON DELETE CASCADE);

-- Permissions

ALTER TABLE public.write_off_item OWNER TO postgres;
GRANT ALL ON TABLE public.write_off_item TO postgres;


-- public.gun_repair определение

-- Drop table

-- DROP TABLE public.gun_repair;

CREATE TABLE public.gun_repair ( id serial4 NOT NULL, employee_id int4 NOT NULL, product_id int4 NOT NULL, serial_number varchar(100) NOT NULL, intake_date date NOT NULL, completion_date date NULL, work_description text NULL, "cost" numeric(12, 2) NULL, status public."repair_status_t" DEFAULT 'accepted'::repair_status_t NOT NULL, CONSTRAINT chk_repair_cost CHECK (((cost IS NULL) OR (cost >= (0)::numeric))), CONSTRAINT chk_repair_dates CHECK (((completion_date IS NULL) OR (completion_date >= intake_date))), CONSTRAINT gun_repair_pkey PRIMARY KEY (id), CONSTRAINT fk_gun_repair_employee FOREIGN KEY (employee_id) REFERENCES public.employee(id), CONSTRAINT fk_gun_repair_product FOREIGN KEY (product_id) REFERENCES public.product(id));

-- Permissions

ALTER TABLE public.gun_repair OWNER TO postgres;
GRANT ALL ON TABLE public.gun_repair TO postgres;


-- public.sale_item определение

-- Drop table

-- DROP TABLE public.sale_item;

CREATE TABLE public.sale_item ( id serial4 NOT NULL, stock_id int4 NOT NULL, sale_id int4 NOT NULL, quantity int4 NOT NULL, base_price numeric(12, 2) NOT NULL, amount numeric(12, 2) NOT NULL, "size" varchar(50) NULL, CONSTRAINT chk_sale_item_amount CHECK ((amount >= (0)::numeric)), CONSTRAINT chk_sale_item_price CHECK ((base_price >= (0)::numeric)), CONSTRAINT chk_sale_item_qty CHECK ((quantity > 0)), CONSTRAINT sale_item_pkey PRIMARY KEY (id), CONSTRAINT fk_sale_item_sale FOREIGN KEY (sale_id) REFERENCES public.sale(id) ON DELETE CASCADE, CONSTRAINT fk_sale_item_stock FOREIGN KEY (stock_id) REFERENCES public.stock(id));

-- Permissions

ALTER TABLE public.sale_item OWNER TO postgres;
GRANT ALL ON TABLE public.sale_item TO postgres;




-- Permissions

GRANT ALL ON SCHEMA public TO pg_database_owner;
GRANT USAGE ON SCHEMA public TO public;
