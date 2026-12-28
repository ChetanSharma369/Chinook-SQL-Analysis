/* =====================================================================
   CHINOOK MUSIC STORE — STUDENT ANSWER TEMPLATE
   ===================================================================== */

USE chinook;


/* =====================================================================
   OBJECTIVE QUESTIONS
   ===================================================================== */

-- O1
-- Does any table have missing values or duplicates? If yes how would you
-- handle it ?
select COALESCE(company,"unknown") as company,COALESCE(state,"none") as state,
COALESCE(postal_code,'000') as postal_code,COALESCE(phone,'+00000000000') as phone,COALESCE(fax,'+00000000000') as fax
from customer;

update customer set company = 'unknown' where company is NULL;
update customer set state = 'none' where state is NULL;
update customer set postal_code = '0000' where postal_code is NULL;
update customer set phone = '+0000000000' where phone is NULL;
update customer set fax = '+0000000000' where fax is NULL;


select COALESCE(composer,"unknown") from track;
select COALESCE(composer,"unknown") as composer from track;
update track set composer="unknown" where composer is NULL;



-- O2
-- Find the top-selling tracks and top artist in the USA and identify their
-- most famous genres.
select t.name as track_name,artist.name as artist_name,g.name as genre_name,
sum(il.unit_price*il.quantity) as revenue,count(il.invoice_line_id) as units_sold
from customer c join invoice i on c.customer_id=i.customer_id
join invoice_line il on il.invoice_id=i.invoice_id join track t on t.track_id=il.track_id
join genre g on g.genre_id=t.genre_id
join album on album.album_id=t.album_id
join artist on artist.artist_id=album.artist_id
where c.country="USA"
group by t.track_id
order by units_sold desc
limit 5;


select artist.name as artist_name,
sum(il.unit_price*il.quantity) as revenue,count(il.invoice_line_id) as units_sold
from customer c join invoice i on c.customer_id=i.customer_id
join invoice_line il on il.invoice_id=i.invoice_id join track t on t.track_id=il.track_id
join genre g on g.genre_id=t.genre_id
join album on album.album_id=t.album_id
join artist on artist.artist_id=album.artist_id
where c.country="USA"
group by artist.artist_id
order by units_sold desc
limit 5;


-- O3
-- What is the customer demographic breakdown (age, gender, location) of
-- Chinook's customer base?
select country,state,city,count(*) as customer_count
from customer
group by country,state,city;


-- O4
-- Calculate the total revenue and number of invoices for each country, state,
-- and city:
select c.country,c.state,c.city,count(i.invoice_id) as num_invoices,sum(i.total) as revenue
from customer c join invoice i on i.customer_id=c.customer_id
group by country,state,city;


-- O5
-- Find the top 5 customers by total revenue in each country

with customer_revenue as (select c.customer_id,sum(i.total) as cust_total
from customer c join invoice i on i.customer_id=c.customer_id 
group by customer_id),
customer_country_rank as (
select c.country,c.customer_id,rank() over(partition by c.country order by cr.cust_total desc) as rankk,cr.cust_total
from customer c join customer_revenue cr on cr.customer_id=c.customer_id)
select ccr.country,concat(c.first_name," ",c.last_name) as customer_name,ccr.cust_total as total_revenue,ccr.rankk as rnk
from customer_country_rank ccr join customer c on c.customer_id=ccr.customer_id
where rankk<=5;


-- O6
-- Identify the top-selling track for each customer
with track_sales as(
select i.customer_id,il.track_id,t.name,sum(il.quantity) as total_quantity,sum(i.total)
from invoice i join invoice_line il on i.invoice_id=il.invoice_id
join track t on il.track_id=t.track_id
group by i.customer_id,il.track_id,t.name
),
ranked_tracks AS(
Select customer_id,track_id,total_quantity,row_number() over(partition by customer_id order by total_quantity desc) as rnk
from track_sales)
select distinct rt.customer_id,t.name,rt.total_quantity from
ranked_tracks rt join track t on t.track_id=rt.track_id
where rnk=1;


