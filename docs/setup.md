# Local development setup

The quickest way on Windows is `start.bat` in the project root: it checks for Python and
Node.js, creates `.env`, installs everything and starts the app. `stop.bat` stops it.
The steps below do the same by hand, on any operating system.

## Prerequisites

- Python 3.11 or newer
- Node.js 20 or newer
- PostgreSQL 14+ (optional for local development; SQLite is used by default)

## 1. Configure the environment

```bash
cp .env.example .env
```

Set `JWT_SECRET_KEY` to a random value (the API refuses to start with a weak secret):

```bash
python -c "import secrets; print(secrets.token_urlsafe(64))"
```

Set `ENCRYPTION_KEYS` so teachers can store AI provider keys (AES-256-GCM, 32-byte key):

```bash
python -c "import os,base64; print('k1:' + base64.b64encode(os.urandom(32)).decode())"
```

To rotate, put the new key first and keep the old one after it (`k2:...,k1:...`).

To use PostgreSQL, set for example
`DATABASE_URL=postgresql+psycopg://gradepilot:password@localhost:5432/gradepilot`.

## 2. Backend

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate    macOS/Linux: source .venv/bin/activate
pip install -r requirements-dev.txt --extra-index-url https://download.pytorch.org/whl/cpu
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

On Windows, if `pip` fails with a hint about **long path support**, the repository sits in a
folder whose path is too long for some PyTorch files. Clone it into a shorter folder (for
example `C:\dev\GradePilot-AI`) or
[enable long paths](https://pip.pypa.io/warnings/enable-long-paths), then run the install again.

Interactive API documentation is served at <http://localhost:8000/api/docs>
(disabled when `ENVIRONMENT=production`).

Start the background worker in a second terminal (it reads and marks scripts):

```bash
celery -A app.tasks.celery_app worker --loglevel=info              # Linux / macOS
celery -A app.tasks.celery_app worker --loglevel=info --pool=solo  # Windows
```

Without `CELERY_BROKER_URL` the worker uses a local SQLite broker; in production point it
at Redis (`CELERY_BROKER_URL=redis://localhost:6379/0`).

Create the first administrator (the password is prompted for, never passed as an argument):

```bash
python -m app.cli create-admin --email admin@your-institution.edu --name "System Admin"
```

## 3. Frontend

```bash
cd frontend
npm install
npm run dev
```

Open <http://localhost:5173>. The Vite dev server proxies `/api` to the backend, so the
refresh-token cookie stays same-origin.

## Running tests

```bash
# Backend
cd backend
pytest

# Frontend
cd frontend
npm test
npm run lint
npm run typecheck
```

The test suites need no external services and no API keys.

The backend suite runs on SQLite by default. To run the same tests against PostgreSQL,
point `TEST_DATABASE_URL` at an **empty** database (it is migrated, then cleaned after each test):

```bash
TEST_DATABASE_URL=postgresql+psycopg://user:password@localhost:5432/gradepilot_test pytest
```
