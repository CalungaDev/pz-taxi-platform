#!/usr/bin/env bash
set -euo pipefail

cd apps/api
npm run lint
npm run test
cd ../mobile
flutter analyze
flutter test
