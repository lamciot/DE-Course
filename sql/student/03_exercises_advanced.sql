-- Buổi 3

-- ==============================================================================================================

-- TODO 1: Refactor business report bằng CTE nhiều bước.
-- ==============================================================================================================

with valid_orders as (
    select order_id, customer_id, created_at  
    from core.orders o
    where status = 'completed'
),
order_revenue as (
    select order_id, SUM(quantity * unit_price) as revenue
    from core.order_items
    group by order_id
),
monthly_base as (
    select
        DATE_TRUNC('month', vo.created_at) as month,
        COUNT(DISTINCT vo.order_id)        as orders,
        COUNT(DISTINCT vo.customer_id)     as customers,
        SUM(r.revenue)                     as revenue
    from valid_orders vo
    join order_revenue r using (order_id)
    group by 1
),
monthly_kpi as (
    select
        month,
        orders,
        customers,
        revenue,
        revenue / NULLIF(orders, 0)     as aov,       -- Average Order Value
        revenue / NULLIF(customers, 0)  as arpu,      -- Avg Revenue Per User
        LAG(revenue) OVER (order by month) as prev_revenue
    from monthly_base
)
select
    month,
    orders,
    customers,
    revenue,
    ROUND(aov, 2)   as aov,
    ROUND(arpu, 2)  as arpu,
    ROUND(100.0 * (revenue - prev_revenue) / NULLIF(prev_revenue, 0), 2) as mom_growth_pct
from monthly_kpi
order by month;

-- ==============================================================================================================

-- TODO 2: Running revenue theo ngày.
-- ==============================================================================================================

with daily as (
    select
        o.order_date::date as day,
        SUM(oi.quantity * oi.unit_price) as revenue
    from core.orders o
    join core.order_items oi using (order_id)
    where o.status = 'completed'
    group by 1
)
select
    day,
    revenue,
    SUM(revenue) OVER (
        order by day
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) as running_revenue
from daily
order by day;
-- ==============================================================================================================

-- TODO 3: DENSE_RANK product trong từng category.
-- ==============================================================================================================

with product_revenue as (
    select
        c.category_name ,
        p.product_id,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) as revenue
    from core.order_items oi
    join core.orders o      using (order_id)
    join core.products p    using (product_id)
    join core.categories c  using (category_id)
    where o.status = 'completed'
    group by 1, 2, 3
)
select
    category_name,
    product_name,
    revenue,
    DENSE_RANK() OVER (PARTITION BY category_name order by revenue DESC) as rank_in_category
from product_revenue
order by category_name, rank_in_category;

-- ==============================================================================================================

-- TODO 4: first_purchase, recency, frequency, monetary.
-- ==============================================================================================================

with customer_agg as (
    select
        o.customer_id,
        MIN(o.order_date)                    as first_purchase,
        MAX(o.order_date)                    as last_purchase,
        COUNT(DISTINCT o.order_id)           as frequency,
        SUM(oi.quantity * oi.unit_price)     as monetary
    from core.orders o
    join core.order_items oi using (order_id)
    where o.status = 'completed'
    group by o.customer_id
)
select
    customer_id,
    first_purchase,
    (CURRENT_DATE - last_purchase::date) as recency_days,
    frequency,
    monetary
from customer_agg
order by monetary DESC;

-- ==============================================================================================================

-- TODO 5: cohort_month × activity_month.
-- ==============================================================================================================

with customer_cohort as (
    select
        customer_id,
        DATE_TRUNC('month', MIN(created_at)) as cohort_month
    from core.orders o
    where status = 'completed'
    group by customer_id
),
activity as (
    select
        o.customer_id,
        cc.cohort_month,
        DATE_TRUNC('month', o.order_date) as activity_month
    from core.orders o
    join customer_cohort cc using (customer_id)
    where o.status = 'completed'
),
cohort_size as (
    select cohort_month, COUNT(*) as total_customers
    from customer_cohort
    group by cohort_month
),
cohort_activity as (
    select
        cohort_month,
        activity_month,
        COUNT(DISTINCT customer_id) as active_customers
    from activity
    group by 1, 2
)
select
    ca.cohort_month,
    ca.activity_month,
    (DATE_PART('year',  ca.activity_month) - DATE_PART('year',  ca.cohort_month)) * 12
  + (DATE_PART('month', ca.activity_month) - DATE_PART('month', ca.cohort_month)) as month_offset,
    ca.active_customers,
    cs.total_customers,
    ROUND(100.0 * ca.active_customers / cs.total_customers, 2) as retention_pct
from cohort_activity ca
join cohort_size cs using (cohort_month)
order by ca.cohort_month, ca.activity_month;

