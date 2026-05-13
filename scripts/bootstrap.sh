#!/usr/bin/env bash
set -euo pipefail

cp .env.example .env || true
docker compose up -d postgres redis
cd apps/api
npm install
npx prisma generate
npx prisma migrate dev
npm run seed
cd ../mobile
flutter pub get