-- O7
-- Are there any patterns or trends in customer purchasing behavior (e.g.,
-- frequency of purchases, preferred payment methods, average order value)?

with total_values as (
select i.customer_id,sum(il.unit_price*il.quantity) as total_buy,count(distinct i.invoice_id)as total_invoice,
count(il.invoice_line_id) as total_line
from invoice i join invoice_line il on i.invoice_id=il.invoice_id
group by i.customer_id)
select avg(total_buy) as avg_order_value,avg(total_invoice) as avg_invoice_per_customer,
avg(total_line) as avg_tracks_per_invoice
from total_values;

with total_values as (
select i.customer_id,count(distinct i.invoice_id)as num_orders,avg(i.total) as avg_buy,
sum(il.unit_price * il.quantity)as total_spend,
round(datediff(date(max(i.invoice_date)),date(min(i.invoice_date)))/coalesce(count(i.invoice_id)-1,0)) as tenure
from invoice i join invoice_line il on i.invoice_id=il.invoice_id
group by i.customer_id)

select t.customer_id,concat(c.first_name,' ',c.last_name) as customer_name,t.num_orders,t.avg_buy as avg_order_value,
t.total_spend,t.tenure as tenure_days
from total_values t join customer c on c.customer_id=t.customer_id;

-- O8
-- What is the customer churn rate?

with previous_purchase as(
select customer_id,date(invoice_date) as invoice_date,
lead(date(invoice_date)) over(partition by customer_id order by date(invoice_date) desc) as prev_purchase
from invoice
),
last_purchase_rank as(
select *, row_number() over(partition by customer_id order by prev_purchase desc) as last_purchase
from previous_purchase
),
churned_customers as(
select *,datediff(invoice_date,prev_purchase) as days_since_last_purchase
from last_purchase_rank 
where last_purchase=1 and datediff(invoice_date,prev_purchase) > 90
)
select count(c.customer_id) as total_customers,count(cc.customer_id) as churned_customers,
round((count(cc.customer_id)*100)/count(c.customer_id),2) as churn_rate
from churned_customers cc right join customer c on cc.customer_id=c.customer_id;

-- O9
-- Calculate the percentage of total sales contributed by each genre in the
-- USA and identify the best-selling genres and artists.

with genre_sale as(SELECT
    g.name AS genre,
    ar.name AS artist,
    SUM(il.unit_price * il.quantity) AS total_sales
FROM invoice i JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id JOIN genre g ON t.genre_id = g.genre_id JOIN album al ON t.album_id = al.album_id
JOIN artist ar ON al.artist_id = ar.artist_id
WHERE i.billing_country = 'USA'
GROUP BY g.name,ar.name
ORDER BY total_sales DESC
),
rank_sale as(
select *,row_number()over(partition by genre order by total_sales desc) as rnk
from genre_sale
)
select rs.genre,(select sum(total_sales) from genre_sale gs1 where gs1.genre=rs.genre) as us_revenue,
rs.artist as top_artist,rs.total_sales,round((rs.total_sales*100)/(select sum(total_sales)
from genre_sale gs1 where gs1.genre=rs.genre),2) as pct_of_usa_sales
from rank_sale rs where rs.rnk=1;

-- O10
-- Find customers who have purchased tracks from at least 3 different genres

with customer_genre as(select i.customer_id,count(distinct t.genre_id) as genre_count
from invoice i join invoice_line il on i.invoice_id=il.invoice_id
join track t on t.track_id=il.track_id
group by i.customer_id
)
select c.customer_id,concat(c.first_name,' ',c.last_name) as name,genre_count as distinct_genre
from customer_genre cg join customer c on cg.customer_id=c.customer_id where cg.genre_count>=3;

-- O11
-- Rank genres based on their sales performance in the USA

