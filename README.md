Here’s a **professional and complete `README.md`** file for your SQL project — clean, clear, and structured as if you’re publishing it on GitHub or submitting it for academic grading.

---

````markdown
# 🎬 Movie Collection Database

A **comprehensive SQL-based movie collection management system** designed to track movies, genres, directors, actors, personal ratings, and detailed watch history.  
This project demonstrates advanced SQL concepts such as **joins, views, stored procedures, and functions** in a real-world context.

---

## 📘 Overview

The database models a personal movie collection and supports features like:
- Storing detailed movie metadata (genre, director, runtime, format, etc.)
- Tracking watch history with custom ratings and notes
- Managing actor–movie relationships with lead roles
- Computing statistics by genre, director, and rewatch frequency

---

## ⚙️ Database Setup

### 1. Create and Select Database
```sql
CREATE DATABASE IF NOT EXISTS movie_collection;
USE movie_collection;
````

### 2. Tables Included

| Table           | Description                                                          |
| --------------- | -------------------------------------------------------------------- |
| `genres`        | Stores all movie genres.                                             |
| `directors`     | Contains director details such as name, nationality, and birth year. |
| `actors`        | Holds actor details similar to directors.                            |
| `movies`        | Central table containing movie metadata and ratings.                 |
| `movie_actors`  | Junction table linking movies and actors with roles.                 |
| `watch_history` | Logs every movie watch event with date, rating, and notes.           |

---

## 🧱 Schema Relationships

```
genres (1) ────< movies >──── (1) directors
                     │
                     │
                     ├──< movie_actors >── actors
                     │
                     └──< watch_history
```

**Key Concepts Used:**

* One-to-many and many-to-many relationships
* Foreign key constraints
* Aggregations and joins
* Stored procedures and user-defined functions

---

## 🧩 Sample Data

The project preloads data for:

* **10 genres** (Action, Drama, Comedy, etc.)
* **5 directors** (Christopher Nolan, Steven Spielberg, etc.)
* **5 actors** (Leonardo DiCaprio, Tom Hanks, etc.)
* **5 movies** (Inception, Titanic, etc.)
* **Watch history** with realistic timestamps and user notes

---

## 🔍 Key Queries

### 1. 🎞️ Basic Movie Information

Shows movie details with genre and director.

```sql
SELECT m.title, m.release_year, g.genre_name, 
       CONCAT(d.first_name, ' ', d.last_name) AS director,
       m.runtime, m.rating, m.personal_rating, m.watch_count
FROM movies m
JOIN genres g ON m.genre_id = g.genre_id
JOIN directors d ON m.director_id = d.director_id
ORDER BY m.personal_rating DESC;
```

### 2. 📈 Most Watched Movies

```sql
SELECT title, watch_count, last_watched
FROM movies
WHERE watch_count > 0
ORDER BY watch_count DESC;
```

### 3. 🎭 Actor–Movie Mapping

Lists all actors with their roles.

```sql
SELECT CONCAT(a.first_name, ' ', a.last_name) AS actor, 
       m.title, ma.role_name, m.release_year
FROM movie_actors ma
JOIN actors a ON ma.actor_id = a.actor_id
JOIN movies m ON ma.movie_id = m.movie_id;
```

### 4. 🎬 Director Statistics

Aggregates each director’s movies, average rating, and total watches.

```sql
SELECT CONCAT(d.first_name, ' ', d.last_name) AS director,
       COUNT(m.movie_id) AS movie_count,
       AVG(m.personal_rating) AS avg_personal_rating,
       SUM(m.watch_count) AS total_watches
FROM directors d
LEFT JOIN movies m ON d.director_id = m.director_id
GROUP BY d.director_id
HAVING movie_count > 0;
```

---

## 🧮 Advanced Features

### 🧱 **View: `movie_details`**

A consolidated view showing movie information with genre and director.

```sql
CREATE VIEW movie_details AS
SELECT m.movie_id, m.title, m.release_year, g.genre_name,
       CONCAT(d.first_name, ' ', d.last_name) AS director,
       m.runtime, m.rating AS imdb_rating,
       m.personal_rating, m.watch_count, m.format, m.last_watched
FROM movies m
JOIN genres g ON m.genre_id = g.genre_id
JOIN directors d ON m.director_id = d.director_id;
```

---

### ⚡ **Stored Procedure: `log_movie_watch`**

Automatically logs a new movie watch, updates the watch count, and records the date.

```sql
DELIMITER $$
CREATE PROCEDURE log_movie_watch(
    IN p_movie_id INT,
    IN p_watch_date DATE,
    IN p_rating DECIMAL(3,1),
    IN p_notes TEXT
)
BEGIN
    INSERT INTO watch_history (movie_id, watch_date, rating_given, notes)
    VALUES (p_movie_id, p_watch_date, p_rating, p_notes);
    
    UPDATE movies 
    SET watch_count = watch_count + 1,
        last_watched = p_watch_date
    WHERE movie_id = p_movie_id;
END$$
DELIMITER ;
```

**Usage Example:**

```sql
CALL log_movie_watch(1, '2024-12-01', 9.5, 'Third watch - still amazing!');
```

---

### 🧠 **Function: `get_director_avg_rating`**

Returns the average personal rating for a given director.

```sql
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
```

**Usage Example:**

```sql
SELECT CONCAT(first_name, ' ', last_name) AS director,
       get_director_avg_rating(director_id) AS avg_personal_rating
FROM directors;
```

---

## 📊 Reports & Analytics

| Report                       | Description                                       |
| ---------------------------- | ------------------------------------------------- |
| **Genre Analysis**           | Shows movie count and average ratings per genre   |
| **Monthly Watch Statistics** | Groups watches by month/year with average rating  |
| **Rating Differences**       | Compares IMDB rating vs personal rating           |
| **Rewatch Value**            | Finds movies with the highest personal engagement |

Example:

```sql
SELECT title, rating AS imdb_rating, personal_rating,
       (personal_rating - rating) AS rating_difference
FROM movies
ORDER BY ABS(personal_rating - rating) DESC;
```

---

## 🧩 Example Outputs

* **Top Director (by Avg Rating):** Christopher Nolan → 9.25
* **Most Watched Movie:** *The Dark Knight* → 5 watches
* **Highest Rewatch Score:** *Inception* (3 × 9.0 = 27.0)
* **Recent Watch:** *Inception* (2024-03-20)

---

## 🚀 Future Enhancements

* Add support for **streaming platform tracking** (Netflix, Prime Video, etc.)
* Include **user accounts** for multi-user collections
* Implement **triggers** for automatic integrity checks
* Add **stored procedures** for CRUD operations (insert/update/delete)

---

## 🧑‍💻 Author

**Rishi Lohan**
Master of Computer Applications (2025–2027)
Chandigarh University

---

## 📜 License

This project is open for educational and personal use.
Attribution appreciated.
