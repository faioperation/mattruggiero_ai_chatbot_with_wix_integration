#!/bin/sh
set -e

echo "=== Real Estate AI Valuation API Starting ==="

# Check critical environment variables
if [ -z "$OPENAI_API_KEY" ]; then
    echo "⚠️ WARNING: OPENAI_API_KEY environment variable is not set."
fi

if [ -z "$RAW_DATA_API_URL" ]; then
    echo "❌ ERROR: RAW_DATA_API_URL environment variable is required."
    exit 1
fi

if [ -z "$CLEAN_DATA_POST_URL" ]; then
    # Compatibility check (some files refer to CLEAN_DATA_POST_API_URL or CLEAN_DATA_POST_URL)
    if [ -n "$CLEAN_DATA_POST_API_URL" ]; then
        echo "ℹ️ Using CLEAN_DATA_POST_API_URL as CLEAN_DATA_POST_URL"
        export CLEAN_DATA_POST_URL="$CLEAN_DATA_POST_API_URL"
    else
        echo "❌ ERROR: CLEAN_DATA_POST_URL environment variable is required."
        exit 1
    fi
fi

# Set default port if not provided
PORT=${PORT:-8000}

echo "🚀 Launching FastAPI application on port $PORT..."
exec uvicorn app.main:app --host 0.0.0.0 --port "$PORT" --no-access-log
