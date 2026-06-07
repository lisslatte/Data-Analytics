use coursework;

-- COHORT
-- cohort_retention_kpis
CREATE OR REPLACE VIEW 1_cohort_retention AS
WITH cohort AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(sale_date), '%Y-%m') AS cohort_month
    FROM sales_20807575
    GROUP BY customer_id
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS size
    FROM cohort
    GROUP BY cohort_month
),
active AS (
    SELECT 
        c.cohort_month,
        DATE_FORMAT(s.sale_date, '%Y-%m') AS active_month,
        COUNT(DISTINCT s.customer_id) AS active_customers
    FROM cohort c
    JOIN sales_20807575 s ON c.customer_id = s.customer_id
    GROUP BY c.cohort_month, active_month
)
SELECT
    a.cohort_month,
    a.active_month,
    a.active_customers,
    ROUND(a.active_customers / cs.size * 100, 2) AS retention_rate,
    ROUND(100 - (a.active_customers / cs.size * 100), 2) AS churn_rate
FROM active a
JOIN cohort_size cs USING (cohort_month);


CREATE OR REPLACE VIEW 2_cohort_retention AS
WITH first_purchase AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(sale_date), '%Y-%m-01') AS cohort_month
    FROM sales_20807575
    GROUP BY customer_id
),
activity AS (
    SELECT 
        f.customer_id,
        f.cohort_month,
        TIMESTAMPDIFF(MONTH, f.cohort_month, DATE_FORMAT(s.sale_date,'%Y-%m-01')) AS month_number
    FROM first_purchase f
    JOIN sales_20807575 s USING (customer_id)
)
SELECT 
    cohort_month,
    COUNT(DISTINCT customer_id) AS cohort_size,
    ROUND(COUNT(DISTINCT CASE WHEN month_number=0 THEN customer_id END) /
          COUNT(DISTINCT customer_id) * 100, 2) AS month_0_retention,
    ROUND(COUNT(DISTINCT CASE WHEN month_number=1 THEN customer_id END) /
          COUNT(DISTINCT customer_id) * 100, 2) AS month_1_retention,
    ROUND(COUNT(DISTINCT CASE WHEN month_number=2 THEN customer_id END) /
          COUNT(DISTINCT customer_id) * 100, 2) AS month_2_retention,
    ROUND(COUNT(DISTINCT CASE WHEN month_number=3 THEN customer_id END) /
          COUNT(DISTINCT customer_id) * 100, 2) AS month_3_retention,
    ROUND(COUNT(DISTINCT CASE WHEN month_number=6 THEN customer_id END) /
          COUNT(DISTINCT customer_id) * 100, 2) AS month_6_retention
FROM activity
GROUP BY cohort_month
ORDER BY cohort_month;



-- cohort revenue
CREATE OR REPLACE VIEW 3_cohort_revenue_analysis AS
WITH first_purchase AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(sale_date), '%Y-%m-01') AS cohort_month
    FROM sales_20807575
    GROUP BY customer_id
)
SELECT 
    f.cohort_month,
    TIMESTAMPDIFF(MONTH, f.cohort_month, DATE_FORMAT(s.sale_date,'%Y-%m-01')) AS month_number,
    COUNT(DISTINCT s.customer_id) AS active_customers,
    SUM(s.quantity * s.unit_price) AS total_revenue,
    SUM(s.quantity * s.unit_price) / COUNT(DISTINCT s.customer_id) AS avg_revenue_per_customer,
    COUNT(DISTINCT s.sale_id) AS total_orders
FROM first_purchase f
JOIN sales_20807575 s USING (customer_id)
GROUP BY f.cohort_month, month_number
ORDER BY f.cohort_month, month_number;







-- cohort_purchase_behavior_kpis
CREATE OR REPLACE VIEW 4_cohort_purchase_behavior_kpis AS
WITH cohort AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(sale_date), '%Y-%m') AS cohort_month
    FROM sales_20807575
    GROUP BY customer_id
),
customer_orders AS (
    SELECT 
        customer_id,
        COUNT(DISTINCT sale_id) AS order_count,
        AVG(quantity) AS avg_order_size
    FROM sales_20807575
    GROUP BY customer_id
),
customer_satisfaction AS (
    SELECT 
        customer_id,
        AVG(score) AS avg_satisfaction
    FROM satisfaction
    GROUP BY customer_id
)
SELECT 
    c.cohort_month,
    ROUND(AVG(o.order_count), 2) AS avg_purchase_frequency,
    ROUND(AVG(o.avg_order_size), 2) AS avg_order_size,
    ROUND(AVG(cs.avg_satisfaction), 2) AS avg_satisfaction_score
