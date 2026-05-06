--
-- PostgreSQL database dump
--

\restrict 2DgX39eUNeJNrUFxah9z3E8Cmugu3DOiVA7wpESZxVYBUG8XzxcxiGyLxgFqXgm

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-05-06 04:26:34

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

--
-- TOC entry 4982 (class 1262 OID 26755)
-- Name: prac; Type: DATABASE; Schema: -; Owner: postgres
--

CREATE DATABASE prac WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


ALTER DATABASE prac OWNER TO postgres;

\unrestrict 2DgX39eUNeJNrUFxah9z3E8Cmugu3DOiVA7wpESZxVYBUG8XzxcxiGyLxgFqXgm
\connect prac
\restrict 2DgX39eUNeJNrUFxah9z3E8Cmugu3DOiVA7wpESZxVYBUG8XzxcxiGyLxgFqXgm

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

--
-- TOC entry 4 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: pg_database_owner
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO pg_database_owner;

--
-- TOC entry 4983 (class 0 OID 0)
-- Dependencies: 4
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: pg_database_owner
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- TOC entry 243 (class 1255 OID 26892)
-- Name: Аудит_инцидентов(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Аудит_инцидентов"() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public."Логи Инцидента" ("ID_Инцидента", "Действие", "Новое_значение", "Дата_изменения", "Пользователь")
        VALUES (NEW."ID_Инцидента", 'СОЗДАНИЕ', NEW."Описание", CURRENT_TIMESTAMP, CURRENT_USER);
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        INSERT INTO public."Логи Инцидента" ("ID_Инцидента", "Действие", "Старое_значение", "Новое_значение", "Дата_изменения", "Пользователь")
        VALUES (NEW."ID_Инцидента", 'ОБНОВЛЕНИЕ', OLD."Описание", NEW."Описание", CURRENT_TIMESTAMP, CURRENT_USER);
        RETURN NEW;
    END IF;
END
$$;


ALTER FUNCTION public."Аудит_инцидентов"() OWNER TO postgres;

--
-- TOC entry 245 (class 1255 OID 26896)
-- Name: Запрет_удаления_инцидента(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Запрет_удаления_инцидента"() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF OLD."Статус" != 'Закрыт' AND OLD."Статус" != 'Завершен' THEN
        RAISE EXCEPTION 'Нельзя удалять инцидент, пока он не закрыт';
    END IF;
    RETURN OLD;
END
$$;


ALTER FUNCTION public."Запрет_удаления_инцидента"() OWNER TO postgres;

--
-- TOC entry 230 (class 1255 OID 26874)
-- Name: Количество_инцидентов_за_период(timestamp without time zone, timestamp without time zone); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Количество_инцидентов_за_период"(p_start timestamp without time zone, p_end timestamp without time zone) RETURNS integer
    LANGUAGE sql
    AS $$
SELECT COUNT(*)
FROM "Инцидент" 
WHERE "Дата_регистрации" BETWEEN p_start AND p_end
$$;


ALTER FUNCTION public."Количество_инцидентов_за_период"(p_start timestamp without time zone, p_end timestamp without time zone) OWNER TO postgres;

--
-- TOC entry 247 (class 1255 OID 27060)
-- Name: Контроль_статуса_уязвимости(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Контроль_статуса_уязвимости"() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (SELECT "Статус_исправления" FROM public."Уязвимость" WHERE "ID_Уязвимости" = NEW."ID_Уязвимости") = 'Исправлено' 
    THEN
        UPDATE public."Уязвимость" SET "Статус_исправления" = 'Повторно открыта' WHERE "ID_Уязвимости" = NEW."ID_Уязвимости";
    END IF;
    RETURN NEW;
END
$$;


ALTER FUNCTION public."Контроль_статуса_уязвимости"() OWNER TO postgres;

--
-- TOC entry 246 (class 1255 OID 27058)
-- Name: Обновление_времени_модификации(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Обновление_времени_модификации"() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.Дата_последнего_изменения = CURRENT_TIMESTAMP;
    RETURN NEW;
END
$$;


ALTER FUNCTION public."Обновление_времени_модификации"() OWNER TO postgres;

--
-- TOC entry 244 (class 1255 OID 26894)
-- Name: Проверка_степени_угрозы(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Проверка_степени_угрозы"() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW."Степень_угрозы" < 1 OR NEW."Степень_угрозы" > 10 THEN
        NEW."Степень_угрозы" = 5;
    END IF;
    RETURN NEW;
END
$$;


ALTER FUNCTION public."Проверка_степени_угрозы"() OWNER TO postgres;

--
-- TOC entry 229 (class 1255 OID 26873)
-- Name: Проверка_уровня_угрозы(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Проверка_уровня_угрозы"(p_id_inc integer) RETURNS boolean
    LANGUAGE sql
    AS $$
SELECT CASE 
    WHEN "Степень_угрозы" BETWEEN 1 AND 10 THEN TRUE 
    ELSE FALSE 
END
FROM public."Инцидент" 
WHERE "ID_Инцидента" = p_id_inc
$$;


ALTER FUNCTION public."Проверка_уровня_угрозы"(p_id_inc integer) OWNER TO postgres;

--
-- TOC entry 228 (class 1255 OID 26872)
-- Name: Средняя_скорость_реагирования(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Средняя_скорость_реагирования"(p_id_emp integer) RETURNS interval
    LANGUAGE sql
    AS $$
SELECT AVG("Дата_закрытия" - "Дата_регистрации") 
FROM public."Инцидент" 
WHERE "ID_Сотрудника" = p_id_emp AND "Дата_закрытия" IS NOT NULL
$$;


ALTER FUNCTION public."Средняя_скорость_реагирования"(p_id_emp integer) OWNER TO postgres;

--
-- TOC entry 231 (class 1255 OID 26875)
-- Name: Топ_уязвимостей_квартала(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public."Топ_уязвимостей_квартала"(p_quarter integer, p_year integer) RETURNS TABLE("Название_уязвимости" character varying, "Частота_использования" integer)
    LANGUAGE sql
    AS $$
SELECT u."Тип_уязвимости", COUNT(iu."ID_Записи")
FROM "Уязвимость" u
JOIN "Использование уязвимости" iu ON u."ID_Уязвимости" = iu."ID_Уязвимости"
WHERE EXTRACT(quarter FROM iu."Дата_подтверждения") = p_quarter AND EXTRACT(YEAR FROM iu."Дата_подтверждения") = p_year
GROUP BY u."Тип_уязвимости"
$$;


ALTER FUNCTION public."Топ_уязвимостей_квартала"(p_quarter integer, p_year integer) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 224 (class 1259 OID 26978)
-- Name: Инцидент; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Инцидент" (
    "ID_Инцидента" integer NOT NULL,
    "Номер" character varying(30) NOT NULL,
    "Дата_регистрации" timestamp without time zone NOT NULL,
    "Степень_угрозы" integer NOT NULL,
    "Статус" character varying(30) NOT NULL,
    "Описание" text NOT NULL,
    "ID_Меры" integer NOT NULL,
    "ID_ИсточникаИнц" integer NOT NULL,
    "ID_Сотрудника" integer,
    "Дата_закрытия" timestamp without time zone,
    "Дата_последнего_изменения" timestamp without time zone
);


ALTER TABLE public."Инцидент" OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 27008)
-- Name: Использование уязвимости; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Использование уязвимости" (
    "ID_Записи" integer CONSTRAINT "Использование уязви_ID_Записи_not_null" NOT NULL,
    "ID_Инцидента" integer CONSTRAINT "Использование уя_ID_Инцидента_not_null" NOT NULL,
    "ID_Уязвимости" integer CONSTRAINT "Использование у_ID_Уязвимости_not_null" NOT NULL,
    "Дата_подтверждения" timestamp without time zone CONSTRAINT "Использование _Дата_подтверж_not_null" NOT NULL,
    "Статус_использования" character varying(50) CONSTRAINT "Использование _Статус_исполь_not_null" NOT NULL,
    "Детали" text CONSTRAINT "Использование уязвимо_Детали_not_null" NOT NULL
);


ALTER TABLE public."Использование уязвимости" OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 26928)
-- Name: Источник инцидента; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Источник инцидента" (
    "ID_ИсточникаИнц" integer CONSTRAINT "Источник инцид_ID_ИсточникаИн_not_null" NOT NULL,
    "Наименование" character varying(100) CONSTRAINT "Источник инциде_Наименование_not_null" NOT NULL,
    "Тип_источника" character varying(50) CONSTRAINT "Источник инцид_Тип_источника_not_null" NOT NULL,
    "Описание" text NOT NULL
);


ALTER TABLE public."Источник инцидента" OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 26939)
-- Name: Источник уязвимости; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Источник уязвимости" (
    "ID_ИсточникаУязв" integer CONSTRAINT "Источник уязви_ID_ИсточникаУя_not_null" NOT NULL,
    "Наименование" character varying(100) CONSTRAINT "Источник уязвим_Наименование_not_null" NOT NULL,
    "Тип_источника" character varying(50) CONSTRAINT "Источник уязви_Тип_источника_not_null" NOT NULL,
    "Описание" text NOT NULL
);


ALTER TABLE public."Источник уязвимости" OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 27042)
-- Name: Логи Инцидента; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Логи Инцидента" (
    "ID_Лога" integer NOT NULL,
    "ID_Инцидента" integer,
    "Действие" character varying(50),
    "Старое_значение" text,
    "Новое_значение" text,
    "Дата_изменения" timestamp without time zone,
    "Пользователь" character varying(100)
);


