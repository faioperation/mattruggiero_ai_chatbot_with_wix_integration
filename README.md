# 🏠 Real Estate AI Valuation API

> **AI-powered Comparative Market Analysis (CMA) backend** — integrates with Wix frontends to deliver professional property valuations using MLS data, distance-based weighting, and OpenAI summaries.

[![Python 3.11+](https://img.shields.io/badge/Python-3.11+-blue)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.110+-green)](https://fastapi.tiangolo.com/)
[![Docker](https://img.shields.io/badge/Docker-Ready-blue)](https://www.docker.com/)
[![OpenAI](https://img.shields.io/badge/OpenAI-GPT--4o--mini-orange)](https://platform.openai.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Folder Structure](#folder-structure)
- [Prerequisites](#prerequisites)
- [Environment Setup](#environment-setup)
- [Run Locally (Without Docker)](#run-locally-without-docker)
- [Run With Docker](#run-with-docker)
- [Production Deployment](#production-deployment)
- [API Reference](#api-reference)
- [AI & Valuation Methodology](#ai--valuation-methodology)
- [Security](#security)
- [Performance & Caching](#performance--caching)
- [Monitoring & Health Checks](#monitoring--health-checks)
- [Troubleshooting](#troubleshooting)
- [Improvement Roadmap](#improvement-roadmap)
- [Known Issues](#known-issues)
- [Contributing](#contributing)

---

## Project Overview

The **Real Estate AI Valuation API** is a Python FastAPI backend that provides intelligent, market-driven property valuations to a connected Wix frontend. When a homeowner submits property details on a Wix form, this API:

1. Geocodes the submitted address.
2. Fetches live MLS (Multiple Listing Service) data from a Wix database.
3. Selects nearby, comparable sold properties within a **1-mile radius**.
4. Applies **distance-based weighted averaging** to calculate a realistic price range.
5. Calls **OpenAI GPT-4o-mini** to generate a professional, client-ready CMA summary.
6. Saves all results back to the Wix database and returns a structured response.

This project is production-ready, containerized, and deployed behind an Nginx reverse proxy.

---

## Features

| Feature | Description |
|---|---|
| 🏘️ **1-Mile Radius Comparables** | Filters nearby sold properties using the Haversine formula |
| ⚖️ **Distance-Based Weighting** | Closest properties have the most influence on price |
| 🤖 **AI-Powered Summaries** | GPT-4o-mini generates professional, client-facing CMA reports |
| 🌐 **Wix Integration** | Reads raw MLS data from and writes results back to Wix databases |
| 🗺️ **Auto-Geocoding** | Uses MLSGrid API or free OpenStreetMap Nominatim as fallback |
| ♻️ **Intelligent Caching** | MLS dataset cached in-memory for 1 hour to minimize API calls |
| 🔒 **NC/SC Cross-State Support** | Handles properties across multiple states |
| 💊 **Health Check Endpoint** | Ready for UptimeRobot and Docker health checks |
| 🐳 **Fully Dockerized** | Multi-stage build, non-root user, Nginx reverse proxy |

---

## Architecture

```text
                    +------------------+
                    |  Wix Frontend    |
                    |  (Property Form) |
                    +--------+---------+
                             |  HTTPS POST /api/run-valuation
                             |
                    +--------v---------+
                    |  Nginx Reverse   |
                    |  Proxy + SSL     |
                    +--------+---------+
                             |
                    +--------v---------+
                    |  FastAPI Service |
                    |  (Docker - api)  |
                    +--------+---------+
            ________|________|________
           |                         |
   +-------v------+      +-----------v------+
   |  Wix RAW DB  |      |  OpenAI API      |
   |  (MLS Data)  |      |  (GPT-4o-mini)   |
   +--------------+      +------------------+
           |
   +-------v------+
   |  Wix Clean   |
   |  Database    |
   +--------------+
```

**Full data flow:**
1. Request → Nginx → FastAPI
2. FastAPI geocodes address (MLSGrid → Nominatim fallback)
3. FastAPI fetches MLS data (in-memory cache)
4. Comparable selection + distance-weighted price calculation
5. OpenAI generates CMA summary
6. Results saved to Wix → response sent back to Wix frontend

---

## Tech Stack

| Category | Technology |
|---|---|
| **Language** | Python 3.11+ |
| **Framework** | FastAPI |
| **Server** | Uvicorn (ASGI) |
| **AI** | OpenAI GPT-4o-mini |
| **Geocoding** | MLSGrid API, OpenStreetMap Nominatim |
| **Data Validation** | Pydantic v2 |
| **External HTTP** | `requests` |
| **Configuration** | python-dotenv |
| **Reverse Proxy** | Nginx (Alpine) |
| **Containerization** | Docker + Docker Compose |

---

## Folder Structure

```text
project_30_AI_Chatbot_with_WIX_Integration/
│
├── ai-codebase/                # All application source code
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py             # FastAPI entry point and CORS config
│   │   ├── api/
│   │   │   └── run_valuation.py  # /api/run-valuation endpoint
│   │   ├── ai/
│   │   │   └── prompt_builder.py # Builds prompts for OpenAI
│   │   ├── compliance/
│   │   │   └── output_cleaner.py # MLS field name normalization
│   │   ├── config/
│   │   │   └── settings.py       # Loads environment variables
│   │   ├── models/
│   │   │   └── subject_property.py # Pydantic property model + auto-geocode
│   │   └── services/
│   │       ├── __init__.py
│   │       ├── ai_service.py           # Legacy (deprecated)
│   │       ├── backend_poster.py       # Post results to Wix database
│   │       ├── comparable_selector.py  # Filter + weight comparables
│   │       ├── feature_builder.py      # Weighted price calculation
│   │       ├── local_price_analyzer.py # Local analysis utilities
│   │       ├── mls_service.py          # Fetch + cache MLS dataset
│   │       ├── mlsgrid_geocode.py      # MLSGrid geocode API client
│   │       ├── openai_price_analyzer.py # Alternative OpenAI analyzer
│   │       └── openai_service.py       # OpenAI API summary generation
│   │
│   ├── .env.example            # Environment variable template
│   ├── .gitignore
│   ├── requirements.txt
│   └── README.md
│
├── Dockerfile                  # Multi-stage production Docker image
├── docker-compose.yml          # Base Compose configuration
├── docker-compose.dev.yml      # Development overrides (hot reload)
├── docker-compose.prod.yml     # Production overrides (limits, logging)
├── docker-entrypoint.sh        # Startup script with env validation
├── nginx.conf                  # Nginx reverse proxy config
├── .dockerignore               # Files excluded from Docker build context
└── README.md                   # This file
```

---

## Prerequisites

- Python 3.11+ (for local development)
- Docker 24.0+ and Docker Compose v2 (for containerized development/production)
- An OpenAI API Key with access to `gpt-4o-mini`
- Access to a Wix project with the MLS data collection and clean data endpoint
- (Optional) A valid MLSGrid API Token

---

## Environment Setup

Copy the environment template and populate all required values:
```bash
cp ai-codebase/.env.example .env
```

Edit `.env` (place in project root for Docker, or inside `ai-codebase/` for local):

```ini
# Application Mode
ENV=production
PORT=8000

# Required: OpenAI Integration
OPENAI_API_KEY=sk-...your-key-here...

# Required: Wix Integration Endpoints
RAW_DATA_API_URL=https://your-wix-site.wix.com/_functions/mlsrawdata
CLEAN_DATA_POST_URL=https://your-wix-site.wix.com/_functions/mlspostdata

# Optional: MLSGrid Geocoding (falls back to Nominatim if not set)
MLSGRID_ACCESS_TOKEN=your-mlsgrid-token-here
```

> **Never commit your `.env` file.** It is already excluded in `.gitignore`.

---

## Run Locally (Without Docker)

```bash
# 1. Navigate to the source code
cd ai-codebase

# 2. Create and activate a virtual environment
python -m venv venv
source venv/bin/activate       # macOS/Linux
# venv\Scripts\activate        # Windows

# 3. Install dependencies
pip install -r requirements.txt

# 4. Set up environment
cp .env.example .env
# Edit .env with real values

# 5. Start the server
python app/main.py
```

API will be available at: `http://localhost:8000`
Interactive docs at: `http://localhost:8000/docs`

---

## Run With Docker

### Development (Hot-Reload)
```bash
# Copy env file to project root
cp ai-codebase/.env.example .env

# Start with reload enabled
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

API available at `http://localhost:8000`.

### Production (Nginx + FastAPI)
```bash
# Start production stack
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

# View logs
docker compose logs -f

# Verify health
curl http://localhost/health
```

API available at `http://localhost` (via Nginx on port 80).

---

## Production Deployment

### On Ubuntu VPS

```bash
# 1. Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh && sh get-docker.sh

# 2. Install Certbot (for SSL)
sudo apt install certbot python3-certbot-nginx

# 3. Clone the project
git clone <your-repo-url> /var/www/real-estate-api
cd /var/www/real-estate-api

# 4. Configure environment
cp ai-codebase/.env.example .env
nano .env   # Fill in real values

# 5. Deploy
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

# 6. Get SSL Certificate
sudo certbot --nginx -d yourdomain.com
```

### Firewall Rules (UFW)
```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

---

## API Reference

### `GET /`
Returns service status, version, and available endpoints.

**Response:**
```json
{
  "status": "online",
  "service": "Real Estate AI Valuation API",
  "version": "2.0.0",
  "endpoints": {
    "health": "/health",
    "valuation": "/api/run-valuation",
    "docs": "/docs"
  }
}
```

---

### `GET /health`
Health check for Docker, UptimeRobot, and load balancers.

**Response:**
```json
{
  "status": "healthy",
  "cors": "enabled",
  "api_version": "2.0.0"
}
```

---

### `POST /api/run-valuation`
Core valuation endpoint. Accepts property details and returns a price estimate and AI summary.

**Request Body:**
```json
{
  "address": "510 Martha Ave",
  "city": "Charlotte",
  "state": "NC",
  "zip_code": "28202",
  "bedrooms": 3,
  "bathrooms": 2,
  "square_footage": 1169,
  "year_built": 1981,
  "condition_score": 5,
  "user_notes": "Recently renovated kitchen",
  "email": "client@example.com"
}
```

**Request Fields:**

| Field | Type | Required | Constraints |
|---|---|---|---|
| `address` | string | ✅ | Full street address |
| `city` | string | ✅ | City name |
| `state` | string | ✅ | 2-letter state code (NC, SC) |
| `zip_code` | string | ✅ | 5-digit ZIP code |
| `bedrooms` | int | ✅ | > 0 |
| `bathrooms` | float | ✅ | > 0 |
| `square_footage` | int | ✅ | > 100 |
| `year_built` | int | ✅ | 1800 – 2100 |
| `condition_score` | int | ✅ | 1 – 10 |
| `user_notes` | string | ❌ | Optional comments |
| `email` | string (email) | ✅ | Valid email format |

**Success Response (200):**
```json
{
  "success": true,
  "itemId": "abc123-wix-item-id",
  "price_min": 285000,
  "price_max": 335000
}
```

**Error Responses:**

| Status | Reason |
|---|---|
| 422 | Invalid input validation |
| 500 | Internal server error |
| 502 | Wix API or OpenAI error |
| 504 | External service timeout |

---

## AI & Valuation Methodology

### Comparable Selection Criteria
- **City**: Exact match required.
- **Bedrooms**: ±1 bedroom.
- **Bathrooms**: ±1 bathroom.
- **Square Footage**: ±25% of subject property.
- **Year Built**: ±20 years.
- **Status**: `"Closed"` sales only.
- **Distance**: Within **1 mile** using Haversine formula.

### Distance-Based Weight System
| Distance | Weight |
|---|---|
| < 0.1 miles | 10.0 (very close — immediate neighbors) |
| < 0.25 miles | 8.0 (close — same block) |
| < 0.5 miles | 6.0 (nearby — walking distance) |
| < 0.75 miles | 4.0 (moderate — short drive) |
| ≤ 1.0 miles | 2.0 (far — edge of radius) |

### Condition Score Adjustment
The condition score (1–10) adjusts the weighted average price:
```
Condition Multiplier = 1 + ((condition_score - 5) * 0.03)
```
- Score 8 → +9% adjustment
- Score 5 → 0% adjustment (baseline)
- Score 3 → -6% adjustment

### Price Confidence Interval
Final price range = ±8% around the condition-adjusted estimate (industry standard).

---

## Security

- **No Hardcoded Secrets**: All API keys are loaded from environment variables.
- **Non-Root Docker User**: App runs as `appuser` (UID 10001) inside container.
- **Nginx Rate Limiting**: 10 req/s per IP with burst handling.
- **Security Headers**: X-Frame-Options, X-Content-Type-Options, CSP via Nginx.
- **No Privilege Escalation**: `no-new-privileges:true` in production Compose.
- **CORS**: Currently open (`*`). **Restrict to Wix domain in production.**

> ⚠️ **Action Required**: Update `allow_origins=["*"]` in `app/main.py` to your specific Wix domain before production deployment.

---

## Performance & Caching

- **MLS Dataset Cache**: Properties are cached in-memory for **1 hour**, reducing external API calls from N per request to 1 per hour.
- **Memory Optimization**: Properties with extreme prices (< $10K or > $2M) or extreme sizes (< 300 or > 10,000 sqft) are discarded on load, reducing in-memory dataset size.
- **Stale Cache Fallback**: On network errors, the app will serve stale cached data rather than failing.
- **Geocoding**: Uses the MLSGrid API (1 call per request) and falls back to the free Nominatim service.

---

## Monitoring & Health Checks

### Docker Health Check
Defined in `docker-compose.yml` — polls `/health` every 30 seconds.

### UptimeRobot Configuration
- **URL**: `https://yourdomain.com/health`
- **Type**: HTTP
- **Expected Response**: `{"status": "healthy", ...}`
- **Interval**: 5 minutes

### Viewing Logs
```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f api
docker compose logs -f nginx
```

---

## Troubleshooting

| Problem | Solution |
|---|---|
| `RAW_DATA_API_URL missing from environment` | Ensure `.env` is present and `RAW_DATA_API_URL` is set |
| `No comparables found` | The property city may have no matching data in the MLS dataset. Try a different city or loosen filters |
| `OPENAI_API_KEY is missing` | Add your OpenAI key to `.env` |
| Container won't start | Run `docker compose config` to validate compose files |
| `504 Timeout` | Wix or OpenAI API took too long. Retry request |
| Geocoding always falls back to Nominatim | Set a valid `MLSGRID_ACCESS_TOKEN` in `.env` |

---

## Improvement Roadmap

### 🔐 Security
- [ ] Restrict CORS to specific Wix origin domains.
- [ ] Add an API key authentication header (`X-API-KEY`) for public endpoint protection.
- [ ] Rotate the MLSGrid API token and store in a secrets manager (AWS Secrets Manager, HashiCorp Vault).

### ⚡ Performance
- [ ] Replace synchronous `requests` library with `httpx` for async HTTP calls.
- [ ] Refactor endpoint from `def` to `async def` to fully leverage FastAPI's async capabilities.
- [ ] Add a Redis cache layer to share the MLS dataset across multiple app instances (for horizontal scaling).

### 🏗️ Architecture
- [ ] Add a `/cache/status` endpoint to expose in-memory cache metadata.
- [ ] Implement a `/cache/clear` admin endpoint (protected by auth).
- [ ] Add unit tests for `ComparableSelector`, `FeatureBuilder`, and `PromptBuilder`.
- [ ] Remove dead code in `ai_service.py` (deprecated `attach_condition_score`).

### 🛠️ DevOps
- [ ] Add a CI/CD pipeline (GitHub Actions) for automated testing and Docker builds.
- [ ] Implement centralized logging (ELK Stack or Sentry).
- [ ] Add APM monitoring (Datadog or New Relic) for response time tracking.

---

## Known Issues

| Issue | Impact | Workaround |
|---|---|---|
| `CORS allow_origins=["*"]` | Medium — Any origin can call the API | Restrict to Wix domain in production |
| Synchronous HTTP calls | Medium — Blocks thread under high load | Use `httpx` + `async def` (see roadmap) |
| In-memory cache is not shared across replicas | Low — Only matters when scaling > 1 instance | Use Redis for distributed caching |
| `openai_price_analyzer.py` is unused | Low — Dead code | Remove or integrate into main flow |

---

## Contributing

1. Fork the repository.
2. Create a feature branch: `git checkout -b feature/my-new-feature`.
3. Commit changes: `git commit -am 'Add some feature'`.
4. Push to the branch: `git push origin feature/my-new-feature`.
5. Submit a Pull Request.

---

*Built with ❤️ for real estate professionals.*
