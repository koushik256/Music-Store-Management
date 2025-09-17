create database music_store;
use music_store;

CREATE TABLE Genre (
	genre_id INT PRIMARY KEY,
	name VARCHAR(120)
);

CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY,
	name VARCHAR(120)
);

CREATE TABLE Employee (
	employee_id INT PRIMARY KEY,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
  levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);

CREATE TABLE Customer (
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);

CREATE TABLE Artist (
	artist_id INT PRIMARY KEY,
	name VARCHAR(120)
);

CREATE TABLE Album (
	album_id INT PRIMARY KEY,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);

CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(200),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(220),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);

CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY,
	name VARCHAR(255)
);

CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA INFILE  'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv'
INTO TABLE  track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);

-- 1. Who is the senior most employee based on job title? 

SELECT employee_id, first_name, last_name, title
FROM Employee
ORDER BY title DESC
LIMIT 1;

-- We need to find the senior most employee from the employee table, and we use order by to find the senior most, and limit to restrict it to one

-- 2. Which countries have the most Invoices?

SELECT billing_country, COUNT(*) AS num_invoices
FROM Invoice
GROUP BY billing_country
ORDER BY num_invoices DESC;

-- To find which countries have the most invoices, we use the count(*) function by grouping them by countries, and find the countries with most invoices, we order them in descending order

-- 3. What are the top 3 values of total invoice?

SELECT invoice_id, total
FROM Invoice
ORDER BY total DESC
LIMIT 3;

-- To find the top 3 values of total invoices, we select the total column order by descending and limit it to 3

-- 4. Which city has the best customers? - We would like to throw a promotional Music Festival in the city we made the most money. Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals

SELECT billing_city, SUM(total) AS total_sales
FROM Invoice
GROUP BY billing_city
ORDER BY total_sales DESC
LIMIT 1;

-- To find the city with best customers we select the sum of the total column, group it by billing_city and order it in descending

-- 5. Who is the best customer? - The customer who has spent the most money will be declared the best customer. Write a query that returns the person who has spent the most money

SELECT c.first_name, c.last_name, SUM(i.total) AS total_spent
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 1;

-- To find the best customer we select the first and last name columns, find the sum of the total column in invoice table, join it to the names in the customer table, group it by customer_id and order it in descending

-- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. Return your list ordered alphabetically by email starting with A

SELECT c.email, c.first_name, c.last_name, g.name AS genre
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Genre g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email;

-- To find the email with the required details in alphabetical order we select the names from the customer table and join it to invoice,invoiceLine, track, and genre tables with their respective ids, and select where genre name is rock and order it by email from customer table

-- 7. Let's invite the artists who have written the most rock music in our dataset. Write a query that returns the Artist name and total track count of the top 10 rock bands 

SELECT a.name AS artist, COUNT(t.track_id) AS total_tracks
FROM Artist a
JOIN Album al ON a.artist_id = al.artist_id
JOIN Track t ON al.album_id = t.album_id
JOIN Genre g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
GROUP BY a.artist_id
ORDER BY total_tracks DESC
LIMIT 10;

-- To find the top 10 artitst with the most rock music we use the count function and select the name in artist table and join it to album, track and genre tables where genre name is rock and group by artist_id and order in descending

-- 8. Return all the track names that have a song length longer than the average song length.- Return the Name and Milliseconds for each track. Order by the song length, with the longest songs listed first

SELECT t.name AS track_name, t.milliseconds
FROM Track t
WHERE t.milliseconds > (SELECT AVG(milliseconds) FROM Track)
ORDER BY t.milliseconds DESC;

-- To find the track names with song length longer than average song length we select the name in track, and compare milliseconds and average of milliseconds, and order by descending

-- 9. Find how much amount is spent by each customer on artists? Write a query to return customer name, artist name and total spent

SELECT c.first_name, c.last_name, a.name AS artist, SUM(il.unit_price * il.quantity) AS total_spent
FROM Customer c
JOIN Invoice i ON c.customer_id = i.customer_id
JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Album al ON t.album_id = al.album_id
JOIN Artist a ON al.artist_id = a.artist_id
GROUP BY c.customer_id, a.artist_id
ORDER BY total_spent DESC;

-- To find the amount spent by each customer we select the names of the customer, and sum of product of unit_price and quantity from customer table and join with invoice, invoiceline, track, album and artist tables and group by customer_id and artist_id and order in descending

-- 10. We want to find out the most popular music Genre for each country. We determine the most popular genre as the genre with the highest amount of purchases. Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared, return all Genres

SELECT i.billing_country, g.name AS genre, SUM(il.quantity) AS genre_sales
FROM Invoice i
JOIN InvoiceLine il ON i.invoice_id = il.invoice_id
JOIN Track t ON il.track_id = t.track_id
JOIN Genre g ON t.genre_id = g.genre_id
GROUP BY i.billing_country, g.genre_id
ORDER BY i.billing_country, genre_sales DESC;

-- To find the most popular genre for each country we select the sum of quantity from invoice table and join it to invoiceline, track and genre tables, and group it by billing_country and order it in desceding of sum of quantity

-- 11. Write a query that determines the customer that has spent the most on music for each country. Write a query that returns the country along with the top customer and how much they spent. For countries where the top amount spent is shared, provide all customers who spent this amount

SELECT i.billing_country, c.first_name, c.last_name, SUM(i.total) AS total_spent
FROM Invoice i
JOIN Customer c ON i.customer_id = c.customer_id
GROUP BY i.billing_country, c.customer_id
ORDER BY i.billing_country, total_spent DESC;

-- To find the customer who has spent the most on music for each country, we select the names of the customer, and sum of the total column from invoice table and join it to customer table, group it by billing_country, and order it in descending of sum of total