ALTER TABLE public."Логи Инцидента" OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 27041)
-- Name: Логи Инцидента_ID_Лога_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public."Логи Инцидента_ID_Лога_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public."Логи Инцидента_ID_Лога_seq" OWNER TO postgres;

--
-- TOC entry 4984 (class 0 OID 0)
-- Dependencies: 226
-- Name: Логи Инцидента_ID_Лога_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public."Логи Инцидента_ID_Лога_seq" OWNED BY public."Логи Инцидента"."ID_Лога";


--
-- TOC entry 219 (class 1259 OID 26915)
-- Name: Мера реагирования; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Мера реагирования" (
    "ID_Меры" integer NOT NULL,
    "Наименование" character varying(150) CONSTRAINT "Мера реагирован_Наименование_not_null" NOT NULL,
    "Тип_меры" character varying(50) NOT NULL,
    "Описание" text NOT NULL,
    "Срок_выполнения" date CONSTRAINT "Мера реагирова_Срок_выполнен_not_null" NOT NULL,
    "Дата_выполнения" timestamp without time zone,
    "Дата_создания" timestamp without time zone CONSTRAINT "Мера реагирова_Дата_создания_not_null" NOT NULL
);


ALTER TABLE public."Мера реагирования" OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 26950)
-- Name: Сотрудник; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Сотрудник" (
    "ID_Сотрудника" integer NOT NULL,
    "Фамилия" character varying(60) NOT NULL,
    "Имя" character varying(40) NOT NULL,
    "Отчество" character varying(40),
    "Должность" character varying(100) NOT NULL,
    "Телефон" character varying(20) NOT NULL,
    "Электронная_почта" character varying(50) NOT NULL,
    "Дата_приема" date NOT NULL
);


