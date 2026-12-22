--
-- PostgreSQL database dump
-- mebellaba.ru — «М.Лаб», кухни и корпусная мебель на заказ в Тюмени
-- Студент: Калинина Кристина Александровна
--

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';
SET default_table_access_method = heap;

-- ------------------------------------------------------------
-- promotions — акции (блок «Акции» mebellaba.ru)
-- ------------------------------------------------------------
CREATE TABLE public.promotions (
    id integer NOT NULL,
    title character varying(150) NOT NULL,
    description text NOT NULL,
    discount_percent smallint DEFAULT 0 NOT NULL,
    valid_from date DEFAULT CURRENT_DATE NOT NULL,
    valid_until date,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT promotions_check CHECK (((valid_until IS NULL) OR (valid_until >= valid_from))),
    CONSTRAINT promotions_discount_percent_check CHECK (((discount_percent >= 0) AND (discount_percent <= 100)))
);

CREATE SEQUENCE public.promotions_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.promotions_id_seq OWNED BY public.promotions.id;

-- ------------------------------------------------------------
-- request_statuses — статусы заявок
-- ------------------------------------------------------------
CREATE TABLE public.request_statuses (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    title character varying(60) NOT NULL
);

CREATE SEQUENCE public.request_statuses_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.request_statuses_id_seq OWNED BY public.request_statuses.id;

-- ------------------------------------------------------------
-- requests — заявки с сайта (форма «Узнайте предварительную стоимость»)
-- ------------------------------------------------------------
CREATE TABLE public.requests (
    id integer NOT NULL,
    user_id integer,
    service_id integer,
    assigned_master_id integer,
    status_id integer DEFAULT 1 NOT NULL,
    client_name character varying(100) NOT NULL,
    phone character varying(20) NOT NULL,
    email character varying(120),
    config_type character varying(100),
    size_info character varying(150),
    deadline character varying(100),
    comment text,
    source character varying(50) DEFAULT 'landing'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    processed_at timestamp with time zone,
    CONSTRAINT requests_client_name_check CHECK (((char_length(TRIM(BOTH FROM client_name)) >= 2) AND (char_length(TRIM(BOTH FROM client_name)) <= 100))),
    CONSTRAINT requests_comment_check CHECK (((comment IS NULL) OR (char_length(comment) <= 1000))),
    CONSTRAINT requests_phone_check CHECK (((phone)::text ~ '^\+7[0-9]{10}$'::text))
);

CREATE SEQUENCE public.requests_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.requests_id_seq OWNED BY public.requests.id;

-- ------------------------------------------------------------
-- reviews — отзывы (блок «Наши клиенты»)
-- ------------------------------------------------------------
CREATE TABLE public.reviews (
    id integer NOT NULL,
    user_id integer,
    service_id integer,
    author_name character varying(100) NOT NULL,
    rating smallint NOT NULL,
    text text NOT NULL,
    is_published boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5))),
    CONSTRAINT reviews_text_check CHECK (((char_length(text) >= 10) AND (char_length(text) <= 2000)))
);

CREATE SEQUENCE public.reviews_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.reviews_id_seq OWNED BY public.reviews.id;

-- ------------------------------------------------------------
-- roles — роли пользователей
-- ------------------------------------------------------------
CREATE TABLE public.roles (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    title character varying(60) NOT NULL,
    CONSTRAINT roles_code_check CHECK (((code)::text = ANY ((ARRAY['admin'::character varying, 'manager'::character varying, 'master'::character varying, 'client'::character varying])::text[])))
);

CREATE SEQUENCE public.roles_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;

-- ------------------------------------------------------------
-- services — услуги / категории продукции с ценами
-- ------------------------------------------------------------
CREATE TABLE public.services (
    id integer NOT NULL,
    slug character varying(80) NOT NULL,
    title character varying(150) NOT NULL,
    description text,
    price_from numeric(10,2) NOT NULL,
    duration character varying(80),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT services_price_from_check CHECK ((price_from >= (0)::numeric))
);

CREATE SEQUENCE public.services_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.services_id_seq OWNED BY public.services.id;