with genre_sale as(SELECT
    g.name AS genre,
    SUM(il.unit_price * il.quantity) AS total_sales
FROM invoice i JOIN invoice_line il ON i.invoice_id = il.invoice_id
JOIN track t ON il.track_id = t.track_id JOIN genre g ON t.genre_id = g.genre_id
WHERE i.billing_country = 'USA'
GROUP BY g.name
ORDER BY total_sales DESC
)
select genre,total_sales as revenue,dense_rank() over(order by total_sales desc) as sales_rank
from genre_sale;

-- O12
-- Identify customers who have not made a purchase in the last 3 months

with recent_purchases as(select customer_id,max(date(invoice_date)) as last_purchase_date,
datediff((select max(invoice_date) from invoice),max(invoice_date)) as days_diff
from invoice
group by customer_id)
select rp.customer_id,concat(c.first_name,' ',c.last_name) as customer_name,c.country,rp.last_purchase_date
from recent_purchases rp join customer c on c.customer_id=rp.customer_id
where rp.days_diff>90;


/* =====================================================================
   SUBJECTIVE QUESTIONS
   ===================================================================== */

-- S1
-- Recommend the three albums from the new record label that should be
-- prioritised for advertising and promotion in the USA based on genre
-- sales analysis.

select a.album_id,a.title,t.genre_id,g.name,count(il.invoice_line_id) as sale_count,sum(il.unit_price*il.quantity) as revenue
from album a join track t on a.album_id=t.album_id
join invoice_line il on il.track_id=t.track_id
join invoice i on i.invoice_id=il.invoice_id
join genre g on g.genre_id=t.genre_id
where i.billing_country="USA"
group by a.album_id,t.genre_id
order by revenue desc;

-- S2
-- Determine the top-selling genres in countries other than the USA and
-- identify any commonalities or differences.

SELECT
    g.name AS genre_name,
    SUM(il.unit_price * il.quantity) AS revenue,
    COUNT(il.invoice_line_id) AS units_sold
FROM invoice i
JOIN invoice_line il
    ON i.invoice_id = il.invoice_id
JOIN track t
    ON il.track_id = t.track_id
JOIN genre g
    ON t.genre_id = g.genre_id
WHERE i.billing_country <> 'USA'
GROUP BY g.genre_id, g.name
ORDER BY revenue DESC;

-- S3
-- Customer Purchasing Behavior Analysis: How do the purchasing habits
-- (frequency, basket size, spending amount) of long-term customers differ
-- from those of new customers? What insights can these patterns provide
-- about customer loyalty and retention strategies?

WITH total_values AS (
    SELECT
        i.customer_id,
        i.billing_country,
        AVG(i.total) AS avg_buy,
        SUM(il.unit_price * il.quantity) AS total_spend,
        COUNT(DISTINCT i.invoice_id) AS purchase_frequency,
        date(MIN(i.invoice_date)) AS first_purchase,
        date(MAX(i.invoice_date)) AS last_purchase
    FROM invoice i
    JOIN invoice_line il
        ON i.invoice_id = il.invoice_id
    GROUP BY
        i.customer_id,
        i.billing_country
),
customer_metrics AS (
    SELECT
        t.*,
        CONCAT(c.first_name, ' ', c.last_name)
            AS customer_name,
        DATEDIFF(
            t.last_purchase,
            t.first_purchase
        ) AS observed_purchase_span_days,
        DATEDIFF(
            (SELECT MAX(invoice_date) FROM invoice),
            t.first_purchase
        ) AS customer_age_days,
        DENSE_RANK() OVER (
            ORDER BY t.first_purchase
        ) AS purchase_rank
    FROM total_values t
    JOIN customer c
        ON c.customer_id = t.customer_id
),
classified_customers AS (
    SELECT *,
        CASE
            WHEN customer_age_days <= 90
                THEN 'New Customer'
            WHEN customer_age_days > 365
                THEN 'Long-term Customer'
            ELSE 'Intermediate Customer'
        END AS customer_type
    FROM customer_metrics
)
SELECT * from classified_customers;


-- S4
-- Product Affinity Analysis: Which music genres, artists, or albums are
-- frequently purchased together by customers? How can this information
-- guide product recommendations and cross-selling initiatives?