ALTER TABLE public."Сотрудник" OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 26962)
-- Name: Уязвимость; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Уязвимость" (
    "ID_Уязвимости" integer NOT NULL,
    "Тип_уязвимости" character varying(100) NOT NULL,
    "Версия_ПО" character varying(50),
    "Статус_исправления" character varying(30) CONSTRAINT "Уязвимость_Статус_исправлени_not_null" NOT NULL,
    "Степень_критичности" integer CONSTRAINT "Уязвимость_Степень_критичнос_not_null" NOT NULL,
    "Дата_обнаружения" date NOT NULL,
    "ID_ИсточникаУязв" integer NOT NULL,
    "Дата_последнего_изменения" timestamp without time zone
);


ALTER TABLE public."Уязвимость" OWNER TO postgres;

--
-- TOC entry 4792 (class 2604 OID 27045)
-- Name: Логи Инцидента ID_Лога; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Логи Инцидента" ALTER COLUMN "ID_Лога" SET DEFAULT nextval('public."Логи Инцидента_ID_Лога_seq"'::regclass);


--
-- TOC entry 4973 (class 0 OID 26978)
-- Dependencies: 224
-- Data for Name: Инцидент; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Инцидент" ("ID_Инцидента", "Номер", "Дата_регистрации", "Степень_угрозы", "Статус", "Описание", "ID_Меры", "ID_ИсточникаИнц", "ID_Сотрудника", "Дата_закрытия", "Дата_последнего_изменения") FROM stdin;
1	INC-2026-001	2026-05-10 09:45:00	9	В работе	Несанкционированная попытка записи в coil-регистры ПЛК управления задвижками трубопровода	1	1	1	\N	\N
2	INC-2026-002	2026-05-11 10:15:00	5	Закрыт	Попытка входа на АРМ оператора конвейерной линии с учетными данными уволенного сотрудника	2	9	2	2026-05-11 12:00:00	\N
4	INC-2026-004	2026-05-12 11:30:00	7	Закрыт	Массовые попытки подбора пароля (brute-force) к SSH-порту магистрального промышленного коммутатора	4	4	7	2026-05-12 15:00:00	\N
5	INC-2026-005	2026-05-13 08:00:00	8	Закрыт	Широковещательный шторм (Broadcast storm), вызвавший зависание ПЛК в цехе №2	5	6	4	2026-05-13 10:00:00	\N
6	INC-2026-006	2026-05-14 16:00:00	9	Закрыт	Подключение неавторизованного 4G-модема к инженерной станции АСУ ТП в обход FireWall	8	5	3	2026-05-14 18:00:00	\N
7	INC-2026-007	2026-05-15 10:00:00	10	Открыт	Изменение уставок температурного режима в плавильной печи с неизвестного IP-адреса	3	1	1	\N	\N
8	INC-2026-008	2026-05-16 14:15:00	9	Закрыт	Срабатывание KICS: обнаружена попытка запуска шифровальщика WannaCry на АРМ диспетчера	9	5	10	2026-05-16 19:00:00	\N
9	INC-2026-009	2026-05-17 09:30:00	8	В работе	Потеря телеметрии с удаленной газораспределительной станции (ГРС) на 15 минут	7	7	7	\N	\N
10	INC-2026-010	2026-05-18 22:00:00	7	Закрыт	Обнаружение постороннего ноутбука, физически подключенного к шкафу автоматики (ШУА)	10	10	9	2026-05-18 23:30:00	\N
999	INC-TEST-1	2026-05-05 18:33:21.800127	8	Открыт	Обновленное описание инцидента	1	1	\N	\N	\N
9199	INC-TEST-1	2026-05-05 18:36:20.34166	8	Открыт	Обновленное описание инцидента	1	1	\N	\N	\N
19	INC-TEST-1	2026-05-05 18:55:14.702688	8	Открыт	Обновленное описание инцидента	1	1	\N	\N	\N
48	НЕКТ	2026-05-05 18:56:14.605277	5	Открыт	Тест угрозы	1	1	\N	\N	\N
488	НЕКТ	2026-05-05 18:56:24.407427	5	Открыт	Тест угрозы	1	1	\N	\N	\N
777	ВЗРЫВ	2026-05-06 01:43:42.791414	8	Открыт	ТестО	1	1	\N	\N	\N
33	ВЗРЫВ	2026-05-06 01:46:28.563488	8	Открыт	НОВОЕ	1	1	\N	\N	\N
3	INC-2026-003	2026-05-12 08:00:00	5	В работе	Внезапная остановка электродвигателя дымососа из-за сбоя в промышленной сети Profibus	6	2	5	\N	2026-05-06 03:56:42.967232
\.


