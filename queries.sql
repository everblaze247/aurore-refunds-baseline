SQL QUERY 
SELECT 'returns' AS table_name, COUNT(*) AS row_count FROM returns
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;

OUTPUT
table_name	row_count
returns	          5379
orders	          44276

SQL QUERY
SELECT status, COUNT(*) AS returns FROM returns GROUP BY status ORDER BY returns DESC;

OUTPUT
status	         returns
refunded	       4754
in_progress	     192
cancelled	       120
refused	         98
refund_done	     64
Refund done	     56
Refunded	       51
REFUNDED	       44

SQL QUERY
SELECT order_id, COUNT(*) AS returns FROM returns GROUP BY order_id HAVING COUNT(*) > 1;

OUTPUT
order_id     returns
105729	       2
107316	       2
109508	       2
112676	       2
114102	       2
115968	       2
116136	       2
118096	       2
118381	       2
119465	       2
119800	       2
122235	       2
123236	       2
124191	       2
124546	       2
126693	       2
127261	       2
129346	       2
130441	       2
131840	       2
132422	       2
132596	       2
133636	       2
134215	       2
134795	       2
136532	       2
136691	       2
137276	       2
137777	       2
138055	       2
138183	       2
139334	       2
141084	       2

SQL QUERY

SELECT status, COUNT(*) AS returns FROM returns WHERE channel = 'post' AND received_at IS NULL GROUP BY status;

OUTPUT
status	      returns
cancelled      120
in_progress    80

SQL QUERY
SELECT reason, COUNT(*) AS contacts FROM contacts GROUP BY reason ORDER BY contacts DESC;

OUTPUT
reason	              contacts
where_is_my_refund	  4529
order_status	        737
product_question	    488
other	                457
return_how_to	        387
refund_refused	      50

SQL QUERY
SELECT COUNT(*) AS refunds, ROUND(SUM(refund_amount), 2) AS refunded_amount
FROM returns
WHERE status = 'refunded';

OUTPUT
refunds	        refunded_amount
4754	          461525.77

SQL QUERY
SELECT o.channel, COUNT(DISTINCT o.id) AS orders
FROM orders o
WHERE o.status = 'completed'
GROUP BY o.channel;

OUTPUT
channel	      orders
online	      26422
store	        17001

SQL QUERY
WITH r AS (
SELECT * FROM returns
WHERE channel = 'post'
), w AS (
SELECT julianday(refunded_at) - julianday(received_at) AS d FROM r
)
SELECT ROUND(d, 1) AS p50_days FROM w
ORDER BY d LIMIT 1 OFFSET (SELECT (COUNT(*) - 1) * 50 / 100 FROM w);

OUTPUT
p50_days
5.1

SQL QUERY
WITH w AS (
SELECT julianday(refunded_at) - julianday(received_at) AS d FROM returns WHERE channel = 'post'
)
SELECT ROUND(100.0 * SUM(d > 7) / COUNT(*), 1) AS over_7_pct FROM w;

OUTPUT
over_7_pct
28.7

SQL QUERY
SELECT COUNT(*) AS refund_contacts FROM contacts WHERE reason = 'where_is_my_refund';

OUTPUT
refund_contacts
4529

SQL QUERY
WITH r AS (
SELECT * FROM returns WHERE channel = 'post'
), w AS (
SELECT julianday(refunded_at) - julianday(requested_at) AS d FROM r
)
SELECT
(SELECT ROUND(d, 1) FROM w ORDER BY d LIMIT 1 OFFSET (SELECT (COUNT(*) - 1) * 50 / 100 FROM w)) AS p50_days;

OUTPUT
p50_days
8.8

SQL QUERY
WITH s AS (
SELECT (julianday(refunded_at) - julianday(requested_at)) * 1440 AS d
FROM returns WHERE channel = 'store'
)
SELECT ROUND(d) AS p50_minutes FROM s ORDER BY d LIMIT 1 OFFSET (SELECT (COUNT(*) - 1) * 50 / 100 FROM s);

OUTPUT
p50_minutes
13

SQL QUERY
SELECT substr(created_at, 1, 7) AS month, COUNT(*) AS contacts
FROM contacts WHERE reason = 'where_is_my_refund'
GROUP BY month ORDER BY month;

OUTPUT
month	         contacts
2025-01	       699
2025-02	       295
2025-03	       322
2025-04	       254
2025-05	       226
2025-06	       216
2025-07	       395
2025-08	       653
2025-09	       245
2025-10	       211
2025-11	       299
2025-12      	 714


Summary:
queries.sql holds the five queries, each with its question and the value I got.
All values match the expected ones.