-- ------------------------------------------------------------
-- users — пользователи и роли
-- ------------------------------------------------------------
CREATE TABLE public.users (
    id integer NOT NULL,
    role_id integer NOT NULL,
    full_name character varying(120) NOT NULL,
    email character varying(120) NOT NULL,
    phone character varying(20) NOT NULL,
    password_hash character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT users_email_check CHECK (((email)::text ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'::text)),
    CONSTRAINT users_full_name_check CHECK ((char_length(TRIM(BOTH FROM full_name)) >= 2)),
    CONSTRAINT users_phone_check CHECK (((phone)::text ~ '^\+7[0-9]{10}$'::text))
);

CREATE SEQUENCE public.users_id_seq AS integer START WITH 1 INCREMENT BY 1 NO MINVALUE NO MAXVALUE CACHE 1;
ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;

-- ------------------------------------------------------------
-- v_requests_full — представление для отчётности
-- ------------------------------------------------------------
CREATE VIEW public.v_requests_full AS
 SELECT r.id,
    r.created_at,
    r.client_name,
    r.phone,
    r.email,
    r.config_type,
    r.size_info,
    r.deadline,
    r.comment,
    r.source,
    s.title AS service_title,
    s.price_from,
    st.code AS status_code,
    st.title AS status_title,
    u.full_name AS master_name
   FROM (((public.requests r
     LEFT JOIN public.services s ON ((s.id = r.service_id)))
     LEFT JOIN public.request_statuses st ON ((st.id = r.status_id)))
     LEFT JOIN public.users u ON ((u.id = r.assigned_master_id)));

-- ------------------------------------------------------------
-- DEFAULT-значения id
-- ------------------------------------------------------------
ALTER TABLE ONLY public.promotions ALTER COLUMN id SET DEFAULT nextval('public.promotions_id_seq'::regclass);
ALTER TABLE ONLY public.request_statuses ALTER COLUMN id SET DEFAULT nextval('public.request_statuses_id_seq'::regclass);
ALTER TABLE ONLY public.requests ALTER COLUMN id SET DEFAULT nextval('public.requests_id_seq'::regclass);
ALTER TABLE ONLY public.reviews ALTER COLUMN id SET DEFAULT nextval('public.reviews_id_seq'::regclass);
ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);
ALTER TABLE ONLY public.services ALTER COLUMN id SET DEFAULT nextval('public.services_id_seq'::regclass);
ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);

-- ------------------------------------------------------------
-- Данные: promotions
-- ------------------------------------------------------------
COPY public.promotions (id, title, description, discount_percent, valid_from, valid_until, is_active) FROM stdin;
1	LED-подсветка с сенсором в подарок	Врезная подсветка рабочей зоны с сенсорным датчиком при заказе кухни через сайт.	0	2026-11-01	2027-03-31	t
2	Дизайн-проект за 15 000 ₽ — в подарок	При подписании договора в день расчёта.	0	2026-11-01	2027-03-31	t
3	Здесь и сейчас: -5%	При заказе мебели в первый день встречи.	5	2026-11-01	2027-12-31	t
4	Скидка до -70% на прямые фасады	Срок действия акции истек.	70	2025-01-01	2025-12-31	f
5	Посудомоечная машина Korting в подарок	При заказе кухни от 500 000 ₽. Срок действия акции истек.	0	2025-06-01	2025-12-31	f
\.

-- ------------------------------------------------------------
-- Данные: request_statuses
-- ------------------------------------------------------------
COPY public.request_statuses (id, code, title) FROM stdin;
1	new	Новая
2	in_progress	В работе
3	done	Выполнена
4	canceled	Отменена
\.

-- ------------------------------------------------------------
-- Данные: requests
-- ------------------------------------------------------------
COPY public.requests (id, user_id, service_id, assigned_master_id, status_id, client_name, phone, email, config_type, size_info, deadline, comment, source, created_at, processed_at) FROM stdin;
1	5	1	3	3	Вероника	+79000000005	veronika@example.com	Кухня в потолок	3,2 м	до 1 месяца	Кухня с фасадами МДФ, нужна LED-подсветка с сенсором.	landing	2026-12-10 05:15:00+00	2026-12-10 06:40:00+00
2	\N	1	3	2	Лиза и Кирилл	+79000000006	\N	Угловая кухня	2,7 × 2,4 м	через 2 месяца	Фасады МДФ кашемир + профиль Gola, фурнитура Blum.	landing	2026-12-18 09:02:00+00	\N
3	\N	2	4	3	Валерий и Оксана	+79000000007	\N	Шкаф-купе	2,4 × 2,7 м	до 1 месяца	Шкаф-купе в прихожую, зеркало, 3 секции.	landing	2026-12-15 04:30:00+00	2026-12-15 07:05:00+00
4	\N	1	\N	1	Артём	+79000000008	\N	П-образная кухня	3,4 × 2,2 м	срочно	Интересует проект как «Кухня для Артёма и Лизы», 214 600 ₽.	landing	2026-12-20 11:45:00+00	\N
5	\N	5	3	2	Мария	+79000000009	\N	Столешница из кварца	2,8 м	до 1 месяца	Столешница под мрамор, мойка врезная.	landing	2026-12-19 06:20:00+00	\N
\.