--
-- TOC entry 4974 (class 0 OID 27008)
-- Dependencies: 225
-- Data for Name: Использование уязвимости; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Использование уязвимости" ("ID_Записи", "ID_Инцидента", "ID_Уязвимости", "Дата_подтверждения", "Статус_использования", "Детали") FROM stdin;
1	1	6	2026-05-10 11:00:00	Подтверждено	Злоумышленник прошел через открытый порт 502 из IT-сети и отправил команду Force Multiple Coils
2	3	5	2026-05-12 09:30:00	Расследуется	Анализ трафика PT ISIM показал отправку malformed-пакетов IEC 104, вызвавших отказ ПЛК
3	2	8	2026-05-11 10:45:00	Отклонено	Связи с устаревшей ОС нет. Произошла организационная ошибка: IT-отдел не заблокировал УЗ в AD
4	4	3	2026-05-12 12:00:00	Подтверждено	Попытки входа осуществлялись ботнетом с использованием словарных заводских паролей
5	5	9	2026-05-13 09:00:00	Подтверждено	ARP-spoofing атака на сегмент OPC DA привела к закольцовыванию трафика и шторму
6	6	10	2026-05-14 16:30:00	Отклонено	Сотрудник нарушил регламент (подключил личный модем). Эксплуатация FTP-уязвимости не подтверждена
7	7	1	2026-05-15 11:00:00	Подтверждено	Эксплуатация RCE (CVE-2022-XXXXX) позволила запустить shell-скрипт на ПЛК и сбить уставки
8	9	2	2026-05-17 10:00:00	Расследуется	Перехват открытого трафика Modbus TCP позволил злоумышленникам провести Replay-атаку (подмену телеметрии)
9	10	4	2026-05-18 22:30:00	Отклонено	Нарушитель физически вскрыл замок на шкафу КИПиА, программный обход аутентификации SCADA не применялся
10	8	8	2026-05-16 15:00:00	Подтверждено	Использование необновленной ОС Windows 7 позволило червю распространиться по уязвимости SMBv1 (EternalBlue)
101	2	3	2026-05-05 18:53:38.478575	Подтверждено	Снова использовали пароль по умолчанию
13	1	3	2026-05-06 04:03:54.719387	Подтверждено	Повторное выявление в ходе эксплуатации
\.