SELECT
    g1.name AS genre_1,
    g2.name AS genre_2,
    COUNT(DISTINCT il1.invoice_id) AS times_purchased_together
FROM invoice_line il1
JOIN invoice_line il2
    ON il1.invoice_id = il2.invoice_id
   AND il1.track_id < il2.track_id
JOIN track t1
    ON il1.track_id = t1.track_id
JOIN track t2
    ON il2.track_id = t2.track_id
JOIN genre g1
    ON t1.genre_id = g1.genre_id
JOIN genre g2
    ON t2.genre_id = g2.genre_id
WHERE g1.genre_id <> g2.genre_id
GROUP BY g1.name, g2.name
ORDER BY times_purchased_together DESC;

SELECT
    a1.name AS artist_1,
    a2.name AS artist_2,
    COUNT(DISTINCT il1.invoice_id) AS times_purchased_together
FROM invoice_line il1
JOIN invoice_line il2
    ON il1.invoice_id = il2.invoice_id
   AND il1.track_id < il2.track_id
JOIN track t1
    ON il1.track_id = t1.track_id
JOIN track t2
    ON il2.track_id = t2.track_id
JOIN album al1
    ON t1.album_id = al1.album_id
JOIN album al2
    ON t2.album_id = al2.album_id
JOIN artist a1
    ON al1.artist_id = a1.artist_id
JOIN artist a2
    ON al2.artist_id = a2.artist_id
WHERE a1.artist_id <> a2.artist_id
GROUP BY a1.name, a2.name
ORDER BY times_purchased_together DESC;

SELECT
    al1.title AS album_1,
    al2.title AS album_2,
    COUNT(DISTINCT il1.invoice_id) AS times_purchased_together
FROM invoice_line il1
JOIN invoice_line il2
    ON il1.invoice_id = il2.invoice_id
   AND il1.track_id < il2.track_id
JOIN track t1
    ON il1.track_id = t1.track_id
JOIN track t2
    ON il2.track_id = t2.track_id
JOIN album al1
    ON t1.album_id = al1.album_id
JOIN album al2
    ON t2.album_id = al2.album_id
WHERE al1.album_id <> al2.album_id
GROUP BY al1.album_id, al2.album_id
ORDER BY times_purchased_together DESC;



-- S5
-- Regional Market Analysis: Do customer purchasing behaviors and churn rates
-- vary across different geographic regions or store locations? How might
-- these correlate with local demographic or economic factors?

WITH last_purchase AS (
    SELECT
        c.customer_id,
        c.country,
        MAX(DATE(i.invoice_date)) AS last_purchase_date
    FROM customer c
    LEFT JOIN invoice i
        ON c.customer_id = i.customer_id
    GROUP BY c.customer_id, c.country
),

churned_customers AS (
    SELECT
        customer_id,
        country,
        last_purchase_date
    FROM last_purchase
    WHERE DATEDIFF(
              (SELECT MAX(DATE(invoice_date)) FROM invoice),
              last_purchase_date
          ) > 180
)

SELECT
    lp.country,
    COUNT(cc.customer_id) AS churned_customers,
    COUNT(lp.customer_id) AS total_customers,
    ROUND(
        COUNT(cc.customer_id) * 100.0 /
        COUNT(lp.customer_id),
        2
    ) AS churn_rate
FROM last_purchase lp
LEFT JOIN churned_customers cc
    ON lp.customer_id = cc.customer_id
GROUP BY lp.country
ORDER BY churn_rate DESC;

-- S6
-- Customer Risk Profiling: Based on customer profiles (age, gender, location,
-- purchase history), which customer segments are more likely to churn or
-- pose a higher risk of reduced spending? What factors contribute to this
-- risk?

