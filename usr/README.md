# JobMap

JobMap is a modern, cross-platform job discovery portal with an interactive map, AI-powered company enrichment, and secure role-based access control.

## Architecture

- **Frontend:** Flutter (Mobile, Web, Desktop) utilizing `flutter_map` with clustering (`flutter_map_marker_cluster`) and a smart jitter algorithm for precise location dispersal.
- **Backend:** Node.js (Express), Sequelize ORM, PostgreSQL database.
- **AI/Automation:** Integrated safe execution routes for CrewAI scrapers, isolated via `child_process.spawn` to prevent RCE vulnerabilities.
- **Authentication:** JWT / Firebase Auth structure built into secure models.

## Repository Structure

- `/lib/` - Flutter source code. `main.dart` points to the `JobsMapScreen`.
- `/backend/` - Node.js Express server, Sequelize database models, and safe scraper controllers.

## Setup Instructions

### Backend (Node.js)

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. Set up environment variables:
   Copy `.env.example` to `.env` and configure your PostgreSQL and Firebase settings.
   ```bash
   cp .env.example .env
   ```
4. Start the server:
   ```bash
   npm start
   ```

### Frontend (Flutter)

1. Navigate to the root directory and get dependencies:
   ```bash
   flutter pub get
   ```
2. Run the application on your target device (iOS, Android, or Web):
   ```bash
   flutter run -d chrome
   ```

## Security Best Practices Built-in
- **No Raw Shell Execution:** Remote code execution risks are minimized by passing arguments safely to external modules using `spawn` rather than `exec`.
- **Relational Integrity:** Cascading deletes and explicit foreign key definitions in Sequelize ensure orphaned data is never left in the database.
- **Role-based Data Models:** Differentiates `Admin`, `Employer`, and `JobSeeker` natively inside the database.

---

### CouldAI

This application was generated with [CouldAI](https://could.ai), an AI app builder for cross-platform apps that turns prompts into real native iOS, Android, Web, and Desktop apps with autonomous AI agents that architect, build, test, deploy, and iterate production-ready applications.
