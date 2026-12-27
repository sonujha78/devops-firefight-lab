#!/bin/bash
# Lab only: loads 1M rows, shows the slow plan, adds the index, shows the new plan
lxc exec db1 -- su - postgres -c 'psql -d orders' << 'SQL'
DROP INDEX IF EXISTS orders_customer_id_idx;
INSERT INTO orders (customer, amount) SELECT 'load-' || (g % 50000), 10 FROM generate_series(1, 1000000) g;
ANALYZE orders;
EXPLAIN ANALYZE SELECT id, amount FROM orders WHERE customer = 'load-42' ORDER BY id DESC LIMIT 20;
CREATE INDEX CONCURRENTLY orders_customer_id_idx ON orders (customer, id DESC);
EXPLAIN ANALYZE SELECT id, amount FROM orders WHERE customer = 'load-42' ORDER BY id DESC LIMIT 20;
DELETE FROM orders WHERE customer LIKE 'load-%';
SQL
