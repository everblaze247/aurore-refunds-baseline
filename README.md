# aurore-refunds-baseline
Title and the sentence:
Size the Problem: Aurore's Refunds
The Brief:
I take on a new role of a contract business analyst. On a typical Monday morning, after arriving at my new work station, I find the following email waiting for me:

From: Camille Roux, Operations Director, Aurore Subject: Refunds

Welcome aboard. Here is the short version. Aurore sells clothing in twelve stores and online. Roughly fifteen percent of what we sell comes back, most of it by post to our warehouses in Lyon and Lille, the rest over the counter in a store. The store returns are refunded on the spot, they are not the problem.

The post returns are. A customer sends a parcel back and waits about three weeks for the money. They call support, they write reviews, and I suspect they buy elsewhere. January is when it hurts most.

I want a recommendation I can fund before the next peak season. Before you meet the team, the data people have put last year in a database for you. Tell me how big the problem really is.

My first job this week as a newly hired business analyst is to turn the complaint into a baseline of a few numbers that the store management can use to solve their customer refunds problem.

## BASELNE: 
Key Performance Indicators (KPI) Table with definitions and values

The tables
Six tables, the year 2025 as Aurore's systems showed it on 31 December. Every playground on this page has them loaded.

TABLE	                                                                          ONE ROW IS                                                                                             KEY COLUMNS

sites	                                                                 a store or a warehouse	                                                                        id, name, type (store or warehouse), city, region

customers	                                                                    a customer	                                                                            id, region, segment (loyalty or standard), signup date