--
-- TOC entry 4969 (class 0 OID 26928)
-- Dependencies: 220
-- Data for Name: Источник инцидента; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Источник инцидента" ("ID_ИсточникаИнц", "Наименование", "Тип_источника", "Описание") FROM stdin;
1	Система PT ISIM	Программно-аппаратный	Система глубокого анализа промышленного трафика (PT Industrial Security Incident Manager)
2	Сервер MasterSCADA (Журнал алармов)	Программный	Встроенные средства мониторинга технологических процессов на верхнем уровне АСУ ТП
3	Служба безопасности (СЭБиР)	Человеческий фактор	Служба экономической безопасности и режима (патрулирование производственной площадки)
4	MaxPatrol SIEM	Программный	Система централизованного сбора и корреляции событий безопасности IT/OT сети
5	KICS for Nodes на АРМ	Программный	Средство защиты конечных точек промышленной сети (Kaspersky Industrial)
6	Промышленный Firewall UserGate	Программно-аппаратный	Межсетевой экран, сегментирующий корпоративную сеть и технологическую сеть завода
7	Система Historian (СМТП)	Программный	Сервер долговременного хранения технологических параметров (архив трендов)
8	Докладная записка мастера цеха	Человеческий фактор	Письменное заявление сменного мастера цеха горячей прокатки о нештатном поведении станка
9	Журнал аудита контроллера домена OT	Программный	Локальные логи безопасности Active Directory технологического сегмента
10	СКУД PERCo в кроссовой	Аппаратный	Система контроля и управления доступом в помещение со шкафами автоматики (ШУА)
\.


--
-- TOC entry 4970 (class 0 OID 26939)
-- Dependencies: 221
-- Data for Name: Источник уязвимости; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Источник уязвимости" ("ID_ИсточникаУязв", "Наименование", "Тип_источника", "Описание") FROM stdin;
1	Бюллетень ГосСОПКА (НКЦКИ)	Внешний	Бюллетень угроз Национального координационного центра для субъектов КИИ
2	Отчет внутренней комиссии ИБ	Внутренний	Акт по результатам планового аудита информационной безопасности АСУ ТП завода
3	Security Advisory от Siemens ProductCERT	Внешний	Официальное уведомление об уязвимостях в оборудовании линейки SIMATIC
4	Банк данных угроз (БДУ) ФСТЭК	Внешний	Регуляторный банк данных угроз безопасности информации ФСТЭК России
5	Уведомление от ОЦКА	Внешний	Рассылка от Отраслевого центра компетенций ИБ по аналогичным предприятиям
6	Отчет Red Team (Пентест)	Внешний	Результаты инструментального тестирования на проникновение в инфраструктуру завода
7	Статический анализ кода (SAST)	Внутренний	Анализ исходного кода самописных коннекторов интеграции ERP и MES систем
8	Отчет сканера MaxPatrol 8	Внутренний	Автоматизированный отчет сканера уязвимостей по IT-сегменту предприятия
9	Информационное письмо Минпромторга	Внешний	Директива регулятора о необходимости устранения критической уязвимости
10	Отчет Kaspersky ICS CERT	Внешний	Публикация исследователей кибербезопасности о новой APT-группировке, атакующей промышленность
\.


--
-- TOC entry 4976 (class 0 OID 27042)
-- Dependencies: 227
-- Data for Name: Логи Инцидента; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Логи Инцидента" ("ID_Лога", "ID_Инцидента", "Действие", "Старое_значение", "Новое_значение", "Дата_изменения", "Пользователь") FROM stdin;
1	9199	СОЗДАНИЕ	\N	Тестовый инцидент	2026-05-05 18:36:20.34166	postgres
2	9199	ОБНОВЛЕНИЕ	Тестовый инцидент	Обновленное описание инцидента	2026-05-05 18:36:20.34166	postgres
5	19	СОЗДАНИЕ	\N	Тест	2026-05-05 18:55:14.702688	postgres
6	19	ОБНОВЛЕНИЕ	Тест	Обновленное описание инцидента	2026-05-05 18:55:14.702688	postgres
7	48	СОЗДАНИЕ	\N	Тест угрозы	2026-05-05 18:56:14.605277	postgres
8	488	СОЗДАНИЕ	\N	Тест угрозы	2026-05-05 18:56:24.407427	postgres
36	777	СОЗДАНИЕ	\N	ТестО	2026-05-06 01:43:42.791414	postgres
38	33	СОЗДАНИЕ	\N	ТестО	2026-05-06 01:46:28.563488	postgres
39	33	ОБНОВЛЕНИЕ	ТестО	НОВОЕ	2026-05-06 01:46:28.563488	postgres
40	3	ОБНОВЛЕНИЕ	Внезапная остановка электродвигателя дымососа из-за сбоя в промышленной сети Profibus	Внезапная остановка электродвигателя дымососа из-за сбоя в промышленной сети Profibus	2026-05-06 03:56:42.967232	postgres
\.


