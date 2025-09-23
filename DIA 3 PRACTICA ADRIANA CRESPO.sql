
-- Utilice la base de datos Sakila.
-- Obtenga todos los datos de las tablas actor, film y customer.
SELECT * FROM actor;
SELECT * FROM film;
SELECT * FROM customer;
-- Obtener títulos de películas.
SELECT title FROM film;
-- Obtén una lista única de idiomas de las películas bajo el alias language. 
-- Ten en cuenta que no te pedimos que obtengas el idioma de cada película,
--  pero es un buen momento para pensar cómo podrías obtener esa información en el futuro.

SELECT DISTINCT name AS language FROM language;
 
-- 5.1 ¿Averigua cuántas tiendas tiene la empresa?
SELECT COUNT(store_id) FROM store;

-- 5.2 ¿Averigua cuántos empleados tiene la empresa?
SELECT COUNT(staff_id) FROM staff;

-- 5.3 ¿Devolver una lista solo con los nombres de los empleados?
SELECT DISTINCT first_name FROM staff;

-- Seleccione todos los actores con el nombre Scarlett.
SELECT *
FROM actor
WHERE first_name = 'Scarlett';

-- Seleccione todos los actores con el apellido Johansson.
SELECT *
FROM actor 
WHERE last_name = 'Johansson';

-- 8. ¿Cuántas películas están disponibles para alquilar?
SELECT COUNT(film_id) AS alquiler_disp FROM inventory;

-- 9. ¿Cuántas películas se han alquilado?
SELECT COUNT(rental_id) AS num_alquiladas FROM rental;

-- 10. ¿Cuál es el período de alquiler más corto y más largo?
SELECT 
  MIN(rental_duration) AS min_period,
  MAX(rental_duration) AS max_period
FROM film;
 
-- 11. ¿Cuál es la duración más corta y más larga de una película? Nombra los valores max_durationy min_duration.
SELECT film_id, length FROM film;

SELECT 
	MIN(length) AS min_duration,
    MAX(length) AS max_duration
FROM film;

-- 12. ¿Cuál es la duración media de las peliculas con ID 4,5 y 9?
SELECT AVG(length) AS avg_duration
FROM film
WHERE film_id IN (4,5,9);

-- 13. ¿Cuál es la duración promedio de las películas expresada en formato (horas, minutos)?
SELECT 
  FLOOR(AVG(length) / 60) AS avg_hours,
  FLOOR(MOD(AVG(length), 60)) AS avg_minutes
FROM film;

-- 14. ¿Cuántas películas duran más de 3 horas?
SELECT COUNT(*) AS films_more_3_hours
FROM film
WHERE length > 180;

-- 15. Formatee el nombre y el correo electrónico de Mary SMITH - mary.smith@sakilacustomer.org , 
-- por ADAM SCOTT con email adam.scott@sakilacustomer.org
UPDATE customer
SET email = 'adam.scott@sakilacustomer.org' 
WHERE first_name = 'Mary SMITH';

UPDATE customer
SET first_name = 'ADAM SCOTT' 
WHERE email = 'adam.scott@sakilacustomer.org';

-- 16. ¿Cuál es la duración total con el titulo mas largo? Muestra el titulo, 
-- la longitud del titulo y la duracion de la pelicula

SELECT title, LENGTH(title) AS longitud_title, length AS duracion
FROM film
WHERE LENGTH(title)= 
	(SELECT MAX(LENGTH(title)) FROM film);
