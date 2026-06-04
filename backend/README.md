# VAULT Backend API

## Setup Instructions

### 1. Create PostgreSQL Database

```bash
psql -U postgres
CREATE DATABASE vault_db;
CREATE USER vault_user WITH PASSWORD 'vault_pass';
GRANT ALL PRIVILEGES ON DATABASE vault_db TO vault_user;
\q
```

### 2. Install Python Dependencies

```bash
cd backend
pip install -r requirements.txt
```

### 3. Configure Environment

Copy `.env.example` to `.env` and update the values:

```bash
cp .env.example .env
```

Edit `.env` with your:
- Database URL
- Secret key (generate a random one)
- Google OAuth credentials (for Google Sign-In)
- SMTP credentials (for email verification)

### 4. Run Database Migrations

```bash
alembic upgrade head
```

Or let SQLAlchemy create tables automatically (already configured in main.py):
```bash
uvicorn app.main:app --reload
```

### 5. Start the Server

```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### 6. Access API Documentation

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## API Endpoints

### Authentication (`/api/v1/auth`)

| Method | Path | Description |
|--------|------|-------------|
| POST | `/auth/signup` | Create new account |
| POST | `/auth/login` | Sign in with email/password |
| POST | `/auth/google` | Sign in/up with Google |
| POST | `/auth/logout` | Logout (invalidate refresh token) |
| POST | `/auth/forgot-password` | Request password reset email |
| POST | `/auth/reset-password` | Reset password with token |
| POST | `/auth/verify-email` | Verify email with token |
| POST | `/auth/refresh-token` | Refresh access token |

### User (`/api/v1/user`)

| Method | Path | Description |
|--------|------|-------------|
| GET | `/user/profile` | Get current user profile |
| PUT | `/user/profile` | Update user profile |

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://vault_user:vault_pass@localhost:5432/vault_db` |
| `SECRET_KEY` | JWT signing secret | - |
| `ALGORITHM` | JWT algorithm | `HS256` |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Access token TTL | `15` |
| `REFRESH_TOKEN_EXPIRE_DAYS` | Refresh token TTL | `30` |
| `GOOGLE_CLIENT_ID` | Google OAuth client ID | - |
| `GOOGLE_CLIENT_SECRET` | Google OAuth client secret | - |
| `FRONTEND_URL` | Frontend URL for CORS | `http://localhost:3000` |
| `SMTP_HOST` | SMTP server host | - |
| `SMTP_PORT` | SMTP server port | `587` |
| `SMTP_USER` | SMTP username | - |
| `SMTP_PASSWORD` | SMTP app password | - |
| `VERIFICATION_TOKEN_EXPIRE_HOURS` | Email verification link TTL | `24` |
| `RESET_TOKEN_EXPIRE_HOURS` | Password reset link TTL | `1` |