FROM cohort c
LEFT JOIN customer_orders o USING (customer_id)
LEFT JOIN customer_satisfaction cs USING (customer_id)
GROUP BY c.cohort_month;


CREATE OR REPLACE VIEW 4a_cohort_optimal_months AS
WITH retention_summary AS (
    SELECT 
        cohort_month,
        ROUND(AVG(retention_rate), 2) AS avg_retention_rate
    FROM 1_cohort_retention
    GROUP BY cohort_month
),
revenue_summary AS (
    SELECT
        DATE_FORMAT(cohort_month, '%Y-%m') AS cohort_month,
        SUM(total_revenue) AS total_revenue,
        AVG(avg_revenue_per_customer) AS avg_revenue_per_customer
    FROM 3_cohort_revenue_analysis
    GROUP BY DATE_FORMAT(cohort_month, '%Y-%m')
),
behavior_summary AS (
    SELECT 
        cohort_month,
        AVG(avg_purchase_frequency) AS avg_purchase_frequency,
        AVG(avg_order_size) AS avg_order_size
    FROM 4_cohort_purchase_behavior_kpis
    GROUP BY cohort_month
),
cohort_summary AS (
    SELECT
        r.cohort_month,
        r.avg_retention_rate,
        rev.total_revenue,
        rev.avg_revenue_per_customer,
        b.avg_purchase_frequency,
        b.avg_order_size
    FROM retention_summary r
    JOIN revenue_summary rev USING (cohort_month)
    JOIN behavior_summary b USING (cohort_month)
),
cohort_with_month AS (
    SELECT
        MONTH(STR_TO_DATE(concat(cohort_month,'-01'), '%Y-%m-%d')) AS month_num,
        total_revenue,
        avg_retention_rate,
        avg_revenue_per_customer,
        avg_purchase_frequency,
        avg_order_size,
        (total_revenue * 0.4 + avg_retention_rate * 0.3 + avg_purchase_frequency * 0.15 + avg_order_size * 0.15) AS combined_score
    FROM cohort_summary
)
SELECT
    month_num,
    COUNT(*) AS cohort_count,
    SUM(total_revenue) AS total_revenue,
    ROUND(AVG(avg_retention_rate), 2) AS avg_retention_rate,
    ROUND(AVG(avg_revenue_per_customer), 2) AS avg_revenue_per_customer,
    ROUND(AVG(avg_purchase_frequency), 2) AS avg_purchase_frequency,
    ROUND(AVG(avg_order_size), 2) AS avg_order_size,
    ROUND(AVG(combined_score), 2) AS avg_combined_score
FROM cohort_with_month
GROUP BY month_num
ORDER BY avg_combined_score DESC;



-- COMPARATIVE
-- comparative_product_kpis
CREATE OR REPLACE VIEW 5_kpi_top_products AS
WITH total_revenue_all AS (
    SELECT SUM(quantity * unit_price) AS total_revenue
    FROM sales_20807575
)
SELECT 
    p.product_id,
    p.name AS product_name,
    p.category,
    p.color,
    p.size,
    COUNT(DISTINCT sales.sale_id) AS times_purchased,
    SUM(sales.quantity) AS total_units_sold,
    SUM(sales.quantity * sales.unit_price) AS total_revenue,
    SUM(sales.quantity * (sales.unit_price - p.purchase_cost)) AS total_profit,
    AVG(sales.unit_price - p.purchase_cost) AS profit_margin_per_unit,
    ROUND(
        (SUM(sales.quantity * sales.unit_price) - SUM(sales.quantity * p.purchase_cost)) /
        SUM(sales.quantity * sales.unit_price) * 100, 
        2
    ) AS gross_margin,
    ROUND(COUNT(r.Return_ID) / COUNT(sales.Sale_ID) * 100, 2) AS return_rate,
    COUNT(DISTINCT sales.customer_id) AS unique_customers,
    ROUND(SUM(sales.quantity * sales.unit_price) / MAX(t.total_revenue) * 100, 2) AS revenue_percentage,
    CASE
        WHEN SUM(sales.quantity * sales.unit_price) / MAX(t.total_revenue) >= 0.05 THEN 'High'
        WHEN SUM(sales.quantity * sales.unit_price) / MAX(t.total_revenue) >= 0.01 THEN 'Medium'
        ELSE 'Low'
    END AS revenue_contribution_category
