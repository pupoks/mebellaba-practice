# Учебная практика ПМ.09 (УП.09.01), занятие 2 — «Реальные сайты бизнеса в Тюмени»

**Тема:** кухни и корпусная мебель на заказ в Тюмени  
**Студент:** Калинина Кристина Александровна, группа ИСиП-23-9-1  
**Преподаватель:** Иоганнес Игоревич Миллер  
**Объект аудита:** сайт «М.Лаб» — https://mebellaba.ru/ (Тюмень)  
**Год:** 2026

---

## Что сделано

- Аудит сайта mebellaba.ru: главная, блоки «Услуги», «Проекты», «Процесс», «Вопросы и ответы», «Акции», «Наши клиенты», robots.txt, sitemap.xml. Найдено 10 проблемных мест.
- Семантическое ядро: 20 запросов с привязкой к Тюмени, 4 кластера, карта релевантности «кластер → страница → H1». Частотности — экспертные оценки (Вордстат был недоступен из-за капчи).
- База данных PostgreSQL 18: 7 связанных таблиц (`roles`, `users`, `services`, `request_statuses`, `requests`, `promotions`, `reviews`), индексы, представление `v_requests_full`. Дамп: `database/practice_2days.sql`.
- Адаптивный лендинг (360–1440 px): первый экран, услуги с ценами, акции, проекты, этапы, отзывы, форма заявки, контакты. Исправлены мета-теги, `lang="ru"`, один H1, alt/title у изображений.
- Оптимизация: изображения в WebP, удалены лишние стили. Lighthouse: Performance 72 → 99, SEO 83 → 100.
- Нагрузочный тест: 100 запросов, 10 конкурентных подключений, 0 ошибок.
- Отчёт: `report/Отчет_Учебная_практика_2_Калинина.docx`.

---

## Структура проекта
.
├── database/
│ ├── practice_2days.sql # итоговый SQL-дамп (PostgreSQL 18)
│ └── README.md # описание БД и развёртывание
├── report/
│ ├── audit.md # краткий аудит (10 проблем)
│ ├── semantic_core.md # семантическое ядро и карта релевантности
│ └── screenshots/ # скриншоты Lighthouse и адаптивности
├── site/
│ ├── index.html # прототип лендинга
│ └── assets/style.css # адаптивные стили
├── .gitignore
└── README.md
## Быстрый запуск БД

```bash
docker run -d --name mebellaba-db \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=mebellaba_practice \
  -p 55432:5432 postgres:18-alpine

docker cp database/practice_2days.sql mebellaba-db:/tmp/practice_2days.sql
docker exec mebellaba-db psql -U postgres -d mebellaba_practice \
  -v ON_ERROR_STOP=1 -f /tmp/practice_2days.sql
  SELECT COUNT(*) FROM services;   -- 7
SELECT COUNT(*) FROM requests;   -- 5
SELECT COUNT(*) FROM reviews;    -- 5
SELECT * FROM v_requests_full;
cd site
python -m http.server 3000
# открыть http://localhost:3000