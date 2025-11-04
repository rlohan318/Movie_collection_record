-- Create Database
CREATE DATABASE IF NOT EXISTS movie_collection;
USE movie_collection;

-- Tables Creation
CREATE TABLE genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE directors (
    director_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    nationality VARCHAR(50),
    birth_year INT
);

CREATE TABLE actors (
    actor_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    nationality VARCHAR(50),
    birth_year INT
);

CREATE TABLE movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    release_year INT,
    genre_id INT,
    director_id INT,
    runtime INT,
    rating DECIMAL(3,1),
    personal_rating DECIMAL(3,1),
    watch_count INT DEFAULT 0,
    last_watched DATE,
    format VARCHAR(20),
    is_owned BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id),
    FOREIGN KEY (director_id) REFERENCES directors(director_id)
);

CREATE TABLE movie_actors (
    movie_id INT,
    actor_id INT,
    role_name VARCHAR(100),
    is_lead_role BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (movie_id, actor_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (actor_id) REFERENCES actors(actor_id)
);

CREATE TABLE watch_history (
    watch_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT,
    watch_date DATE,
    rating_given DECIMAL(3,1),
    notes TEXT,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);


-- Insert sample genres
INSERT INTO genres (genre_name) VALUES 
('Action'), ('Drama'), ('Comedy'), ('Sci-Fi'), ('Thriller'),
('Horror'), ('Romance'), ('Adventure'), ('Fantasy'), ('Mystery');

-- Insert sample directors
INSERT INTO directors (first_name, last_name, nationality, birth_year) VALUES 
('Christopher', 'Nolan', 'British', 1970),
('Steven', 'Spielberg', 'American', 1946),
('Quentin', 'Tarantino', 'American', 1963),
('James', 'Cameron', 'Canadian', 1954),
('Martin', 'Scorsese', 'American', 1942);

-- Insert sample actors
INSERT INTO actors (first_name, last_name, nationality, birth_year) VALUES 
('Leonardo', 'DiCaprio', 'American', 1974),
('Tom', 'Hanks', 'American', 1956),
('Meryl', 'Streep', 'American', 1949),
('Brad', 'Pitt', 'American', 1963),
('Scarlett', 'Johansson', 'American', 1984);

-- Insert sample movies
INSERT INTO movies (title, release_year, genre_id, director_id, runtime, rating, personal_rating, watch_count, format) VALUES 
('Inception', 2010, 4, 1, 148, 8.8, 9.0, 3, 'Blu-ray'),
('The Dark Knight', 2008, 1, 1, 152, 9.0, 9.5, 5, '4K UHD'),
('Pulp Fiction', 1994, 5, 3, 154, 8.9, 8.5, 2, 'DVD'),
('Forrest Gump', 1994, 2, 2, 142, 8.8, 9.2, 4, 'Digital'),
('Titanic', 1997, 2, 4, 195, 7.9, 8.0, 2, 'Blu-ray');

-- Insert movie-actor relationships
INSERT INTO movie_actors (movie_id, actor_id, role_name, is_lead_role) VALUES 
(1, 1, 'Dom Cobb', TRUE),
(2, 1, 'Leonardo DiCaprio', FALSE),
(4, 2, 'Forrest Gump', TRUE),
(5, 4, 'Brad Pitt', TRUE);

-- Insert watch history
INSERT INTO watch_history (movie_id, watch_date, rating_given, notes) VALUES 
(1, '2024-01-15', 9.0, 'Mind-blowing concept'),
(1, '2024-03-20', 9.0, 'Even better on rewatch'),
(2, '2024-02-10', 9.5, 'Best superhero movie'),
(4, '2024-01-05', 9.2, 'Emotional and inspiring');


-- 1. Basic movie information with director and genre
SELECT 
    m.title,
    m.release_year,
    g.genre_name,
    CONCAT(d.first_name, ' ', d.last_name) AS director,
    m.runtime,
    m.rating AS imdb_rating,
    m.personal_rating,
    m.watch_count
FROM movies m
JOIN genres g ON m.genre_id = g.genre_id
JOIN directors d ON m.director_id = d.director_id
ORDER BY m.personal_rating DESC;

-- 2. Movies by watch count (most watched)
SELECT 
    title,
    watch_count,
    last_watched
FROM movies
WHERE watch_count > 0
ORDER BY watch_count DESC;

-- 3. Actors and their movies
SELECT 
    CONCAT(a.first_name, ' ', a.last_name) AS actor,
    m.title,
    ma.role_name,
    m.release_year
FROM movie_actors ma
JOIN actors a ON ma.actor_id = a.actor_id
JOIN movies m ON ma.movie_id = m.movie_id
ORDER BY a.last_name, m.release_year;

-- 4. Director statistics
SELECT 
    CONCAT(d.first_name, ' ', d.last_name) AS director,
    COUNT(m.movie_id) AS movie_count,
    AVG(m.personal_rating) AS avg_personal_rating,
    SUM(m.watch_count) AS total_watches
FROM directors d
LEFT JOIN movies m ON d.director_id = m.director_id
GROUP BY d.director_id
HAVING movie_count > 0;

-- 5. Genre analysis
SELECT 
    g.genre_name,
    COUNT(m.movie_id) AS movie_count,
    AVG(m.personal_rating) AS avg_rating,
    AVG(m.watch_count) AS avg_watches
FROM genres g
LEFT JOIN movies m ON g.genre_id = m.genre_id
GROUP BY g.genre_id
HAVING movie_count > 0
ORDER BY avg_rating DESC;

-- 6. Recently watched movies
SELECT 
    m.title,
    wh.watch_date,
    wh.rating_given,
    wh.notes
FROM watch_history wh
JOIN movies m ON wh.movie_id = m.movie_id
ORDER BY wh.watch_date DESC
LIMIT 10;

-- 7. Movies with highest rewatch value
SELECT 
    title,
    watch_count,
    personal_rating,
    (watch_count * personal_rating) AS rewatch_score
FROM movies
WHERE watch_count > 1
ORDER BY rewatch_score DESC;

-- 8. Lead actors and their movies
SELECT 
    m.title,
    CONCAT(a.first_name, ' ', a.last_name) AS lead_actor,
    ma.role_name
FROM movie_actors ma
JOIN actors a ON ma.actor_id = a.actor_id
JOIN movies m ON ma.movie_id = m.movie_id
WHERE ma.is_lead_role = TRUE;



-- Create a comprehensive movie view
CREATE VIEW movie_details AS
SELECT 
    m.movie_id,
    m.title,
    m.release_year,
    g.genre_name,
    CONCAT(d.first_name, ' ', d.last_name) AS director,
    m.runtime,
    m.rating AS imdb_rating,
    m.personal_rating,
    m.watch_count,
    m.format,
    m.last_watched
FROM movies m
JOIN genres g ON m.genre_id = g.genre_id
JOIN directors d ON m.director_id = d.director_id;

-- Stored procedure to add a new movie watch
DELIMITER $$
CREATE PROCEDURE log_movie_watch(
    IN p_movie_id INT,
    IN p_watch_date DATE,
    IN p_rating DECIMAL(3,1),
    IN p_notes TEXT
)
BEGIN
    -- Insert into watch history
    INSERT INTO watch_history (movie_id, watch_date, rating_given, notes)
    VALUES (p_movie_id, p_watch_date, p_rating, p_notes);
    
    -- Update movie watch count and last watched date
    UPDATE movies 
    SET watch_count = watch_count + 1,
        last_watched = p_watch_date
    WHERE movie_id = p_movie_id;
END$$
DELIMITER ;

-- Function to get average personal rating by director
DELIMITER $$
CREATE FUNCTION get_director_avg_rating(p_director_id INT)
RETURNS DECIMAL(3,1)
READS SQL DATA
BEGIN
    DECLARE avg_rating DECIMAL(3,1);
    
    SELECT AVG(personal_rating) INTO avg_rating
    FROM movies
    WHERE director_id = p_director_id;
    
    RETURN avg_rating;
END$$
DELIMITER ;


-- Usage of the stored procedure
CALL log_movie_watch(1, '2024-12-01', 9.5, 'Third watch - still amazing!');

-- Usage of the function
SELECT 
    CONCAT(first_name, ' ', last_name) AS director,
    get_director_avg_rating(director_id) AS avg_personal_rating
FROM directors;

-- Movies with rating difference (personal vs IMDB)
SELECT 
    title,
    rating AS imdb_rating,
    personal_rating,
    (personal_rating - rating) AS rating_difference
FROM movies
ORDER BY ABS(personal_rating - rating) DESC;

-- Monthly watch statistics
SELECT 
    YEAR(watch_date) AS year,
    MONTH(watch_date) AS month,
    COUNT(*) AS watches,
    AVG(rating_given) AS avg_rating
FROM watch_history
GROUP BY YEAR(watch_date), MONTH(watch_date)
ORDER BY year DESC, month DESC;