--
-- TOC entry 4968 (class 0 OID 26915)
-- Dependencies: 219
-- Data for Name: Мера реагирования; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Мера реагирования" ("ID_Меры", "Наименование", "Тип_меры", "Описание", "Срок_выполнения", "Дата_выполнения", "Дата_создания") FROM stdin;
1	Физическая изоляция ПЛК	Техническая	Отключение патч-кордов контроллеров Siemens S7-1500 от магистрального коммутатора цеха	2026-05-15	\N	2026-05-10 10:00:00
2	Блокировка УЗ оператора ЦПУ	Организационная	Блокировка учетной записи оператора центрального пульта управления прокатным станом в AD	2026-05-11	2026-05-11 11:30:00	2026-05-11 11:00:00
3	Перепрошивка контроллеров	Техническая	Установка критического патча безопасности на ПЛК Schneider Electric Modicon M580	2026-05-20	\N	2026-05-05 09:00:00
4	Ротация паролей в системе PAM	Организационная	Смена паролей сервисных инженеров АСУ ТП в системе управления привилегированным доступом	2026-05-12	2026-05-12 14:00:00	2026-05-12 12:00:00
5	Перезагрузка коммутатора Moxa	Техническая	Экстренная перезагрузка промышленного коммутатора Moxa EDS-510E для сброса ARP-таблицы	2026-05-13	2026-05-13 08:15:00	2026-05-13 08:10:00
6	Перевод печи в Safe State	Организационная	Перевод дуговой плавильной печи №3 в безопасный режим сбросом питания во избежание аварии	2026-05-14	2026-05-14 16:20:00	2026-05-14 16:15:00
7	Переход на резервный радиоканал	Техническая	Перевод передачи телеметрии расходомеров с оптоволокна на резервный радиоканал (VHF)	2026-05-16	\N	2026-05-15 09:00:00
8	Опломбирование USB-портов	Техническая	Аппаратная блокировка портов и применение политик Kaspersky Industrial CyberSecurity на АРМ HMI	2026-05-17	2026-05-16 18:00:00	2026-05-16 10:00:00
9	Принудительное антивирусное сканирование	Техническая	Полное сканирование АРМ инженера КИПиА с помощью KICS for Nodes	2026-05-18	\N	2026-05-17 11:00:00
10	Отзыв VPN-сертификата подрядчика	Организационная	Аннулирование цифрового сертификата удаленного доступа для ООО "ПромАвтоматика"	2026-05-19	2026-05-18 10:00:00	2026-05-18 09:30:00
\.


--
-- TOC entry 4971 (class 0 OID 26950)
-- Dependencies: 222
-- Data for Name: Сотрудник; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Сотрудник" ("ID_Сотрудника", "Фамилия", "Имя", "Отчество", "Должность", "Телефон", "Электронная_почта", "Дата_приема") FROM stdin;
1	Глок	Данил	Сергеевич	Инженер по защите информации АСУ ТП	+7(999)123-45-67	glok.d@factory.local	2025-09-01
2	Иванов	Иван	Иванович	Главный энергетик завода	+7(999)765-43-21	ivanov.i@factory.local	2020-03-15
3	Смирнова	Елена	Викторовна	Оператор центрального пульта управления (ЦПУ)	+7(999)000-11-22	smirnova.e@factory.local	2022-11-10
4	Петров	Алексей	Николаевич	Слесарь КИПиА 6-го разряда	+7(999)111-22-33	petrov.a@factory.local	2019-05-20
5	Сидоров	Михаил	Андреевич	Начальник цеха горячей прокатки	+7(999)222-33-44	sidorov.m@factory.local	2015-08-01
6	Козлова	Анна	Игоревна	Диспетчер ПДО	+7(999)333-44-55	kozlova.a@factory.local	2021-02-15
7	Морозов	Дмитрий	Сергеевич	Ведущий инженер-программист АСУ ТП	+7(999)444-55-66	morozov.d@factory.local	2023-01-10
8	Волкова	Мария	Александровна	Оператор станков с ЧПУ	+7(999)555-66-77	volkova.m@factory.local	2024-04-12
9	Лебедев	Сергей	Владимирович	Электромонтер по ремонту электрооборудования	+7(999)666-77-88	lebedev.s@factory.local	2022-09-05
10	Новиков	Павел	Юрьевич	Руководитель службы промышленной безопасности	+7(999)777-88-99	novikov.p@factory.local	2018-11-01
\.


