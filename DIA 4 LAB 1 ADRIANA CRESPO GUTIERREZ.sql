-- ¿Cuál es la cantidad total que gastó cada cliente en el restaurante?
SELECT s.customer_id, SUM(m.price) AS total_gastado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- ¿Cuántos días ha visitado cada cliente el restaurante?
SELECT customer_id, COUNT(DISTINCT order_date) AS dias_visitados
FROM sales
GROUP BY customer_id;

-- ¿Cuál fue el primer artículo del menú comprado por cada cliente?
SELECT DISTINCT s.customer_id, m.product_name
FROM sales s
JOIN menu m ON s.product_id = m.product_id
WHERE (s.customer_id, s.order_date) IN (
        SELECT customer_id, MIN(order_date)
        FROM sales
        GROUP BY customer_id
    );

-- ¿Cuál es el artículo más comprado en el menú y cuántas veces lo compraron todos los clientes?
SELECT m.product_name, COUNT(*) AS total_ventas
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY total_ventas DESC
LIMIT 1;

-- ¿Qué artículo fue el más popular para cada cliente? -- revisar 
SELECT s.customer_id, m.product_name, COUNT(*) AS total_compras
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id, m.product_name
HAVING COUNT(*) = (SELECT MAX(cnt)
        FROM (SELECT COUNT(*) AS cnt
            FROM sales s2
            WHERE s2.customer_id = s.customer_id
            GROUP BY s2.product_id
        ) AS counts_per_product
    );

-- ¿Qué artículo compró primero el cliente después de convertirse en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mem.join_date AND (s.customer_id, s.order_date) IN (
        SELECT customer_id, MIN(order_date)
        FROM sales
        WHERE order_date >= (SELECT join_date FROM members WHERE members.customer_id = sales.customer_id)
        GROUP BY customer_id
    );

-- ¿Qué artículo se compró justo antes de que el cliente se convirtiera en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
        SELECT MAX(order_date)
        FROM sales
        WHERE customer_id = s.customer_id AND order_date < mem.join_date
    );

-- ¿Cuál es el total de artículos y la cantidad gastada por cada miembro antes de convertirse en miembro?
SELECT s.customer_id, COUNT(*) AS total_articulos, SUM(m.price) AS total_gastado
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date < mem.join_date
GROUP BY s.customer_id;

-- Si cada \$1 gastado equivale a 10 puntos y el sushi tiene un multiplicador de puntos 2x, 
-- ¿Cuántos puntos tendría cada cliente?
SELECT s.customer_id, sum(
         mn.price * 10 * CASE WHEN mn.product_name = 'sushi' THEN 2 ELSE 1 END
       ) as puntos
FROM sales s
JOIN menu mn ON mn.product_id = s.product_id
GROUP BY s.customer_id; -- SIN SER MIEMBROS

-- solo miembros
SELECT s.customer_id, SUM(
        mn.price * 10 * 
        CASE 
            WHEN mn.product_name = 'sushi' THEN 2 
            ELSE 1 
        END
    ) AS puntos
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu mn ON s.product_id = mn.product_id
WHERE s.order_date >= mb.join_date
GROUP BY s.customer_id;

-- Suposición: Solo los clientes que son miembros reciben puntos al comprar artículos, 
-- los puntos los reciben en las órdenes iguales o posteriores a la fecha en la que se 
-- convierten en miembros.


-- En la primera semana después de que un cliente se une al programa (incluida la fecha de ingreso),
-- gana el doble de puntos en todos los artículos, no solo en sushi. 
-- ¿Cuántos puntos tienen los clientes A y B a fines de enero?
SELECT s.customer_id,
    SUM(
        CASE
            WHEN s.order_date BETWEEN mem.join_date AND DATE_ADD(mem.join_date, INTERVAL 6 DAY)
                THEN m.price * 10 * 2  -- doble de puntos en la primera semana
            WHEN m.product_name = 'sushi'
                THEN m.price * 10 * 2  
            ELSE m.price * 10         
        END
    ) AS total_puntos
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mem.join_date AND s.order_date <= '2021-01-31'
GROUP BY s.customer_id;

-- Suposición: Solo los clientes que son miembros reciben puntos al comprar artículos, 
-- los puntos los reciben en las órdenes iguales o posteriores a la fecha en la que se 
-- convierten en miembros. Solo las órdenes de la primera semana en la que se convierten 
-- en miembros suman 20 puntos para todos los artículos.