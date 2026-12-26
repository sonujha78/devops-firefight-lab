import json
import logging
import os
import threading
import time
from contextlib import asynccontextmanager

import psycopg
import redis
from fastapi import Depends, FastAPI, HTTPException
from pydantic import BaseModel, Field

log = logging.getLogger("orders")
VERSION = os.getenv("APP_VERSION", "dev")
leaked: list[bytearray] = []


def connect():
    # One connection per request on purpose: used in the connection exhaustion incident
    return psycopg.connect(
        host=os.getenv("DB_HOST", "localhost"),
        dbname=os.getenv("DB_NAME", "orders"),
        user=os.getenv("DB_USER", "orders_app"),
        password=os.getenv("DB_PASSWORD", ""),
        connect_timeout=3,
    )


cache = redis.Redis(
    host=os.getenv("REDIS_HOST", "localhost"),
    password=os.getenv("REDIS_PASSWORD") or None,
    socket_timeout=1,
    socket_connect_timeout=1,
    decode_responses=True,
)


@asynccontextmanager
async def lifespan(_: FastAPI):
    try:
        with connect() as conn:
            # No index on customer on purpose: used in the slow query incident
            conn.execute(
                "CREATE TABLE IF NOT EXISTS orders ("
                "id SERIAL PRIMARY KEY, customer TEXT NOT NULL, amount NUMERIC(10,2) NOT NULL)"
            )
    except psycopg.Error:
        log.exception("database initialisation failed")
    yield


app = FastAPI(title="Orders API", lifespan=lifespan)


class Order(BaseModel):
    customer: str = Field(min_length=1, max_length=100)
    amount: float = Field(gt=0, lt=1_000_000)


@app.get("/health")
def health():
    if os.getenv("FAIL_HEALTH") == "true":  # simulates a bad release
        raise HTTPException(500, "unhealthy")
    return {"status": "ok", "version": VERSION}


@app.get("/ready")
def ready():
    try:
        with connect() as conn:
            conn.execute("SELECT 1")
    except psycopg.Error:
        raise HTTPException(503, "database unavailable")
    return {"status": "ready"}


@app.post("/orders", status_code=201)
def create_order(order: Order):
    with connect() as conn:
        row = conn.execute(
            "INSERT INTO orders (customer, amount) VALUES (%s, %s) RETURNING id",
            (order.customer, order.amount),
        ).fetchone()
    return {"id": row[0]}


@app.get("/orders")
def list_orders(customer: str):
    with connect() as conn:
        rows = conn.execute(
            "SELECT id, amount FROM orders WHERE customer = %s ORDER BY id DESC LIMIT 20",
            (customer,),
        ).fetchall()
    return [{"id": r[0], "amount": float(r[1])} for r in rows]


@app.get("/orders/{order_id}")
def get_order(order_id: int):
    key = f"order:{order_id}"
    try:
        if hit := cache.get(key):
            return json.loads(hit)
    except redis.RedisError:
        log.warning("cache read failed")
    with connect() as conn:
        row = conn.execute(
            "SELECT id, customer, amount FROM orders WHERE id = %s", (order_id,)
        ).fetchone()
    if not row:
        raise HTTPException(404, "order not found")
    result = {"id": row[0], "customer": row[1], "amount": float(row[2])}
    try:
        cache.setex(key, 60, json.dumps(result))
    except redis.RedisError:
        log.warning("cache write failed")
    return result


def chaos_enabled():
    if os.getenv("CHAOS_ENABLED") != "true":
        raise HTTPException(404, "not found")


@app.post("/chaos/leak", dependencies=[Depends(chaos_enabled)])
def leak(mb: int = 50):
    leaked.append(bytearray(b"x" * (mb * 1024 * 1024)))
    return {"leaked_blocks": len(leaked)}


@app.post("/chaos/cpu", dependencies=[Depends(chaos_enabled)])
def burn_cpu(seconds: int = 30):
    end = time.time() + seconds
    while time.time() < end:
        pass
    return {"burned_seconds": seconds}


def hold_connection(seconds: int):
    with connect() as conn:
        conn.execute("SELECT pg_sleep(%s)", (seconds,))


@app.post("/chaos/db-hold", dependencies=[Depends(chaos_enabled)])
def db_hold(count: int = 20, seconds: int = 60):
    for _ in range(count):
        threading.Thread(target=hold_connection, args=(seconds,), daemon=True).start()
    return {"holding": count}
