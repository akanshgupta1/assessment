#!/bin/bash
set -e

NAMESPACE="demo"

echo "[INFO] Fetching LoadBalancer service external address..."
APP_SVC=$(kubectl get svc demo-app -n "$NAMESPACE" -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' | awk -F',' '{print $1}')

APP_URL="http://$APP_SVC:8080"
echo "[INFO] Using app endpoint: $APP_URL"

# 1) Health check
echo "[TEST] /healthz"
HTTP_STATUS=$(curl -s -o /dev/null -w '%{http_code}' "$APP_URL/healthz")
if [ "$HTTP_STATUS" != "200" ]; then
  echo "[FAIL] /healthz returned HTTP $HTTP_STATUS"
  exit 1
fi
echo "[PASS] /healthz is healthy"

# 2) POST /orders
echo "[TEST] POST /orders"
RESPONSE=$(curl -s -X POST "$APP_URL/orders" \
  -H "Content-Type: application/json" \
  -d '{"orderId":"123"}')

if ! echo "$RESPONSE" | grep -q '"inserted":true'; then
  echo "[FAIL] POST /orders response unexpected: $RESPONSE"
  exit 1
fi
echo "[PASS] POST /orders inserted record"

# 3) GET /orders/count
echo "[TEST] GET /orders/count"
RESPONSE=$(curl -s "$APP_URL/orders/count")

if ! echo "$RESPONSE" | grep -q '"count":'; then
  echo "[FAIL] GET /orders/count response unexpected: $RESPONSE"
  exit 1
fi
echo "[PASS] GET /orders/count returned: $RESPONSE"

echo "✅ All E2E tests passed successfully"
