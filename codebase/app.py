from flask import Flask, request, jsonify
from pymongo import MongoClient
import os, time, logging
from datetime import datetime

app = Flask(__name__)

MONGO_URI = os.getenv("MONGO_URI")
DB_NAME = os.getenv("MONGO_DB", "demo-app-db")
COLL = os.getenv("MONGO_COLLECTION", "orders")

# structured single-line JSON logging
logger = logging.getLogger("demo")
handler = logging.StreamHandler()
formatter = logging.Formatter('{"time":"%(asctime)s","level":"%(levelname)s","msg":"%(message)s"}')
handler.setFormatter(formatter)
logger.addHandler(handler)
logger.setLevel(logging.INFO)

def get_db():
    client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=5000)
    return client[DB_NAME]

@app.route("/healthz", methods=["GET"])
def healthz():
    try:
        client = MongoClient(MONGO_URI, serverSelectionTimeoutMS=2000)
        client.admin.command('ping')
        return "", 200
    except Exception as e:
        return "", 503

@app.route("/orders", methods=["POST"])
def create_order():
    start = time.time()
    payload = request.get_json() or {}
    orderId = payload.get("orderId")
    if not orderId:
        return jsonify({"error":"orderId missing"}), 400
    doc = {"orderId": orderId, "ts": datetime.utcnow().isoformat()}
    col = get_db()[COLL]
    result = col.insert_one(doc)
    latency = int((time.time()-start)*1000)
    logger.info(f'{{"method":"POST","path":"/orders","status":201,"latency_ms":{latency}}}')
    return jsonify({"inserted": True, "id": str(result.inserted_id)}), 201

@app.route("/orders/count", methods=["GET"])
def orders_count():
    start = time.time()
    col = get_db()[COLL]
    cnt = col.count_documents({})
    latency = int((time.time()-start)*1000)
    logger.info(f'{{"method":"GET","path":"/orders/count","status":200,"latency_ms":{latency}}}')
    return jsonify({"count": cnt})