-- ------------------------------------------------------------
-- Данные: reviews
-- ------------------------------------------------------------
COPY public.reviews (id, user_id, service_id, author_name, rating, text, is_published, created_at) FROM stdin;
1	5	1	Вероника	5	Красивая и функциональная кухня в потолок продумана до мелочей. Установили кухню в намеченный по договору срок, осталась довольна!	t	2026-12-11 04:10:00+00
2	\N	1	Лиза и Кирилл	5	Очень переживали, не сдвинутся ли сроки, потому что уже запланировали отпуск. Сдержали все обещания — сделали кухню, как хотелось, и уложились по срокам.	t	2026-12-20 13:25:00+00
3	\N	1	Валерий и Оксана	5	Стильная и функциональная кухня в потолок продумана так, чтобы разместить всё необходимое. Всё было сделано вовремя и без рекламаций.	t	2026-12-16 05:40:00+00
4	\N	2	Ольга	5	Шкаф-купе изготовили точно по проекту, монтаж аккуратный, все полки на месте.	t	2026-12-20 07:15:00+00
5	\N	1	Денис	4	Угловая кухня с фрезеровкой, техника встроенная. Немного задержали доставку, но результат отличный.	t	2026-12-21 04:05:00+00
\.

-- ------------------------------------------------------------
-- Данные: roles
-- ------------------------------------------------------------
COPY public.roles (id, code, title) FROM stdin;
1	admin	Администратор
2	manager	Менеджер по работе с клиентами
3	master	Мастер-замерщик / технолог
4	client	Клиент
\.

-- ------------------------------------------------------------
-- Данные: services
-- ------------------------------------------------------------
COPY public.services (id, slug, title, description, price_from, duration, is_active, created_at) FROM stdin;
1	kuhni-na-zakaz	Кухни на заказ	Индивидуальный дизайн, фасады МДФ (матовая мята, эмаль, дерево), столешницы Egger, фурнитура Blum/Hettich/GTV.	154800.00	от 21 рабочего дня	t	2026-12-21 11:35:04.950325+00
2	shkafy-kupe	Шкафы-купе на заказ	Встроенные и корпусные шкафы-купе с зеркальными и распашными фасадами, наполнение по проекту.	45000.00	от 21 рабочего дня	t	2026-12-21 11:35:04.950325+00
3	garderobnye	Гардеробные на заказ	Гардеробные комнаты с наполнением: штанги, полки, ящики, обувницы.	70000.00	от 21 рабочего дня	t	2026-12-21 11:35:04.950325+00
4	korpusnaya-mebel	Корпусная мебель для квартиры и дома	Изготовление корпусной мебели по единым стандартам качества для всей квартиры.	30000.00	от 21 рабочего дня	t	2026-12-21 11:35:04.950325+00
5	stoleshnicy-kvarc	Столешницы из кварца	Столешницы из искусственного кварцевого камня с замером и монтажом.	9500.00	от 7 дней	t	2026-12-21 11:35:04.950325+00
6	dizayn-proekt	Дизайн-проект и 3D-визуализация	Индивидуальный проект по предварительным размерам за 24 часа, 3 ценовых варианта.	0.00	24 часа	t	2026-12-21 11:35:04.950325+00
7	zamershik	Выезд замерщика по Тюмени	Точный замер на объекте, проверка технологом, схемы коммуникаций.	0.00	по договорённости	t	2026-12-21 11:35:04.950325+00
\.

