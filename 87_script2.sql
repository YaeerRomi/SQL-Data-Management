USE assign2db;

-- Part 1 SQL Updates

-- Display Data
SELECT * FROM customer;

-- Update customer
UPDATE customer
SET firstname = 'Wonder',
    lastname = 'Women'
WHERE firstname = "Super" AND  lastname = "Man";

-- Display Data
SELECT * FROM purchases;

-- Update Purchases
UPDATE purchases AS p
JOIN customer AS c 
ON p.cusID = c.cusID
SET p.quantity = 5
WHERE c.firstname = 'Sideshow'; 

-- Display Daya
SELECT * FROM customer;

-- Update customer
UPDATE customer AS c
JOIN agent AS a
ON c.agentID = a.agentID
SET c.city = 'Boston'
WHERE a.firstname = 'Regis';

-- Display all changes
SELECT * FROM customer;
SELECT * FROM purchases;


-- Part 2 SQL Inserts

SELECT * FROM agent;
SELECT * FROM customer;
SELECT * FROM purchases;

-- Insert agent
INSERT INTO agent VALUES ('17', 'John', 'Snow', 'Toronto', 73);

INSERT INTO product VALUES ('17', '8 Iron', 100.00, 3);

INSERT INTO customer VALUES ('17', 'Rob', 'Stark', 'Toronto', '1234567890', 17);

INSERT INTO purchases VALUES ('17', '17', 1 );

-- Check tables
SELECT * FROM product;
SELECT * FROM agent;
SELECT * FROM customer;
SELECT * FROM purchases;


-- Part 3 SQL Queries

-- Query 1 
SELECT description FROM product;

-- Query 2

SELECT DISTINCT city FROM customer;

-- Query 3
SELECT * 
FROM agent
ORDER BY city ASC;

-- Query 4
SELECT firstname, lastname
FROM customer
WHERE city = 'Springfield';

-- Query 5
SELECT c.lastname
FROM  customer  AS c
JOIN agent AS a ON a.agentID = c.agentID
WHERE a.firstname = 'Hugh';

-- Query 6
SELECT description
FROM product
WHERE lower(description) LIKE '%pad%';

-- Query 7
SELECT c.firstname, c.lastname, p.description, pu.quantity
FROM purchases AS pu
JOIN customer AS c ON c.cusID = pu.cusID
JOIN product AS p ON p.prodID = pu.prodID
ORDER BY c.lastname, c.firstname, p.description;

-- Query 8
SELECT SUM(pu.quantity) AS "Homer's Total Purchases"
FROM purchases AS pu
JOIN customer  AS c ON c.cusID = pu.cusID
WHERE c.firstname = 'Homer';

-- Query 9
SELECT c.firstname, c.lastname, SUM(pu.quantity) AS total_quantity
FROM purchases AS pu
JOIN customer AS c ON c.cusID = pu.cusID
GROUP BY c.cusID, c.firstname, c.lastname
ORDER BY total_quantity DESC, c.lastname, c.firstname;

-- Query 10
SELECT p.description, p.quantityonhand
FROM product AS p
LEFT JOIN purchases AS pu ON pu.prodID = p.prodid
WHERE pu.prodID IS NULL
ORDER BY p.description;

-- Query 11
SELECT a.firstname AS agent_firstname,
	a.lastname AS agent_lastname,
	c.firstname AS customer_firstname,
	c.lastname AS customer_lastname,
	a.city
FROM customer AS c
JOIN agent AS a ON a.agentID = c.agentID
WHERE a.city = c.city
ORDER BY a.city, a.lastname, c.lastname;

-- Query 12
SELECT (
SELECT SUM(pu.quantity) 
FROM purchases AS pu
JOIN product AS p on p.prodID = pu.prodID
WHERE LOWER(p.description) LIKE '%knee pad%'
) AS  "Total Knee Pads Purchased",
( 
SELECT SUM(p.quantityonhand)
FROM product AS p
WHERE LOWER(p.description) LIKE '%knee pad%'
) AS "Knee Pads In Stock";

-- Query 13
SELECT p.prodID, p.description, COUNT(DISTINCT pu.cusID) AS customer_count
FROM purchases AS pu
JOIN product AS p ON p.prodID = pu.prodID
GROUP BY p.prodID, p.description
HAVING COUNT(DISTINCT pu.cusID) >= 2
ORDER BY customer_count DESC, p.description;

-- Query 14
SELECT a.firstname, a.lastname, 
CONCAT('$', FORMAT( SUM(p.cost * pu.quantity) * (a.commission / 100.0), 2)) AS "Highest Commission Payment"
FROM agent AS a
JOIN customer AS c ON c.agentID = a.agentID
JOIN purchases AS pu on pu.cusID = c.cusID
JOIN product as p ON p.prodID = pu.prodID
GROUP BY a.agentID, a.firstname, a.lastname
ORDER BY SUM(p.cost * pu.quantity) * (a.commission / 100.0) DESC
LIMIT 1;

-- Query 15 - Top 5 cities by total customer spend
SELECT c.city, 
CONCAT('$', FORMAT(SUM(p.cost * pu.quantity), 2)) AS total_sales
FROM purchases as pu
JOIN customer as c on c.cusID = pu.cusID
JOIN product AS p on p.prodID = pu.prodID
GROUP BY c.city
ORDER BY SUM(p.cost * pu.quantity) DESC
LIMIT 5;


-- Part 4 SQL Views/Deletes
CREATE OR REPLACE VIEW v_customer_purchase_lines AS
SELECT
c.cusID,
c.firstname AS customer_firstname,
c.lastname AS customer_lastname,
p.prodID,
p.description AS product_description,
pu.quantity,
p.cost,
(pu.quantity * p.cost) AS line_total
FROM purchases AS pu
JOIN customer AS c ON c.cusID = pu.cusID
JOIN product AS p ON p.prodID = pu.prodID;

-- Prove view works
SELECT *
FROM v_customer_purchase_lines
ORDER BY customer_lastname, customer_firstname, product_description;

-- Spend more than 100 dollars
SELECT *
FROM v_customer_purchase_lines
WHERE line_total > 100
ORDER BY line_total DESC;

-- Show product table
SELECT * FROM product
ORDER BY prodID;

-- Delete product id = 44
DELETE FROM product
WHERE prodID = 44;
-- Since there is a foreign key on purchases of prodID
-- This will not work

-- Prove delete worked
SELECT * FROM product
WHERE prodID = 44;

-- Show all data (agent)
SELECT * FROM agent
ORDER BY agentID;

DELETE FROM agent
WHERE city = 'Ottawa';
-- If no customer reference these agents they will be deleted
-- Otherwise, they wont be deleted becuase customer has customer.agentID

-- Prove delete worked
SELECT * FROM agent
WHERE city = 'Ottawa';

-- DELETE all the agents from Bedrock
DELETE FROM agent
WHERE city = 'Bedrock';
-- If no customer reference these agents they will be deleted 
-- Otherwise, they wont be deleted becuase customer has customer.agentID
