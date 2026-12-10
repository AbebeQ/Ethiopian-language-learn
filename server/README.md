# Ethiopian Languages API

NestJS API backed by PostgreSQL through Prisma. PostgreSQL stores user accounts, profiles, progress, content, chats, and profile images. Email/password accounts use bcrypt hashes and API-issued JWTs. Lessons are seeded from `../assets/lesson_data/lessons.json`.

## Setup

1. Copy `.env.example` to `.env` and set `DATABASE_URL`, `PORT`, and a private random `JWT_SECRET` of at least 32 characters. The local `.env` is ignored by git.
2. Ensure PostgreSQL is running and the `Eth_lan` database exists.
3. Run `npm install`, then `npm run db:setup`. Schema sync is additive for the existing `learners` and `completed_lessons` tables; review the Prisma schema before applying it to any other database.
4. Start the API with `npm run start:dev`.

The API listens on port `3001` by default. Routes are under `/api`: `POST /auth/register`, `POST /auth/login`, `GET /health`, `GET /lessons`, protected `/users`, `/chats`, `/content`, and `/progress` routes.

### Importing legacy Firebase data

The runtime app no longer uses Firebase. To import the old `DataBase` documents only, configure Google Application Default Credentials and `FIREBASE_PROJECT_ID`, then run `npm run db:import-content`; this does not touch accounts or chats. For a full one-time import, also set `FIREBASE_STORAGE_BUCKET` and run `npm run db:import-firestore`. That importer copies profiles, content, chat history, and profile images into PostgreSQL, and prints one random claim code per imported account. Deliver each code to its owner through a trusted channel; they enter it during registration to attach their imported profile and set a PostgreSQL password. Existing Firebase password hashes cannot be exported.

For Flutter on a physical device, pass a reachable host with `--dart-define=API_BASE_URL=http://<host>:3001`. Android emulators use `10.0.2.2` automatically.