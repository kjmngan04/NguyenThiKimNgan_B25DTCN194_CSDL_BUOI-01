SELECT TOP 3
    s.store_id,
    s.store_name,
    SUM(o.total_amount) AS total_revenue
FROM Orders o
JOIN Stores s 
    ON o.store_id = s.store_id
WHERE DATEPART(QUARTER, o.order_date) = DATEPART(QUARTER, GETDATE())
    AND YEAR(o.order_date) = YEAR(GETDATE())
GROUP BY s.store_id, s.store_name
ORDER BY total_revenue DESC;

WITH StoreRevenue AS (
    SELECT 
        SUM(od.quantity * od.unit_price) AS total_store_revenue
    FROM Orders o
    JOIN OrderDetails od
        ON o.order_id = od.order_id
    WHERE o.store_id = 5
        AND YEAR(o.order_date) = YEAR(GETDATE()) - 1
)

SELECT 
    p.product_id,
    p.product_name,
    SUM(od.quantity * od.unit_price) AS product_revenue,
    ROUND(
        SUM(od.quantity * od.unit_price) * 100.0 /
        sr.total_store_revenue, 2
    ) AS contribution_percent
FROM Orders o
JOIN OrderDetails od
    ON o.order_id = od.order_id
JOIN Products p
    ON od.product_id = p.product_id
CROSS JOIN StoreRevenue sr
WHERE o.store_id = 5
    AND YEAR(o.order_date) = YEAR(GETDATE()) - 1
GROUP BY 
    p.product_id,
    p.product_name,
    sr.total_store_revenue
ORDER BY contribution_percent DESC;

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spending
FROM Customers c
JOIN Orders o
    ON c.customer_id = o.customer_id
WHERE o.order_date >= '2024-01-01'
    AND o.order_date < '2025-01-01'
GROUP BY 
    c.customer_id,
    c.customer_name
HAVING SUM(o.total_amount) > 10000
ORDER BY total_spending DESC;

CREATE INDEX idx_orders_store_date
ON Orders(store_id, order_date);

CREATE INDEX idx_orders_customer_date
ON Orders(customer_id, order_date);

CREATE INDEX idx_orderdetails_order
ON OrderDetails(order_id);

CREATE INDEX idx_orderdetails_product
ON OrderDetails(product_id);

-- GIẢI THÍCH NGẮN GỌN
-- SUM() dùng để tính tổng doanh thu
-- COUNT() dùng để đếm số lượng đơn hàng
-- GROUP BY dùng để gom nhóm dữ liệu
-- HAVING dùng để lọc dữ liệu sau GROUP BY
-- INDEX giúp tăng tốc truy vấn
-- Tránh dùng YEAR(order_date) trong WHERE
-- vì sẽ làm giảm hiệu suất truy vấn