FROM products p
JOIN sales_20807575 sales ON p.product_id = sales.product_id
LEFT JOIN returns r ON r.Sale_ID = sales.Sale_ID
CROSS JOIN total_revenue_all t
GROUP BY p.product_id, p.name, p.category, p.color, p.size
HAVING total_units_sold > 0
ORDER BY total_profit DESC;


CREATE OR REPLACE VIEW 6_kpi_product_category_performance AS
WITH total_revenue_all AS (
    SELECT SUM(quantity * unit_price) AS total_revenue
    FROM sales_20807575
)
SELECT 
    p.category,
    s.region,
    COUNT(DISTINCT sales.sale_id) as order_count,
    SUM(sales.quantity * sales.unit_price) as category_revenue,
    SUM(sales.quantity) as units_sold,
    ROUND(COUNT(DISTINCT r.return_id) / COUNT(DISTINCT sales.sale_id) * 100, 2) as return_rate_percentage,
    AVG(sales.unit_price - p.purchase_cost) as avg_profit_margin,
    ROUND(
        (SUM(sales.quantity * sales.unit_price) - SUM(sales.quantity * p.purchase_cost)) /
        SUM(sales.quantity * sales.unit_price) * 100, 
        2
    ) AS gross_margin,
    SUM(sales.quantity * sales.unit_price) AS total_revenue,
    SUM(sales.quantity * (sales.unit_price - p.purchase_cost)) as total_profit,
    COUNT(DISTINCT sales.customer_id) as unique_customers,
	ROUND(SUM(sales.quantity * sales.unit_price) / MAX(total_revenue) * 100, 2) AS revenue_percentage
FROM sales_20807575 sales
JOIN products p ON sales.product_id = p.product_id
JOIN stores s ON sales.store_id = s.store_id
LEFT JOIN returns r ON sales.sale_id = r.sale_id
CROSS JOIN total_revenue_all t
GROUP BY p.category, s.region
ORDER BY total_profit DESC;


-- comparative_regional_kpis
CREATE OR REPLACE VIEW 7_kpi_regional_performance AS
WITH total_revenue_all AS (
    SELECT SUM(quantity * unit_price) AS total_revenue
    FROM sales_20807575
)
SELECT 
    st.region,
    COUNT(DISTINCT s.sale_id) AS total_orders,
    COUNT(DISTINCT s.customer_id) AS unique_customers,
    SUM(s.quantity * s.unit_price) AS total_revenue,
    ROUND(SUM(s.quantity * s.unit_price) / MAX(total_revenue) * 100, 2) AS revenue_percentage,
    SUM(s.quantity * s.unit_price) / COUNT(DISTINCT s.sale_id) AS avg_order_value,
    SUM(s.quantity * s.unit_price) / COUNT(DISTINCT s.customer_id) AS revenue_per_customer,
    ROUND(
        (SUM(s.quantity * s.unit_price) - SUM(s.quantity * p.purchase_cost)) /
         SUM(s.quantity * s.unit_price) * 100,
        2
    ) AS region_gross_margin,
    COUNT(DISTINCT s.product_id) AS unique_products_sold
FROM sales_20807575 s
JOIN stores st USING (store_id)
JOIN products p USING (product_id)
CROSS JOIN total_revenue_all t
GROUP BY st.region;

