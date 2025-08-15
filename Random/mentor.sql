create database mentor_db;

use mentor_db;

CREATE TABLE user_submissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    question_id INT,
    points INT,
    submitted_at TIMESTAMP,
    username VARCHAR(50)
);



-- Q.1 List all distinct users and their stats (return user_name, total_submissions, points earned)

SELECT 
    username,
    COUNT(*) AS total_submissions,
    SUM(points) AS points_earned
FROM
    user_submissions
GROUP BY 1
ORDER BY 2 DESC;


-- Q.2 Calculate the daily average points for each user.

SELECT 
    username, AVG(points) AS avg_points
FROM
    user_submissions
GROUP BY 1
ORDER BY 2 DESC;



SELECT 
    DATE_FORMAT(submitted_at, '%d-%m') AS day,
    username,
    AVG(points) AS avg_points
FROM
    user_submissions
GROUP BY 1 , 2
ORDER BY 2 , 3 DESC;


-- Q.3 Find the top 3 users with the most correct submissions for each day.

WITH daily_submissions AS (
    SELECT 
        DATE_FORMAT(submitted_at, '%d-%m') AS daily,
        username,
        SUM(CASE
            WHEN points > 0 THEN 1
            ELSE 0
        END) AS correct_submissions
    FROM
        user_submissions
    GROUP BY daily, username
),

users_rank AS (
    SELECT 
        daily,
        username,
        correct_submissions,
        DENSE_RANK() OVER (PARTITION BY daily ORDER BY correct_submissions DESC) AS rnk
    FROM daily_submissions
)

SELECT 
    daily,
    username,
    correct_submissions
FROM users_rank
WHERE rnk <= 3
ORDER BY daily, rnk;

-- From AI
WITH daily_user_submissions AS (
    -- Count correct submissions per user per day
    SELECT 
        DATE(submitted_at) AS submission_date,
        user_id,
        username,
        COUNT(*) AS correct_submissions
    FROM user_submissions
    WHERE points > 0  -- Only count correct submissions
    GROUP BY DATE(submitted_at), user_id, username
),

ranked_users AS (
    -- Rank users within each day by their submission count
    SELECT 
        submission_date,
        user_id,
        username,
        correct_submissions,
        DENSE_RANK() OVER (PARTITION BY submission_date ORDER BY correct_submissions DESC) AS user_rank
    FROM daily_user_submissions
)

-- Select only top 3 users for each day
SELECT 
    submission_date,
    user_id,
    username,
    correct_submissions
FROM ranked_users
WHERE user_rank <= 3
ORDER BY submission_date, user_rank;





-- trying something by me
select username, submitted_at, points from user_submissions where question_id = 9;

select username, question_id, points from user_submissions ORDER BY points desc limit 5;


-- Q.4 Find the top 5 users with the highest number of incorrect submissions.

With submissions as (
SELECT 
    username,
        SUM(CASE
        WHEN points > 0 THEN 1
        ELSE 0
		END) AS correct_submissions,
		SUM(CASE
        WHEN points > 0 THEN points
        ELSE 0
		END) AS points_earned,
        
    SUM(CASE
        WHEN points < 0 THEN 1
        ELSE 0
    END) AS incorrect_submissions,
    SUM(CASE
        WHEN points < 0 THEN points
        ELSE 0
    END) AS points_lost
FROM
    user_submissions
GROUP BY 1)

Select *, 
	(incorrect_submissions + correct_submissions) AS total_submissions,
    (points_earned + points_lost) as net_points_earned
From submissions;


-- Q.5 Find the top 10 performers for each week.

SELECT 
    *
FROM
    (SELECT 
        WEEK(submitted_at) AS week_no,
            username,
            SUM(points) AS total_points_earned,
            DENSE_RANK() over (PARTITION BY WEEK(submitted_at) ORDER BY SUM(points) desc) as rnk
    FROM
        user_submissions
    GROUP BY 1 , 2
    ORDER BY 1) as week_points
    where rnk <= 10;
