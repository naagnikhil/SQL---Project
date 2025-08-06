
-- 1. Who is the senior-most employee based on job title?
SELECT first_name, last_name, title
FROM Employee
ORDER BY title DESC
LIMIT 1;

-- 2. Which countries have the most invoices?
SELECT billing_country, COUNT(*) AS total_invoices
FROM Invoice
GROUP BY billing_country
ORDER BY total_invoices DESC;

-- 3. What are the top 3 values of total invoice?
SELECT total
FROM Invoice
ORDER BY total DESC
LIMIT 3;

-- 4. Which city has the best customers?
SELECT billing_city, SUM(total) AS total_revenue
FROM Invoice
GROUP BY billing_city
ORDER BY total_revenue DESC
LIMIT 1;

-- 5. Who is the best customer?
SELECT c.customer_id, c.first_name, c.last_name, SUM(i.total) AS total_spent
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 1;

-- 6. Return the email, first name, last name, & Genre of all Rock Music listeners
SELECT DISTINCT c.email, c.first_name, c.last_name, g.name AS genre
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Genre g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email;

-- 7. Top 10 rock bands by total track count
SELECT ar.name AS artist_name, COUNT(*) AS track_count
FROM Track t
JOIN Genre g ON t.genre_id = g.genre_id
JOIN Album al ON t.album_id = al.album_id
JOIN Artist ar ON al.artist_id = ar.artist_id
WHERE g.name = 'Rock'
GROUP BY ar.artist_id
ORDER BY track_count DESC
LIMIT 10;

-- 8. Tracks longer than average song length
SELECT name, milliseconds
FROM Track
WHERE milliseconds > (SELECT AVG(milliseconds) FROM Track)
ORDER BY milliseconds DESC;

-- 9. Amount spent by each customer on each artist
SELECT c.first_name, c.last_name, ar.name AS artist_name,
       ROUND(SUM(il.unit_price * il.quantity), 2) AS total_spent
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Album al ON t.album_id = al.album_id
JOIN Artist ar ON al.artist_id = ar.artist_id
GROUP BY c.customer_id, ar.artist_id
ORDER BY total_spent DESC;

-- 10. Most popular music Genre for each country
WITH GenrePurchase AS (
  SELECT c.country, g.name AS genre_name, COUNT(*) AS purchases
  FROM Customer c
  JOIN Invoice i ON c.customer_id = i.customer_id
  JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
  JOIN Track t ON il.track_id = t.track_id
  JOIN Genre g ON t.genre_id = g.genre_id
  GROUP BY c.country, g.genre_id
),
MaxGenre AS (
  SELECT country, MAX(purchases) AS max_purchases
  FROM GenrePurchase
  GROUP BY country
)
SELECT gp.country, gp.genre_name, gp.purchases
FROM GenrePurchase gp
JOIN MaxGenre mg ON gp.country = mg.country AND gp.purchases = mg.max_purchases
ORDER BY gp.country;

-- 11. Customer who spent the most on music in each country
WITH CustomerSpend AS (
  SELECT c.customer_id, c.first_name, c.last_name, c.country,
         SUM(i.total) AS total_spent
  FROM Customer c
  JOIN Invoice i ON c.customer_id = i.customer_id
  GROUP BY c.customer_id
),
MaxSpend AS (
  SELECT country, MAX(total_spent) AS max_spent
  FROM CustomerSpend
  GROUP BY country
)
SELECT cs.country, cs.first_name, cs.last_name, cs.total_spent
FROM CustomerSpend cs
JOIN MaxSpend ms ON cs.country = ms.country AND cs.total_spent = ms.max_spent
ORDER BY cs.country;