CREATE OR REPLACE VIEW 8_kpi_customer_segmentation AS
WITH customer_metrics AS (
    SELECT 
        customer_id,
        DATEDIFF(MAX(CURDATE()), MAX(sale_date)) AS recency_days,
        COUNT(DISTINCT sale_id) AS frequency,
        SUM(quantity * unit_price) AS monetary,
        AVG(quantity * unit_price) AS avg_order_value
    FROM sales_20807575
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT 
        customer_id,
        recency_days,
        frequency,
        monetary,
        avg_order_value,
        NTILE(3) OVER (ORDER BY recency_days DESC) AS recency_score,
        NTILE(3) OVER (ORDER BY frequency) AS frequency_score,
        NTILE(3) OVER (ORDER BY monetary) AS monetary_score
    FROM customer_metrics
),
rfm_segments AS (
    SELECT
        customer_id,
        monetary,
        avg_order_value,
        CASE 
            WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('333', '323') THEN 'Champions'
            WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('322', '321', '312', '313') THEN 'Loyal Customers'
            WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('233', '232', '223') THEN 'Potential Loyalists'
            WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('311', '331', '332') THEN 'New Customers'
            WHEN CONCAT(recency_score, frequency_score, monetary_score) IN ('133', '132', '123') THEN 'At Risk'
            ELSE 'Need Attention'
        END AS segment_name
    FROM rfm_scores
)
SELECT
    segment_name,
    COUNT(customer_id) AS total_customers,
    ROUND(COUNT(customer_id) / (SELECT COUNT(*) FROM rfm_segments) * 100, 2) AS customer_percentage,
    SUM(monetary) AS total_revenue,
    ROUND(SUM(monetary) / (SELECT SUM(monetary) FROM rfm_segments) * 100, 2) AS revenue_percentage,
    ROUND(AVG(avg_order_value), 2) AS avg_order_value_per_customer
FROM rfm_segments
GROUP BY segment_name
ORDER BY total_revenue DESC;



CREATE OR REPLACE VIEW 9_kpi_customer_lifetime_value AS
SELECT 
    customer_id,
    MIN(sale_date) as first_purchase_date,
    MAX(sale_date) as last_purchase_date,
    COUNT(DISTINCT sale_id) as total_orders,
    SUM(quantity * unit_price) as total_spent,
    AVG(quantity * unit_price) as avg_order_value,
    DATEDIFF(MAX(sale_date), MIN(sale_date)) as customer_tenure_days,
    CASE 
        WHEN DATEDIFF(MAX(sale_date), MIN(sale_date)) > 0 
        THEN COUNT(DISTINCT sale_id) / (DATEDIFF(MAX(sale_date), MIN(sale_date)) / 30.0)
        ELSE COUNT(DISTINCT sale_id)
    END as orders_per_month
FROM sales_20807575
GROUP BY customer_id
HAVING total_orders > 0;

CREATE OR REPLACE VIEW 9a_kpi_customer_lifetime_value AS
WITH clv_ranked AS (
    SELECT 
        customer_id,
        total_spent,
        customer_tenure_days,
        total_orders,
        orders_per_month,
        NTILE(10) OVER (ORDER BY total_spent DESC) AS decile
    FROM 9_kpi_customer_lifetime_value
),
tenure_grouped AS (
    SELECT *,
           CASE 
               WHEN customer_tenure_days > 365 THEN 'Above 1 Year'
               ELSE '1 Year or Less'
           END AS tenure_group
    FROM 9_kpi_customer_lifetime_value
)
SELECT 
    -- Average CLV across all customers
    (SELECT ROUND(AVG(total_spent), 2) FROM 9_kpi_customer_lifetime_value) AS average_clv,

    -- Top 10% customers by CLV
    (SELECT ROUND(AVG(total_spent), 2) FROM clv_ranked WHERE decile = 1) AS top_10pct_avg_clv,
    (SELECT ROUND(SUM(total_spent) / (SELECT SUM(total_spent) FROM 9_kpi_customer_lifetime_value) * 100, 2) 
     FROM clv_ranked WHERE decile = 1) AS top_10pct_revenue_pct,

    -- Tenure impact
    (SELECT ROUND(AVG(total_spent / (customer_tenure_days / 30.0)), 2) 
     FROM tenure_grouped WHERE tenure_group = 'Above 1 Year') AS avg_revenue_per_month_high_tenure,
    (SELECT ROUND(SUM(total_spent) / (SELECT SUM(total_spent) FROM 9_kpi_customer_lifetime_value) * 100, 2)
     FROM tenure_grouped WHERE tenure_group = 'Above 1 Year') AS revenue_pct_high_tenure;