WITH customer_profile AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.country,

        COUNT(DISTINCT i.invoice_id) AS num_orders,

        ROUND(SUM(i.total), 2) AS total_spend,

        ROUND(AVG(i.total), 2) AS avg_order_value,

        MAX(DATE(i.invoice_date)) AS last_purchase_date,

        MIN(DATE(i.invoice_date)) AS first_purchase_date,

        DATEDIFF(
            MAX(DATE(i.invoice_date)),
            MIN(DATE(i.invoice_date))
        ) AS tenure_days

    FROM customer c
    LEFT JOIN invoice i
        ON c.customer_id = i.customer_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country
),

risk_profile AS (
    SELECT
        *,
        DATEDIFF(
            (SELECT MAX(DATE(invoice_date)) FROM invoice),
            last_purchase_date
        ) AS days_since_last_purchase,

        CASE
            WHEN DATEDIFF(
                (SELECT MAX(DATE(invoice_date)) FROM invoice),
                last_purchase_date
            ) > 180
            THEN 'High Risk'

            WHEN DATEDIFF(
                (SELECT MAX(DATE(invoice_date)) FROM invoice),
                last_purchase_date
            ) BETWEEN 90 AND 180
            THEN 'Medium Risk'

            WHEN num_orders <= 3
                 OR avg_order_value < 5
            THEN 'Medium Risk'

            ELSE 'Low Risk'
        END AS risk_level

    FROM customer_profile
)

SELECT
    customer_id,
    customer_name,
    country,
    num_orders,
    total_spend,
    avg_order_value,
    tenure_days,
    last_purchase_date,
    days_since_last_purchase,
    risk_level
FROM risk_profile
ORDER BY
    CASE risk_level
        WHEN 'High Risk' THEN 1
        WHEN 'Medium Risk' THEN 2
        WHEN 'Low Risk' THEN 3
    END,
total_spend DESC;

-- S7
-- Customer Lifetime Value Modeling: How can you leverage customer data
-- (tenure, purchase history, engagement) to predict the lifetime value of
-- different customer segments? This could inform targeted marketing and
-- loyalty program strategies. Can you observe any common characteristics
-- or purchase patterns among customers who have stopped purchasing?

WITH customer_metrics AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.country,
        COUNT(DISTINCT i.invoice_id) AS num_orders,
        SUM(i.total) AS total_spend,
        AVG(i.total) AS avg_order_value,
        DATEDIFF(
            MAX(DATE(i.invoice_date)),
            MIN(DATE(i.invoice_date))
        ) AS tenure_days,
        datediff((select max(invoice_date) from invoice),min(i.invoice_date)) as customer_age_date

    FROM customer c
    JOIN invoice i
        ON c.customer_id = i.customer_id

    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country
)

SELECT
    customer_id,
    customer_name,
    country,
    num_orders,
    ROUND(avg_order_value, 2) AS avg_order_value,
    ROUND(total_spend, 2) AS total_spend,
    tenure_days,
    customer_age_date
FROM customer_metrics;

-- S8
-- If data on promotional campaigns (discounts, events, email marketing) is
-- available, how could you measure their impact on customer acquisition,
-- retention, and overall sales?



-- S9
-- How would you approach this problem, if the objective and subjective
-- questions weren't given?



-- S10
-- How can you alter the "Albums" table to add a new column named
-- "ReleaseYear" of type INTEGER to store the release year of each album?

alter table album add column ReleaseYear int(4);

-- S11
-- Chinook is interested in understanding the purchasing behavior of customers
-- based on their geographical location. They want to know the average
-- total amount spent by customers from each country, along with the number
-- of customers and the average number of tracks purchased per customer.
-- Write an SQL query to provide this information.

SELECT
    country,COUNT(DISTINCT customer_id) AS customer_count,ROUND(AVG(customer_spend), 2) AS avg_total_spent,
    ROUND(AVG(track_count), 2) AS avg_tracks_purchased
FROM (
    SELECT
        c.customer_id,c.country,SUM(i.total) AS customer_spend,SUM(il.quantity) AS track_count
    FROM customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    GROUP BY c.customer_id,c.country
) AS customer_data
GROUP BY country
ORDER BY avg_total_spent DESC;

/* ===================================== END OF FILE ===================================== */
