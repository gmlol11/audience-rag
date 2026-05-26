# audience-rag

RAG-ассистент для исследования покупательских сегментов в FMCG-категориях.

Выберите сегмент и товарную категорию — ассистент найдёт факты из базы знаний и сформулирует ответ на ваш вопрос, строго опираясь на данные исследований.

## Что умеет

- Хранит профили покупательских сегментов и факты исследований в SQLite
- Отвечает на вопросы через RAG: контекст из БД → YandexGPT
- Работает в режиме fallback без LLM (для локальной разработки и демо)
- React-фронтенд с выбором сегмента, категории и карточками фактов

## Структура проекта

```
segment-rag/
├── backend/
│   ├── app/
│   │   ├── main.py        # FastAPI: все эндпоинты
│   │   ├── models.py      # SQLAlchemy-модели
│   │   ├── database.py    # подключение к БД
│   │   └── llm_client.py  # клиент YandexGPT + fallback
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/
│   └── src/
│       └── App.jsx        # React SPA
├── seed_local.sh          # тестовые данные (8 сегментов, ~50 фактов)
├── .env.example
└── README.md
```

## Быстрый старт

### 1. Бэкенд

```bash
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt

# Настройте переменные окружения (необязательно — без них работает fallback)
cp ../.env.example .env
# Заполните YANDEX_API_KEY и YANDEX_FOLDER_ID в .env

uvicorn app.main:app --reload
# → http://127.0.0.1:8000
```

### 2. Загрузить тестовые данные

```bash
# В корне проекта (бэкенд должен быть запущен)
bash seed_local.sh
```

Загружает 8 сегментов и ~50 фактов по категории «Молоко».

### 3. Фронтенд

```bash
cd frontend
npm install
npm run dev
# → http://localhost:5173
```

### Docker (только бэкенд)

```bash
cd backend
docker build -t audience-rag-backend .
docker run -p 8000:8000 \
  -e YANDEX_API_KEY=... \
  -e YANDEX_FOLDER_ID=... \
  audience-rag-backend
```

## API

| Метод | Путь | Описание |
|-------|------|----------|
| GET | `/segments` | Список сегментов |
| POST | `/segments` | Создать сегмент |
| GET | `/segments/{id}/attributes` | Атрибуты сегмента |
| POST | `/segments/{id}/attributes` | Добавить атрибут |
| GET | `/knowledge-chunks` | Факты (фильтр: `segment_code`, `category_code`, `type`) |
| POST | `/knowledge-chunks` | Добавить факт |
| POST | `/ask` | Задать вопрос (RAG) |
| GET | `/sources` | Источники данных |
| GET | `/health` | Healthcheck |

### Пример запроса /ask

```bash
curl -X POST http://127.0.0.1:8000/ask \
  -H "Content-Type: application/json" \
  -d '{
    "question": "Какие триггеры влияют на покупку молока?",
    "segment_code": "promo_experts",
    "category_code": "milk"
  }'
```

## Переменные окружения

| Переменная | Обязательная | Описание |
|-----------|--------------|----------|
| `YANDEX_API_KEY` | нет | API-ключ YandexGPT |
| `YANDEX_FOLDER_ID` | нет | ID каталога Yandex Cloud |
| `YANDEX_MODEL_URI` | нет | URI модели (по умолчанию `yandexgpt-lite`) |
| `DATABASE_URL` | нет | URL БД (по умолчанию `sqlite:///./audience.db`) |

Без `YANDEX_API_KEY` сервис работает в режиме **fallback**: возвращает факты из БД без обращения к LLM.

## Сегменты в базе

| Код | Название |
|-----|----------|
| `promo_experts` | Промо-эксперты |
| `modern` | Современные |
| `bulk_shoppers` | Закупающиеся |
| `non_family` | Не семейные |
| `traditionalists` | Традиционалисты |
| `comfort_lovers` | Любители комфорта |
| `practical` | Практичные |
| `choosy` | Разборчивые |

## Стек

- **Backend**: Python 3.12, FastAPI, SQLAlchemy, SQLite
- **Frontend**: React 19, Vite
- **LLM**: YandexGPT (через Yandex Cloud Foundation Models API)