--
-- TOC entry 4972 (class 0 OID 26962)
-- Dependencies: 223
-- Data for Name: Уязвимость; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Уязвимость" ("ID_Уязвимости", "Тип_уязвимости", "Версия_ПО", "Статус_исправления", "Степень_критичности", "Дата_обнаружения", "ID_ИсточникаУязв", "Дата_последнего_изменения") FROM stdin;
2	Передача команд управления задвижками в открытом виде (Modbus TCP)	Все версии	Открыто	8	2026-05-01	2	2026-05-02 11:30:00
4	BDU:2023-XXXXX Обход аутентификации в MasterSCADA	v3.12	Открыто	10	2026-04-25	4	2026-04-26 14:00:00
5	Уязвимость типа DoS в стеке протокола IEC 60870-5-104	v2.0	В процессе	8	2026-05-02	5	2026-05-03 16:45:00
6	Незащищенный доступ к порту 502 из IT-сегмента	N/A	Исправлено	9	2026-02-10	6	2026-03-01 12:00:00
7	Хранение ключей шифрования радиомодема в открытом виде	v1.5	Открыто	10	2026-05-05	7	2026-05-06 08:30:00
8	Использование устаревшей ОС Windows 7 на инженерной станции	Win7 SP1	Открыто	6	2026-01-15	8	2026-01-20 15:20:00
9	Возможность MITM-атаки на протокол OPC DA	v2.0	Исправлено	9	2026-05-10	2	2026-05-12 17:00:00
10	Path Traversal в FTP-сервере промышленного маршрутизатора	v1.0.4	В процессе	10	2026-05-18	10	2026-05-19 10:10:00
1	CVE-2022-XXXXX RCE в веб-интерфейсе ПЛК S7-1200	v4.5.0	В процессе	10	2026-04-20	3	2026-05-05 18:47:00.249666
3	Использование инженерного пароля по умолчанию на HMI-панели Weintek	v1.0	Повторно открыта	7	2026-03-15	1	2026-05-05 18:53:38.478575
\.


--
-- TOC entry 4985 (class 0 OID 0)
-- Dependencies: 226
-- Name: Логи Инцидента_ID_Лога_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public."Логи Инцидента_ID_Лога_seq"', 40, true);


--
-- TOC entry 4804 (class 2606 OID 26992)
-- Name: Инцидент Инцидент_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "Инцидент_pkey" PRIMARY KEY ("ID_Инцидента");


--
-- TOC entry 4806 (class 2606 OID 27020)
-- Name: Использование уязвимости Использование_уязвимости_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Использование уязвимости"
    ADD CONSTRAINT "Использование_уязвимости_pkey" PRIMARY KEY ("ID_Записи");


--
-- TOC entry 4796 (class 2606 OID 26938)
-- Name: Источник инцидента Источник_инцидента_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Источник инцидента"
    ADD CONSTRAINT "Источник_инцидента_pkey" PRIMARY KEY ("ID_ИсточникаИнц");


--
-- TOC entry 4798 (class 2606 OID 26949)
-- Name: Источник уязвимости Источник_уязвимости_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Источник уязвимости"
    ADD CONSTRAINT "Источник_уязвимости_pkey" PRIMARY KEY ("ID_ИсточникаУязв");


--
-- TOC entry 4808 (class 2606 OID 27050)
-- Name: Логи Инцидента Логи Инцидента_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Логи Инцидента"
    ADD CONSTRAINT "Логи Инцидента_pkey" PRIMARY KEY ("ID_Лога");


--
-- TOC entry 4794 (class 2606 OID 26927)
-- Name: Мера реагирования Мера_реагирования_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Мера реагирования"
    ADD CONSTRAINT "Мера_реагирования_pkey" PRIMARY KEY ("ID_Меры");


