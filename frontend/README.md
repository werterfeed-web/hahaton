# Фронтенд ТГУ (Vue 3 + Vite) под бэкенд `hahaton-main`

Отдельный чистый фронтенд без изменений в бэкенде. Все запросы `/api/*` проксируются через Vite на `http://localhost:3000`.

## Запуск

1. Запустите бэкенд (Rails) на порту `3000`.
2. В папке `tltsu-frontend`:

```bash
npm install
npm run dev
```

## Тестовые аккаунты из `db/seeds.rb`

- Преподаватели: `teacher1` / `demo123`, `teacher2` / `demo123`
- Студенты: `s001` .. `s016`, пароль `demo123`

## Используемые эндпоинты бэкенда

- `POST /api/session`, `DELETE /api/session` (авторизация `Authorization: Token token=...`)
- `POST /api/device` (привязка ECDSA P-256 ключа через Web Crypto API)
- `GET /api/teacher/lessons`
- `GET /api/teacher/lessons/:id/qr`
- `POST /api/marks` (подпись `token|device_id|client_time` в формате 64-byte raw ECDSA SHA-256 Base64)
- `GET /api/demo/clock`, `POST /api/demo/advance`, `POST /api/demo/reset`
