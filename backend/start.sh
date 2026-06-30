#!/usr/bin/env bash
# start.sh — sets up venv and starts the ThriftScan backend
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Create venv if it doesn't exist
if [ ! -d ".venv" ]; then
  echo "Creating virtual environment..."
  python3 -m venv .venv
fi

source .venv/bin/activate

echo "Installing / updating dependencies..."
pip install -q -r requirements.txt

if [ ! -f ".env" ]; then
  echo ""
  echo "⚠️  No .env file found. Copy .env.example and add your OpenAI key:"
  echo "    cp .env.example .env"
  echo "    # then edit .env and set OPENAI_API_KEY=sk-..."
  echo ""
  exit 1
fi

echo ""
echo "Starting ThriftScan backend..."
echo "In the iOS app → Settings → Backend base URL → http://localhost:8080"
echo ""
python3 server.py