--
-- TOC entry 4800 (class 2606 OID 26961)
-- Name: Сотрудник Сотрудник_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Сотрудник"
    ADD CONSTRAINT "Сотрудник_pkey" PRIMARY KEY ("ID_Сотрудника");


--
-- TOC entry 4802 (class 2606 OID 26972)
-- Name: Уязвимость Уязвимость_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Уязвимость"
    ADD CONSTRAINT "Уязвимость_pkey" PRIMARY KEY ("ID_Уязвимости");


--
-- TOC entry 4816 (class 2620 OID 27054)
-- Name: Инцидент SAFE_от_удаления_инцидентов; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "SAFE_от_удаления_инцидентов" BEFORE DELETE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public."Запрет_удаления_инцидента"();


--
-- TOC entry 4817 (class 2620 OID 27066)
-- Name: Инцидент Авто_последняя_модификация; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "Авто_последняя_модификация" BEFORE UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public."Обновление_времени_модификации"();


--
-- TOC entry 4815 (class 2620 OID 27059)
-- Name: Уязвимость Авто_последняя_модификация; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "Авто_последняя_модификация" BEFORE UPDATE ON public."Уязвимость" FOR EACH ROW EXECUTE FUNCTION public."Обновление_времени_модификации"();


--
-- TOC entry 4818 (class 2620 OID 27052)
-- Name: Инцидент Ограничение_степени_угрозы; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "Ограничение_степени_угрозы" BEFORE INSERT OR UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public."Проверка_степени_угрозы"();


--
-- TOC entry 4820 (class 2620 OID 27061)
-- Name: Использование уязвимости Проверка_актуальности_уязвимости; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "Проверка_актуальности_уязвимости" BEFORE INSERT ON public."Использование уязвимости" FOR EACH ROW EXECUTE FUNCTION public."Контроль_статуса_уязвимости"();


--
-- TOC entry 4819 (class 2620 OID 27051)
-- Name: Инцидент Триггер_аудита_инцидентов; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER "Триггер_аудита_инцидентов" AFTER INSERT OR UPDATE ON public."Инцидент" FOR EACH ROW EXECUTE FUNCTION public."Аудит_инцидентов"();


--
-- TOC entry 4810 (class 2606 OID 26998)
-- Name: Инцидент FK_Инцидент_ИсточникИнц; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "FK_Инцидент_ИсточникИнц" FOREIGN KEY ("ID_ИсточникаИнц") REFERENCES public."Источник инцидента"("ID_ИсточникаИнц");


--
-- TOC entry 4811 (class 2606 OID 26993)
-- Name: Инцидент FK_Инцидент_Мера; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "FK_Инцидент_Мера" FOREIGN KEY ("ID_Меры") REFERENCES public."Мера реагирования"("ID_Меры");


--
-- TOC entry 4812 (class 2606 OID 27003)
-- Name: Инцидент FK_Инцидент_Сотрудник; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Инцидент"
    ADD CONSTRAINT "FK_Инцидент_Сотрудник" FOREIGN KEY ("ID_Сотрудника") REFERENCES public."Сотрудник"("ID_Сотрудника");


--
-- TOC entry 4813 (class 2606 OID 27021)
-- Name: Использование уязвимости FK_Использование_Инцидент; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Использование уязвимости"
    ADD CONSTRAINT "FK_Использование_Инцидент" FOREIGN KEY ("ID_Инцидента") REFERENCES public."Инцидент"("ID_Инцидента");


--
-- TOC entry 4814 (class 2606 OID 27026)
-- Name: Использование уязвимости FK_Использование_Уязвимость; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Использование уязвимости"
    ADD CONSTRAINT "FK_Использование_Уязвимость" FOREIGN KEY ("ID_Уязвимости") REFERENCES public."Уязвимость"("ID_Уязвимости");


--
-- TOC entry 4809 (class 2606 OID 26973)
-- Name: Уязвимость FK_Уязвимость_ИсточникУязв; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Уязвимость"
    ADD CONSTRAINT "FK_Уязвимость_ИсточникУязв" FOREIGN KEY ("ID_ИсточникаУязв") REFERENCES public."Источник уязвимости"("ID_ИсточникаУязв");


-- Completed on 2026-05-06 04:26:35

--
-- PostgreSQL database dump complete
--

\unrestrict 2DgX39eUNeJNrUFxah9z3E8Cmugu3DOiVA7wpESZxVYBUG8XzxcxiGyLxgFqXgm

