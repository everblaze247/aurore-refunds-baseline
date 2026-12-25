
PROFILE OF DATASETS

What to find:
Before any KPI is checked, the data must first be profiled to confirm their authenticity and observable errors. Provided data is profiled by asking the following set of questions: 

Q1. How big is each table?
One row per table, with its row count.

Expected columns: table_name, row_count (6 rows). Expected: sites 14, customers 14,000, orders 44,276, returns 5,379, return_events 17,664, contacts 6,648.

SQL QUERY
SELECT 'returns' AS table_name, COUNT(*) AS row_count FROM returns
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;

OUTPUT
table_name	                   row_count
returns	                       5379
orders	                       44276

Q2. How is the status of a return written?
Count the returns by status.

Expected columns: status, returns (8 rows).

SQL QUERY
SELECT status, COUNT(*) AS returns FROM returns GROUP BY status ORDER BY returns DESC;

OUTPUT
status	                             returns
refunded	                             4754
in_progress	                           192
cancelled	                             120
refused	                               98
refund_done	                           64
Refund done	                           56
Refunded	                             51
REFUNDED	                             44

Q3. Is any return recorded twice?
A customer can return an order once in this data. Find the orders that appear more than once in returns.

Expected columns: order_id, returns (34 rows).

SQL QUERY
SELECT order_id, COUNT(*) AS returns FROM returns GROUP BY order_id HAVING COUNT(*) > 1;

OUTPUT
order_id	                        returns
105729	                           2
107259	                           2
107316	                           2
109508	                           2
112676	                           2
114102	                           2
115968	                           2
116136	                           2
118096	                           2
118381	                           2
119465	                           2
119800	                           2
122235	                           2
123236	                           2
124191	                           2
124546	                           2
126693	                           2
127261	                           2
129346	                           2
130441	                           2
131840	                           2
132422	                           2
132596	                           2
133636	                           2
134215	                           2
134795	                           2
136532	                           2
136691	                           2
137276	                           2
137777	                           2
138055	                           2
138183	                           2
139334	                           2
141084	                           2
107316	                           2
109508	                           2
112676	                           2
114102	                           2
115968	                           2
116136	                           2
118096	                           2
118381	                           2
119465	                           2
119800	                           2
122235	                           2
123236	                           2
124191	                           2
124546	                           2
126693	                           2
127261	                           2
129346	                           2
130441	                           2
131840	                           2
132422	                           2
132596	                           2
133636	                           2
134215	                           2
134795	                           2
136532	                           2
136691	                           2
137276	                           2
137777	                           2
138055	                           2
138183	                           2
139334	                           2
141084	                           2

Q4. Which post returns never arrived?
Count the post returns with no received_at, by status.

Expected columns: status, returns (2 rows). Expected: 200 post returns in total have no received_at.

SQL QUERY
SELECT status, COUNT(*) AS returns FROM returns WHERE channel = 'post' AND received_at IS NULL GROUP BY status;

OUTPUT
status	                        returns
cancelled                      	120
in_progress	                    80

Q5. Why do customers contact support?
Count the contacts by reason.

Expected columns: reason, contacts (6 rows). Expected first: where_is_my_refund with 4,529.

SQL QUERY
SELECT reason, COUNT(*) AS contacts FROM contacts GROUP BY reason ORDER BY contacts DESC;

OUTPUT
reason	                     contacts
where_is_my_refund	          4529
order_status	                737
product_question	            488
other	                        457
return_how_to	                387
refund_refused	              50


