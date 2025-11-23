Question 1: Average goals per game (1900-2000)
SELECT AVG(home_score + away_score) AS average_goals_per_game
FROM results
WHERE date &gt;= '1900-01-01' AND date &lt; '2000-01-01';

-- Question 2: Shootout wins by country (alphabetical)
SELECT winner, COUNT(*) AS shootout_wins
FROM shootouts
GROUP BY winner
ORDER BY winner ASC;

-- Question 4: Teams winning shootouts after 1-1 draws
SELECT r.date, r.home_team, r.away_team, s.winner
FROM results r
JOIN shootouts s
  ON r.date = s.date
  AND r.home_team = s.home_team
  AND r.away_team = s.away_team
WHERE r.home_score = 1 AND r.away_score = 1;

-- Question 5: Top goal scorers by tournament with percentages
SELECT tournament, scorer, numOf_goals, total_goals,
ROUND((numOf_goals * 100.0 / total_goals), 3) AS percentage
FROM 
(
	SELECT
	r.tournament,
	g.scorer,
	COUNT(*) AS numOf_goals,
	SUM(COUNT(*)) OVER (PARTITION BY r.tournament) AS total_goals
	
	FROM goalscorers g
	JOIN results r
	  ON g.date = r.date
	  AND g.home_team = r.home_team
	  AND g.away_team = r.away_team
	GROUP BY r.tournament, g.scorer	
)
ORDER BY tournament, numOf_goals DESC;


-- investigations 

-- Check 1: Missing tournament values
SELECT COUNT(*) AS missing_tournament
FROM results
WHERE tournament IS NULL OR tournament = '';

-- Check 2: Invalid/negative scores
SELECT *
FROM results
WHERE home_score &lt; 0 OR away_score &lt; 0
LIMIT 10;

-- Check 3: Missing scorer names
SELECT COUNT(*) AS missing_scorers
FROM goalscorers
WHERE scorer IS NULL OR scorer = '';

-- Check 4: Unusually high scores
SELECT date, home_team, away_team, home_score, away_score
FROM results
WHERE home_score &gt; 40 OR away_score &gt; 40
ORDER BY home_score DESC, away_score DESC
LIMIT 10;

-- Check 5: Potential duplicate games
SELECT date, home_team, away_team, COUNT(*) AS game_count
FROM results
GROUP BY date, home_team, away_team
HAVING COUNT(*) &gt; 1
LIMIT 10;

-- Check 6: Team name inconsistencies
SELECT DISTINCT home_team
FROM results
WHERE home_team LIKE '%United States%'
   OR home_team LIKE '%USA%'
   OR home_team LIKE '%U.S.%';

-- Check 7: Goals without matching results
SELECT COUNT(*) AS orphan_goals
FROM goalscorers g
LEFT JOIN results r
  ON g.date = r.date
  AND g.home_team = r.home_team
  AND g.away_team = r.away_team
WHERE r.date IS NULL;