-- ------------------------------------------------------------
-- Данные: users
-- ------------------------------------------------------------
COPY public.users (id, role_id, full_name, email, phone, password_hash, is_active, created_at) FROM stdin;
1	1	Калинина Кристина Александровна	admin@mebellaba.local	+79000000001	$2b$10$demoHashAdmin000000000000000000000000000000000000	t	2026-12-21 11:35:04.950325+00
2	2	Ольга Смирнова	manager@mebellaba.local	+79000000002	$2b$10$demoHashManager0000000000000000000000000000000000	t	2026-12-21 11:35:04.950325+00
3	3	Дмитрий Ковалёв	master.bga@mebellaba.local	+79000000003	$2b$10$demoHashMaster00000000000000000000000000000000000	t	2026-12-21 11:35:04.950325+00
4	3	Владимир Лебедев	master.sw@mebellaba.local	+79000000004	$2b$10$demoHashMaster00000000000000000000000000000000000	t	2026-12-21 11:35:04.950325+00
5	4	Вероника	client@example.com	+79000000005	$2b$10$demoHashClient00000000000000000000000000000000000	t	2026-12-21 11:35:04.950325+00
\.

-- ------------------------------------------------------------
-- Значения последовательностей
-- ------------------------------------------------------------
SELECT pg_catalog.setval('public.promotions_id_seq', 5, true);
SELECT pg_catalog.setval('public.request_statuses_id_seq', 4, true);
SELECT pg_catalog.setval('public.requests_id_seq', 5, true);
SELECT pg_catalog.setval('public.reviews_id_seq', 5, true);
SELECT pg_catalog.setval('public.roles_id_seq', 4, true);
SELECT pg_catalog.setval('public.services_id_seq', 7, true);
SELECT pg_catalog.setval('public.users_id_seq', 5, true);

-- ------------------------------------------------------------
-- Первичные ключи и уникальные ограничения
-- ------------------------------------------------------------
ALTER TABLE ONLY public.promotions ADD CONSTRAINT promotions_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.request_statuses ADD CONSTRAINT request_statuses_code_key UNIQUE (code);
ALTER TABLE ONLY public.request_statuses ADD CONSTRAINT request_statuses_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.requests ADD CONSTRAINT requests_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.reviews ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.roles ADD CONSTRAINT roles_code_key UNIQUE (code);
ALTER TABLE ONLY public.roles ADD CONSTRAINT roles_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.services ADD CONSTRAINT services_pkey PRIMARY KEY (id);
ALTER TABLE ONLY public.services ADD CONSTRAINT services_slug_key UNIQUE (slug);
ALTER TABLE ONLY public.users ADD CONSTRAINT users_email_key UNIQUE (email);
ALTER TABLE ONLY public.users ADD CONSTRAINT users_pkey PRIMARY KEY (id);

-- ------------------------------------------------------------
-- Индексы
-- ------------------------------------------------------------
CREATE INDEX idx_promotions_active ON public.promotions USING btree (is_active);
CREATE INDEX idx_requests_created_at ON public.requests USING btree (created_at DESC);
CREATE INDEX idx_requests_master_id ON public.requests USING btree (assigned_master_id);
CREATE INDEX idx_requests_phone ON public.requests USING btree (phone);
CREATE INDEX idx_requests_status_id ON public.requests USING btree (status_id);
CREATE INDEX idx_reviews_published ON public.reviews USING btree (is_published);
CREATE INDEX idx_reviews_service_id ON public.reviews USING btree (service_id);
CREATE INDEX idx_services_active ON public.services USING btree (is_active);
CREATE INDEX idx_users_role_id ON public.users USING btree (role_id);

-- ------------------------------------------------------------
-- Внешние ключи
-- ------------------------------------------------------------
ALTER TABLE ONLY public.requests ADD CONSTRAINT requests_assigned_master_id_fkey FOREIGN KEY (assigned_master_id) REFERENCES public.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY public.requests ADD CONSTRAINT requests_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id) ON DELETE SET NULL;
ALTER TABLE ONLY public.requests ADD CONSTRAINT requests_status_id_fkey FOREIGN KEY (status_id) REFERENCES public.request_statuses(id) ON DELETE RESTRICT;
ALTER TABLE ONLY public.requests ADD CONSTRAINT requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY public.reviews ADD CONSTRAINT reviews_service_id_fkey FOREIGN KEY (service_id) REFERENCES public.services(id) ON DELETE SET NULL;
ALTER TABLE ONLY public.reviews ADD CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY public.users ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE RESTRICT;

--
-- PostgreSQL database dump complete
--
