#!/bin/sh

if ! docker compose ps nominatim --status running | grep -q nominatim; then
  echo "FAILED: Nominatim service is not running"
  echo "Start it with: ./run.sh"
  exit 1
fi

NOMINATIM_PORT=$(docker compose port nominatim 8080 | cut -d: -f2)
NOMINATIM_URL="http://localhost:$NOMINATIM_PORT/search?q=Hotels%20in%20Sigulda&format=json"

echo "Nominatim port: $NOMINATIM_PORT"
echo "Testing search endpoint..."
echo ""

RESULT=$(curl -s "$NOMINATIM_URL")

if [ "$RESULT" = "[]" ]; then
  echo "No results found. Applying configuration..."
  echo ""
  docker compose exec nominatim sudo -u nominatim nominatim special-phrases --import-from-wiki --project-dir /nominatim
  echo ""
  echo "Retrying search..."
  RESULT=$(curl -s "$NOMINATIM_URL")
fi

if [ "$RESULT" != "[]" ] && [ -n "$RESULT" ]; then
  echo "SUCCESS: Nominatim is working correctly"
  echo ""
  echo "Sample response (first 300 chars):"
  echo "$RESULT" | head -c 300
  echo ""
  echo ""
  echo "Full response: $NOMINATIM_URL"
else
  echo "FAILED: Nominatim is not returning results"
  echo "Please check the logs: docker compose logs nominatim"
  exit 1
fi
