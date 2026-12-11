-- Buổi 2: 10 business questions
-- TODO 1: Tổng số khách hàng active theo city
select count(c.customer_id), c.city 
from core.customers c
group by c.city,c.status
having c.status = 'active'

-- TODO 2: Top 10 sản phẩm có unit_price cao nhất
select distinct p.product_name, oi.unit_price
from core.order_items oi 
inner join core.products p using (product_id)
group by p.product_name, oi.unit_price
order by oi.unit_price DESC
limit 10

-- TODO 3: Số đơn theo ngày và status
select count(o.order_id), o.status,  date_trunc('day', o.created_at) as day
FROM core.orders o
group by day, o.status
ORDER BY day

-- TODO 4: Revenue/AOV của completed orders theo tháng
select sum(oi.unit_price * oi.quantity - oi.discount_amount) as revenue, date_trunc('month', o.created_at) as month
FROM core.orders o
inner join core.order_items oi using (order_id)
group by month, o.status
having o.status = 'completed'
ORDER BY month

-- TODO 5: Revenue theo category
select c.category_id, sum(oi.unit_price * oi.quantity - oi.discount_amount) as revenue
FROM core.order_items oi
inner join core.products p using (product_id)
inner join core.categories c using (category_id)
group by c.category_id

-- TODO 6: Top 10 customers theo revenue
select c.full_name, sum(oi.unit_price * oi.quantity - oi.discount_amount) as revenue
FROM core.orders o 
inner join core.order_items oi using (order_id)
inner join core.customers c using (customer_id)
group by c.full_name 
order by revenue desc
limit 10

-- TODO 7: Top 10 products theo quantity
select p.product_id , p.product_name, oi.quantity 
from core.order_items oi
inner join core.products p  using (product_id)
group by p.product_id , oi.quantity 
order by oi.quantity desc
limit 10

-- TODO 8: Payment success rate
select count(*), count(case when p.payment_status = 'success' then 1 end)*100 / count(*)
from core.payments p 

-- TODO 9: Revenue theo channel
select o.channel , sum(oi.unit_price * oi.quantity - oi.discount_amount) as revenue
FROM core.orders o 
inner join core.order_items oi using (order_id)
group by o.channel
order by revenue desc

-- TODO 10: Đối soát SUM(order_total) với tổng item net amount

--Q1: tất cả orders có total_amount > 100.
select * from core.orders where order_total  >100

--Q2: customers chưa có order nào
select c.customer_id, c.full_name
from core.customers c
left join core.orders o using (customer_id)
group by c.customer_id, o.order_total
having o.order_total = 0 or o.order_total is null
-- 6

--Q3: top 10 customers theo tổng chi tiêu
select c.customer_id, c.full_name, sum(o.order_total)
from core.customers c
inner join core.orders o using (customer_id)
group by c.customer_id
order by sum(o.order_total) DESC
limit 10

--Q4: đếm số customers khác nhau có đơn hàng
select count(distinct o.customer_id) from orders o
-- 994

--Q5: 5 orders mới nhất theo order_date
select * 
from core.orders o
ORDER BY o.created_at
DESC LIMIT 5

--Q6: Tổng doanh thu theo từng tháng
select sum(o.order_total), date_trunc('month', o.created_at) as month
FROM core.orders o
where o.status = 'completed'
group by month
ORDER BY month

--Q7: Trung bình giá trị đơn hàng theo từng customer
select c.customer_id, c.full_name , avg(o.order_total)
FROM core.orders o
inner join core.customers c using (customer_id)
group by c.customer_id

--Q8: Số lượng đơn hàng theo từng order_status.
select o.status, count(distinct o.order_id )
FROM core.orders o
group by o.status

--Q9: Tổng doanh thu theo category
select distinct c.category_id, c.category_name,  sum(o.unit_price * o.quantity - o.discount_amount) as revenue ,  count(distinct o.order_id)
FROM core.categories c
join core.products p using (category_id)
join core.order_items o using (product_id)
group by c.category_id
order by c.category_id asc


--Q10: categories có tổng doanh thu > 1000.
select distinct c.category_id, c.category_name,  sum(o.unit_price * o.quantity - o.discount_amount) ,  count(distinct o.order_id)
FROM core.categories c
join core.products p using (category_id)
join core.order_items o using (product_id)
group by c.category_id
having sum(o.unit_price * o.quantity - o.discount_amount) > 1000	