CREATE OR REPLACE VIEW 10_kpi_campaign_performance AS
WITH sales_in_campaign AS (
    SELECT
        c.campaign_id,
        s.sale_id,
        s.customer_id,
        s.quantity * s.unit_price AS sale_value
    FROM campaign c
    LEFT JOIN sales_20807575 s 
        ON c.store_id = s.store_id
       AND s.sale_date BETWEEN c.start_date AND c.end_date
)
SELECT 
    c.campaign_id,
    c.campaign_name,
    c.marketing_channel,
    COALESCE(st.region, 'Unknown Region') AS region,
    c.investment,

    -- Sales generated
    COUNT(DISTINCT sic.sale_id) AS sales_generated,

    -- Revenue
    COALESCE(SUM(sic.sale_value), 0) AS revenue_generated,

    -- Customer acquisition
    COUNT(DISTINCT sic.customer_id) AS customers_acquired,

    -- ROI %
    CASE 
        WHEN SUM(sic.sale_value) IS NULL OR SUM(sic.sale_value) = 0 THEN -100
        ELSE ROUND( ((SUM(sic.sale_value) - c.investment) / c.investment) * 100, 2 )
    END AS roi_percentage,

    -- Cost Per Acquisition (CPA)
    CASE 
        WHEN COUNT(DISTINCT sic.customer_id) = 0 THEN c.investment
        ELSE ROUND(c.investment / COUNT(DISTINCT sic.customer_id), 2)
    END AS customer_acquisition_cost

FROM campaign c
LEFT JOIN stores st ON c.store_id = st.store_id
LEFT JOIN sales_in_campaign sic ON sic.campaign_id = c.campaign_id
GROUP BY 
    c.campaign_id, 
    c.campaign_name,
    c.marketing_channel,
    c.investment,
    st.region
ORDER BY roi_percentage DESC;



CREATE OR REPLACE VIEW 11_kpi_monthly_business_overview AS
SELECT 
    YEAR(sale_date) AS sales_year,
    MONTH(sale_date) AS sales_month_number,
    MIN(DATE_FORMAT(sale_date, '%Y-%m')) AS sales_month,
    COUNT(DISTINCT sale_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity * unit_price) AS total_revenue,
    AVG(quantity * unit_price) AS avg_order_value,
    COUNT(DISTINCT product_id) AS unique_products_sold,
    COUNT(DISTINCT store_id) AS active_stores,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(quantity * unit_price)/COUNT(DISTINCT customer_id),2) AS revenue_per_customer,
    ROUND(SUM(quantity)/COUNT(DISTINCT sale_id),2) AS units_per_order,
    ROUND(COUNT(DISTINCT product_id)/COUNT(DISTINCT sale_id),2) AS avg_products_per_order
FROM sales_20807575
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY sales_year, sales_month_number;

CREATE OR REPLACE VIEW 12_kpi_sales_channel_performance AS
WITH total_revenue_all AS (
    SELECT SUM(quantity * unit_price) AS total_revenue
    FROM sales_20807575
)
SELECT 
    sales_channel,
    COUNT(DISTINCT sale_id) as total_orders,
    SUM(quantity * unit_price) as total_revenue,
    ROUND(SUM(quantity * unit_price) / MAX(total_revenue) * 100, 2) AS revenue_percentage,
    COUNT(DISTINCT customer_id) as unique_customers,
    AVG(quantity * unit_price) as avg_order_value,
    COUNT(DISTINCT product_id) as products_offered
FROM sales_20807575 s
JOIN stores st ON s.store_id = s.store_id
CROSS JOIN total_revenue_all t
GROUP BY sales_channel
ORDER BY total_revenue DESC;


-- comparative_store_kpis
CREATE OR REPLACE VIEW 13_kpi_store_kpis AS
WITH total_revenue_all AS (
    SELECT SUM(quantity * unit_price) AS total_revenue
    FROM sales_20807575
)
SELECT 
	st.Store_ID,
    st.region,
    st.city,
    st.type AS store_type,
    COUNT(DISTINCT s.sale_id) AS total_orders,
    COUNT(DISTINCT s.customer_id) AS unique_customers,
    SUM(s.quantity * s.unit_price) AS total_revenue,
    ROUND(SUM(s.quantity * s.unit_price) / MAX(total_revenue) * 100, 2) AS revenue_percentage,
    SUM(s.quantity * s.unit_price) / COUNT(DISTINCT s.sale_id) AS avg_order_value,
    SUM(s.quantity * s.unit_price) / COUNT(DISTINCT s.customer_id) AS revenue_per_customer,
    ROUND(
        (SUM(s.quantity * s.unit_price) - SUM(s.quantity * p.purchase_cost)) /
         SUM(s.quantity * s.unit_price) * 100,
        2
    ) AS region_gross_margin,
    COUNT(DISTINCT s.product_id) AS unique_products_sold
FROM sales_20807575 s
JOIN stores st USING (store_id)
JOIN products p USING (product_id)
CROSS JOIN total_revenue_all t
GROUP BY st.Store_ID, st.region, st.city, st.type;