orders	                                               an order, from 1 November 2024 (so January's returns have their orders)                                        id, customer_id, order_date, channel (online or store), store_id, total_amount, status

returns	 	                                                             a return requested in 2025                                                                     id, order_id, channel (post or store), site_id (the warehouse or store that took it back),                                     	                                                                                                                                                                                                      requested_at, received_at, refunded_at, refund_amount, reason, status

return_events	                    	                                   one step of one post return                                                                    return_id, step, event_at, team                                                                                                                                                                                          
contacts	                                                           a customer contact with support	                                                                id, customer_id, created_at, channel, reason, return_id (when the agent recorded it)

A return not yet received or refunded has an empty received_at or refunded_at: in SQL that is IS NULL.

What to find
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


The ask
Camille wants to know how big the problem is. Four numbers make up the baseline: how much Aurore refunds, how often customers return, how long they wait for their money, and how many times they contact support while they wait. Each one comes with its definition, which I will write before the query.
Two rules from the provided datasets (they are written down once in queries.sql and reused again thereafter) apply to every query below:
The two  rules are: 
a refunded return is any of the five spellings;
one return per order: keep the row with the lowest id.

The four baseline numbers
B1. How much did Aurore refund in 2025?
The number of refunded returns and the amount, both rules applied.

Expected columns: refunds, refunded_amount (one row). Expected: 4,936 refunds for 481,415.82 dollars.
SQL QUERY:
SELECT COUNT(*) AS refunds, ROUND(SUM(refund_amount), 2) AS refunded_amount
FROM returns
WHERE status = 'refunded';

OUTPUT
refunds              	refunded_amount
4754	                  461525.77

B2. What share of orders come back?
The return rate by order channel, on completed orders placed from 1 January to 30 November 2025. An order counts as returned when a return was requested for it.

Expected columns: channel, orders, returned_orders, return_rate_pct (2 rows). Expected: online 20.5%, store 7.4%.
SQL QUERY
SELECT o.channel, COUNT(DISTINCT o.id) AS orders
FROM orders o
WHERE o.status = 'completed'
GROUP BY o.channel;

OUTPUT
channel	              orders
online	               26422
store	                 17001

B3. How long does a customer wait for the money?
Post returns only (the store refunds at the counter), one per order, refunded. Measure from the parcel arriving at the warehouse (received_at) to the refund (refunded_at): this is the part Aurore controls. Two values: the median and the 90th percentile, in days, rounded to one decimal.

Expected columns: p50_days (one row). Expected: 5.8. Then the same query for p90_days: 10.0.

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

B4. How is that wait spread?
On the same 3,317 refunds: the share that took more than 7, more than 14 and more than 21 days from the parcel arriving.

Expected columns: over_7_pct, over_14_pct, over_21_pct (one row). Expected: 32.2, 4.1, 0.5.

SQL QUERY
WITH w AS (
SELECT julianday(refunded_at) - julianday(received_at) AS d FROM returns WHERE channel = 'post'
)
SELECT ROUND(100.0 * SUM(d > 7) / COUNT(*), 1) AS over_7_pct FROM w;

OUTPUT
over_7_pct
28.7

B5. How many times a day do customers ask where their refund is?
Contacts with the reason where_is_my_refund, per calendar day of 2025, on average.

Expected columns: refund_contacts_per_day (one row). Expected: 12.4.

SQL QUERY
SELECT COUNT(*) AS refund_contacts FROM contacts WHERE reason = 'where_is_my_refund';

OUTPUT
refund_contacts
4529

## CHECK THE CLAIMS
The ask
Camille's email makes four claims. Each one will end up in a slide one day, so test each against the data before anyone builds on it. For each claim: the query, the number, and a verdict in one sentence that a sponsor can read without feeling attacked. "Partly true, and here is the true version" is the most common verdict, and the most useful one.

#	                    The claim                                                                    What to measure
C1	             "Roughly fifteen percent of what we sell comes back."	                           the return rate of B2, overall and by channel
C2	             "A customer waits about three weeks for the money."	                             the customer's wait: label printed to money received
C3	             "The store returns are refunded on the spot, they are not the problem."	         the store refund time
C4	             "January is when it hurts most."	                                                 refund contacts per day, month by month

The four checks
C1. Fifteen percent?
I already have it from B2. Overall rate on the same window is computed (both channels together).

Expected: 15.4% overall (4,637 returned orders out of 30,196). The verdict is not only "true": I also look at what the average hides between the two channels, and say which channel the problem lives in.

C2. Three weeks?
Camille thinks like a customer, so I will measure what stage of the refund process each customer is: from requested_at (the label is printed) to refunded_at. Same population as B3. Three values: the median, the 90th percentile, and the share of refunds that took more than 21 days.

Expected columns: p50_days, p90_days, over_21_pct (one row). Expected: 9.1, 14.7, 1.5.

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

C3. Not the problem?
Store returns, one per order, refunded: the median time from requested_at to refunded_at, in minutes.

Expected columns: p50_minutes (one row). Expected: 13.

SQL QUERY
WITH s AS (
SELECT (julianday(refunded_at) - julianday(requested_at)) * 1440 AS d
FROM returns WHERE channel = 'store'
)
SELECT ROUND(d) AS p50_minutes FROM s ORDER BY d LIMIT 1 OFFSET (SELECT (COUNT(*) - 1) * 50 / 100 FROM s);

OUTPUT
p50_minutes
13

C4. January?
Refund contacts per day, month by month: the count of the month divided by the number of distinct days that had at least one contact.

Expected columns: month, contacts, per_day (12 rows). Expected: January 22.5.

SQL QUERY
SELECT substr(created_at, 1, 7) AS month, COUNT(*) AS contacts
FROM contacts WHERE reason = 'where_is_my_refund'
GROUP BY month ORDER BY month;

OUTPUT
month	                          contacts
2025-01	                        699
2025-02	                        295
2025-03	                        322
2025-04	                        254
2025-05	                        226
2025-06	                        216
2025-07	                        395
2025-08	                        653
2025-09	                        245
2025-10	                        211
2025-11	                        299
2025-12	                        714

THE DEFINITION TABLE
This shows one line per KPI and forms the heart of my ReadME.md document.

KPI	           Numerator	         Denominator	        Window	           Population	           Cleaning	                           Value
Refunds	     refunded returns		                    requested in 2025	    all channels	      five spellings, one per order	   4,936, 481,415.82 dollars
Return rate     	…	                   …	               …	                  …	                   …	                                …
Refund time	      …		                                   …	                  …	                   …	                                median …, P90 …
Long waits	      …	                   …	               …	                  …	                   …	                                …
Refund contacts	  …	                   …	               …	                  …	                   …	                                …


## DECISIONS 
OPEN QUESTIONS
A decisions section for the project is derived from seven situations aimed at checking what's stuck. They are asked as open ended questions and most of them come straight from Aurore's data.

Question 1
The weekly returns report counts refunds with status = 'refunded' and shows 4,754. You found 4,936. What do you tell David, the finance controller, first?

Answer:
I will inform him that four other spellings of refunded exist, written by the store tills, and the report misses 182 refunds and about 19,900 dollars; here is the rule that catches them.

Explanation:
Name the cause and give the rule, so the fix outlives your engagement. The duplicates move the total the other way (they add 33 refunds), so they are not the explanation for a number that is too low.

Question 2
Why does the return rate use orders placed up to 30 November and not the whole year?

Answer:
December's orders can still be returned in January, so on 31 December some of their returns are not in the data yet and the rate would be too low.

Explanation:
A rate whose numerator is not complete yet is biased downwards. Choosing a window where the outcome has had time to happen is a decision you state, because someone else would make another one.

Question 3
Refund times are 2 days for most customers and 30 days for a few. Which pair of numbers describes the situation best for a sponsor?

Answer:
The median and the 90th percentile

Explanation:
The median says what a typical customer lives, the 90th percentile, what the unluckiest tenth lives. The average mixes both and describes nobody; the maximum is one case, often an error.

Question 4
Camille says customers wait three weeks. The data says a median of 9.1 days from label to money, 14.7 at the 90th percentile, 1.5% over 21 days. Which verdict do you write?

Answer:
Three weeks is what the slowest one or two percent live. A typical customer waits nine days, one in ten more than two weeks, and about three days of it is the parcel in the post.

Explanation:
A verdict finds the true version of the claim and keeps the sponsor's trust. It also gives the next step a fact to work with: part of the wait is outside Aurore.

Question 5
Refund contacts peak in January, December and August. Nobody mentioned August. What do you do with it?

Answer:
I put it in the open questions for the interviews, with the number, and ask the people who run the process what changes in August

Explanation:
A pattern nobody explains is the most valuable thing a baseline produces. Guessing a cause in the README turns a question into a claim of your own that you cannot back yet.

Question 6
Two rows in returns have the same order_id, the same dates and the same amount, and only one has events. What is the right rule?

Answer:
Keep one per order (the lowest id, the one with events), write the rule down, and count how many rows it removes

Explanation:
The rule is less important than stating it and measuring its effect. Here it removes 34 rows; on another table the same rule could change a total by a third.

Question 7
You asked an AI assistant for the median refund time and it wrote a query with AVG(). What is your part of the work?
Answer:
I Say exactly what I need (the median, the population, the two rules), run the query, and check the number against what I already know: the row count, the shape of the spread.

Explanation:
The assistant drafts fast when you give it the definition. The definition and the check are yours, and they are what the interview asks about.

## INTERVIEW SCRIPT
The essence of the interview script is to walk a hiring manager through the project work, just like the way the case round of a business analyst interview goes. The following seven questions and follow up answers described here mimics the process I will adopt in walking a hiring manager through this Project. 

Question:
What decision was this work for, and who had to make it? 

Answer:
The sponsor, the decision on the table and why it mattered now: "The operations director had to choose how to fix refunds before the peak season, with a budget the CFO would sign".

Question:
Who did you talk to, what data did you use, and where did they disagree? 

AAnswer:
The stakeholders in one line each, the tables or files I used, and the one place where a person and the data, or two people, said different things.

Question:
How did you go about it, and why that way? 

Answer:
The order I worked in (measure, interview, map, cost) and the choice behind it: why interviews before a workshop, why this process boundary, why these options and not others.

Question:
What did you recommend? Give the number it rests on. 

Answer:
One line a sponsor remembers: "fast-track refunds under 200 dollars: median refund time from 19 days to 6, payback in 7 months".

Question:
How do you know it is right? 

Answer:
What I checked, not what I believe: a claim tested against the data, a requirement traced to its source, an acceptance criterion someone can test, the pessimistic scenario that still pays back.

Question:
What would make your recommendation wrong, and how would you find out? 

Answer:
The assumption that carries the most weight, and the KPI or the date at which I would know: "if fewer than 60% of returns qualify for the fast track, the payback doubles; the dashboard shows it in the first month".

Question:
What did you hand to an AI assistant, and what did you check yourself? 

Answer:
What I delegated (a first draft of the stories, the BPMN from my notes, a sensitivity table) and the part I verified or decided on my own: the source of each requirement, the numbers, the recommendation. Both halves matter.

This stage of the project is done when:
queries.sql holds the four checks.
My notes also have one verdict per claim: what is true, what is not, and the number behind it.

Project Summary:
I took a sponsor's complaint and turned it into five numbers with definitions anyone can rerun. I also found two data problems that had kept finance and operations disagreeing for months, tested every claim in the brief without making anyone wrong, and walked into the interviews with the questions that matter.








