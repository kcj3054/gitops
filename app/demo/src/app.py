# OTel import가 하나도 없는 평범한 Flask 앱. 계측은 OTel Operator가 Pod를 만들 때 자동으로 넣는다.
import os
import random
import time

import requests
from flask import Flask, jsonify

ROLE = os.environ.get("ROLE", "frontend")
BACKEND_URL = os.environ.get("BACKEND_URL", "http://backend:8080")
# 장애 실험용: backend 지연(ms)과 에러 비율을 환경변수로 조절
SLOW_MS = int(os.environ.get("SLOW_MS", "0"))
ERROR_RATE = float(os.environ.get("ERROR_RATE", "0.05"))

app = Flask(__name__)


@app.get("/order")
def order():
    # frontend → backend 호출. requests 자동 계측이 traceparent 헤더를 넣어 trace가 이어진다
    r = requests.get(f"{BACKEND_URL}/stock", timeout=3)
    return jsonify(frontend="ok", backend=r.status_code), r.status_code


@app.get("/stock")
def stock():
    time.sleep(random.uniform(0.01, 0.08) + SLOW_MS / 1000)
    if random.random() < ERROR_RATE:
        return jsonify(error="out of stock"), 500
    return jsonify(stock=random.randint(0, 100))


@app.get("/health")
def health():
    return "ok"


if __name__ == "__main__":
    # debug/reloader를 켜면 자식 프로세스가 떠서 자동 계측이 빠지므로 끈다
    app.run(host="0.0.0.0", port=8080, debug=False, use_reloader=False)
