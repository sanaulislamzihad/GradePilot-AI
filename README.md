<div align="center">

<img src="frontend/public/favicon.svg" alt="GradePilot AI logo" width="72" height="72">

# GradePilot AI

**AI-assisted examination script evaluation: rubric-based, evidence-backed, teacher-approved.**

*Smarter checking. Fairer grading. Faster feedback.*

[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![React](https://img.shields.io/badge/React_19-20232A?logo=react&logoColor=61DAFB)](https://react.dev/)
[![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Docker](https://img.shields.io/badge/Docker_Compose-2496ED?logo=docker&logoColor=white)](docs/deployment.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

[Features](#features) · [How it works](#how-it-works) · [Screenshots](#screenshots) · [Quick start](#quick-start) · [Documentation](#documentation)

<img src="docs/screenshots/teacher-dashboard.png" alt="GradePilot AI teacher dashboard" width="900">

</div>

---

## Overview

Marking written exams is slow, and consistency suffers when hundreds of scripts are checked by
hand. **GradePilot AI** reads students' answer scripts (typed PDFs, scans or phone photos), marks
every answer against a rubric the teacher has approved, and explains each mark with quotes from
the student's own answer. A second, independent model audits the marking, and local tools check
mathematics and semantic similarity.

**The teacher always has the final say.** AI marks are suggestions. Nothing reaches a student
until the teacher reviews it, adjusts it where needed and publishes the result.

## Features

**For teachers**
- **Exam builder:** upload a question paper (PDF, DOCX or scan); questions and marks are extracted
  automatically, and sub-questions, mark allocation, model answers and marking rubrics can all be edited.
- **AI drafting:** draft model answers and rubrics with AI, always saved as unapproved drafts.
- **Shareable exams:** publish with a link and QR code; deadlines, attempt limits and file rules.
- **Automatic marking:** each answer is scored criterion by criterion, with evidence quotes,
  missing concepts and feedback.
- **Independent verification:** a second model reviews every mark; disagreements are flagged, never averaged.
- **Review workspace:** override any criterion, comment, approve, reopen or send a script back for re-marking,
  with a full change history.
- **Results and analytics:** release modes, one-click publishing, PDF reports, CSV export,
  score distributions, weakest questions and common missing concepts.

**For students**
- Submit one PDF or several page photos from any device, with upload checks and attempt tracking.
- See question-wise marks, criterion feedback and what to improve, and download the result as a PDF.

**Platform**
- **Bring your own key:** Gemini, OpenAI, Claude, DeepSeek, Groq, OpenRouter or any OpenAI-compatible
  endpoint; keys are encrypted with AES-256-GCM and never sent back to the browser.
- **Works without an API key:** SymPy maths checks and Sentence Transformers similarity run locally on the CPU.
- **Secure by default:** role-based access, rotating refresh tokens, rate limits, strict upload
  validation, a production configuration guard and security headers.

## How it works

```mermaid
flowchart LR
    A[Question paper] --> B[Questions, marks,<br/>model answers, rubric]
    B -->|teacher approves| C[Published exam]
    C --> D[Student uploads<br/>answer script]
    D --> E[Answer extraction<br/>text layer or OCR]
    E --> F[Rubric-based<br/>AI evaluation]
    F --> G[Independent verifier<br/>+ SymPy + similarity]
    G --> H[Teacher review<br/>and approval]
    H --> I[Published result<br/>and analytics]
```

1. **Prepare.** The teacher uploads a question paper. GradePilot AI extracts questions and marks,
   and the teacher completes the model answers and a rubric for every question. An exam cannot be
   published until every mark is allocated and every rubric is approved.
2. **Extract.** A student's script is read from the PDF text layer, or by an OCR model for scans and
   photos (with image clean-up). Low-confidence reading is sent to the teacher to confirm first.
3. **Evaluate.** Each answer is marked against the approved rubric only. The model must quote
   evidence from the answer for every mark, and the backend validates every score and recomputes
   every total. Student text is treated strictly as data, which protects against prompt injection.
4. **Verify.** A second model audits each mark. SymPy checks mathematical working, and a local
   similarity model compares the answer with the model answer. Disagreements and doubts become flags.
5. **Review.** The teacher sees flagged scripts first, adjusts marks, and approves.
6. **Publish.** Approved results are released as fixed snapshots. Students see their marks and
   feedback, and teachers see class analytics built from approved marks only.

**Design principles:** AI suggests and the teacher decides · every mark needs evidence · examiners
are never averaged · uncertain cases go to a human · no claim of perfect accuracy.

## Screenshots

| Exam builder: rubrics | Teacher review with evidence |
|:---:|:---:|
| <img src="docs/screenshots/exam-rubrics.png" alt="Rubric editor" width="420"> | <img src="docs/screenshots/teacher-review.png" alt="Review panel with evidence quotes" width="420"> |
| **Class analytics** | **Result publishing** |
| <img src="docs/screenshots/analytics.png" alt="Analytics dashboard" width="420"> | <img src="docs/screenshots/results.png" alt="Results and release settings" width="420"> |
| **Student result** | **Bring your own AI key** |
| <img src="docs/screenshots/student-result.png" alt="Student result page" width="420"> | <img src="docs/screenshots/ai-settings.png" alt="AI provider settings" width="420"> |

<details>
<summary>More screenshots</summary>

| Landing page | Mobile result view |
|:---:|:---:|
| <img src="docs/screenshots/landing.png" alt="Landing page" width="560"> | <img src="docs/screenshots/student-result-mobile.png" alt="Mobile result" width="200"> |

</details>

## Tech stack

| Layer | Technologies |
|---|---|
| **Frontend** | React 19, TypeScript, Vite, Tailwind CSS v4, React Router, React Hook Form, Zod, Radix UI |
| **Backend** | Python 3.11, FastAPI, Pydantic v2, SQLAlchemy 2.0, Alembic |
| **AI** | Gemini, OpenAI, Anthropic Claude, DeepSeek, Groq, OpenRouter, OpenAI-compatible endpoints |
| **Local analysis** | SymPy, Sentence Transformers (all-MiniLM-L6-v2), OpenCV, PyMuPDF |
| **Data and jobs** | PostgreSQL (SQLite for development), Celery, Redis |
| **Security** | Argon2id, JWT and rotating refresh tokens, AES-256-GCM key encryption |
| **Delivery** | Docker Compose, nginx, pytest, Vitest |

## Quick start

### Windows: one click

```bat
start.bat
```

`start.bat` checks for Python 3.11+ and Node.js 20+ (and offers to install them with winget), creates
`.env` with generated secrets, installs dependencies, applies migrations, starts the API, worker and
web app, and opens <http://localhost:5173>. Run `stop.bat` to stop everything.

### Docker

```bash
cp .env.example .env    # set JWT_SECRET_KEY, ENCRYPTION_KEYS and POSTGRES_PASSWORD
docker compose up -d --build
```

The app runs at <http://localhost:8080> with PostgreSQL, Redis, the API, a worker and nginx.
See the [deployment guide](docs/deployment.md) for HTTPS, backups and scaling.

### Manual setup

Step-by-step instructions for macOS, Linux and Windows are in [docs/setup.md](docs/setup.md).

### First steps

1. Create an administrator from the `backend` folder:
   `.venv\Scripts\python -m app.cli create-admin --email you@example.edu --name "Your Name"`
   (on macOS and Linux use `.venv/bin/python`).
2. Sign up as a **teacher**, open **AI Settings** and connect a provider key (Gemini has a free tier).
3. Create an exam, approve the rubrics, publish it and share the link with students.
4. Review AI marks under **AI Evaluation**, then publish them from **Results**.

## Testing

```bash
cd backend && pytest            # 221 tests; set TEST_DATABASE_URL to run them on PostgreSQL
cd frontend && npm test         # 41 tests, plus: npm run lint, npm run typecheck
```

No API keys or external services are needed: AI providers are mocked. The backend suite passes on
both SQLite and PostgreSQL 16.

## Documentation

| Document | Contents |
|---|---|
| [docs/setup.md](docs/setup.md) | Manual installation, configuration and running the tests |
| [docs/architecture.md](docs/architecture.md) | Project layout, each workflow in detail, security model, API reference |
| [docs/deployment.md](docs/deployment.md) | Docker Compose, HTTPS, proxies, upgrades, backups, key rotation |
| [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md) | Feature status by development phase |

## Project status

All seven development phases are implemented and tested: foundation, exam management, student
submission, AI integration, advanced evaluation, results and analytics, and production readiness.
One item is still open: the Docker images have not yet been built and run on a machine with Docker.
See [PROJECT_PROGRESS.md](PROJECT_PROGRESS.md) for details.

## Contributing

Issues and pull requests are welcome. Please run the backend and frontend test suites before
opening a pull request, and use [Conventional Commits](https://www.conventionalcommits.org/) for messages.

## License

Released under the [MIT License](LICENSE). Copyright © 2026 Sanaul Islam Zihad.
