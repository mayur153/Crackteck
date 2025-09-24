---
type: "always_apply"
---

1. Monorepo Architecture

The entire project must be maintained as a monorepo with the following structure:

frontend/ → Flutter + SDUI (Stac package)

backend/ → Laravel + MySQL

infra/ → Docker for containerization and environment management

2. Frontend (Flutter + SDUI)

The frontend is built with Flutter and strictly follows Server-Driven UI (SDUI) principles.

The Stac package
 must be used for rendering SDUI JSON.

All screens and components should be driven by JSON schemas coming from the backend.

Smooth screen transitions and animations are mandatory (no UI jank).

App loading time must be minimized by implementing caching, lazy loading, and local storage where applicable.

3. Backend (Laravel + MySQL)

The backend must be developed using Laravel framework with MySQL as the primary database.

During testing, the app should run on mock data and mock API services.

In production, mock services will be replaced by real Laravel APIs and connected to MySQL.

APIs must be designed to return SDUI-compatible JSON schemas for the frontend.

4. Infrastructure (Docker)

Both backend and frontend must be containerized using Docker.

Separate environments (Development, Testing, Production) should be maintained with proper Docker configurations.

CI/CD pipelines must integrate Docker for automated builds and deployments.

Environment isolation and reproducibility are mandatory.

5. Performance & Robustness

The application must be robust: stable, crash-free, and with proper error handling.

Smooth transitions between screens and components are compulsory (animations like fade, slide, hero transitions).

Minimal loading time is a high priority – caching, data prefetching, and database indexing must be leveraged.

Strict logging and error reporting should be implemented:

Every error must provide cause + stack trace.

Developer-friendly error messages are required.

6. AI Augment Responsibilities

The AI augment must always respect this tech stack and architecture:

Frontend → Flutter with SDUI using Stac

Backend → Laravel with MySQL

Infra → Docker

All generated frontend code must be SDUI-compatible with the Stac package.

All backend references must align with Laravel + MySQL standards.

All infrastructure-related tasks must always use Docker.

Suggestions outside this defined stack (e.g., different frameworks, databases, or infra tools) are not allowed unless explicitly approved by the project owner.