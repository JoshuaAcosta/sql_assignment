-- ============================================================
-- Miami Heat SQL Analytics Questions
-- Database: nba_db
-- ============================================================

-- Q1: Who are the top 5 Miami Heat scorers of all time?
-- Join the players statistics table with the players table on the player's ID
-- Select player Id, first and last name, sum the total number of points
-- for the games played with the Miami Heat. Group by player, order by total points descending

SELECT pps.personId, pp.firstName, pp.lastName, SUM(COALESCE(pps.points,0)) as total_points
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
ORDER BY total_points DESC
LIMIT 5

-- Q2: Who are the top 10 Heat players by total games played, and 
-- what are their career averages in points, assists, and rebounds with the team?
-- Join the player statistics table with the players table on the player's ID
-- Filter for games played with the Miami Heat using a subquery on the teams table
-- Count the total games played, sum total points, rebounds, and steals for each player
-- Group by player, order by total games descending, return the top 10

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	COUNT(pps.gameId) as total_games, 
	SUM(pps.points) as total_points,
	SUM(pps.reboundsTotal) as total_rebounds,
	SUM(pps.steals) as total_steals
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
ORDER BY total_games DESC
LIMIT 10



-- Q3: Which Heat players have recorded a triple-double and how many times?
-- Join the player statistics table with the players table on the player's ID
-- Filter for Heat games where the player had 10+ points, 10+ rebounds, and 10+ assists
-- in the same game — this defines a triple-double
-- Count how many games each player achieved this, group by player, order by count descending

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	COUNT(pps.gameId) as total_games
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE pps.points>=10 AND pps.reboundsTotal>=10 AND pps.assists>=10 and playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
ORDER BY total_games DESC
LIMIT 10;

-- Q4: Who are the Heat's top 10 most efficient scorers of all time using True Shooting % (minimum 100 games)? 
-- Join the player statistics table with the players table on the player's ID
-- Filter for Heat games only using a subquery on the teams table
-- Calculate True Shooting % using the formula: points / (2 * (FGA + 0.44 * FTA))
-- NULLIF prevents division by zero if a player has no shot attempts
-- ROUND to 2 decimal places for readability
-- Use HAVING to only include players with 100+ games to filter out small sample sizes
-- Order by TS% descending to find the most efficient scorers

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	ROUND(SUM(points) / NULLIF((2 * (SUM(pps.fieldGoalsAttempted) + 0.44 * SUM(pps.freeThrowsAttempted))),0),2) AS true_shooting_pct
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
HAVING COUNT(pps.gameId) >= 100
ORDER BY true_shooting_pct DESC
LIMIT 10;

-- Q5: Which Heat players produced the most points per minute (minimum 50 games and 15+ minutes per game)? 
-- Join the player statistics table with the players table on the player's ID
-- Filter for Heat games only using a subquery on the teams table
-- Calculate points per minute by dividing total points by total minutes played
-- Use HAVING with two conditions: at least 50 games played AND an average of 15+ minutes
-- Order by points per minute descending to find the most productive scorers per minute

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	ROUND(SUM(points)/SUM(numMinutes),2) AS pts_per_minute
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
HAVING COUNT(pps.gameId) >= 50 AND AVG(numMinutes) > 15
ORDER BY pts_per_minute DESC
LIMIT 10;


--Q6: Who are the top five Heat players with the highest career average plus/minus (minimum 100 games)? 
-- Join the player statistics table with the players table on the player's ID
-- Filter for Heat games only using a subquery on the teams table
-- Calculate the average plus/minus across all games for each player
-- Plus/minus measures the team's point differential while that player is on the court
-- A positive value means the team outscores opponents when the player plays
-- Use HAVING to require 100+ games so the average is meaningful
-- Order by average plus/minus descending to find the most impactful players

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	ROUND(AVG(pps.plusMinusPoints),2) AS avg_plus_minus
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
HAVING COUNT(pps.gameId) >= 100
ORDER BY avg_plus_minus DESC
LIMIT 5;


--Q7: Among Heat players with 200+ assists, who has the best career assist-to-turnover ratio? 
-- Join the player statistics table with the players table on the player's ID
-- Filter for Heat games only using a subquery on the teams table
-- Calculate the assist-to-turnover ratio by dividing total assists by total turnovers
-- NULLIF prevents division by zero in case a player has zero turnovers
-- Use HAVING to require 200+ total assists so only true playmakers are included
-- A higher ratio means the player creates more scoring opportunities relative to mistakes
-- Order by the ratio descending to find the best ball handlers

SELECT 
	pps.personId, 
	pp.firstName, 
	pp.lastName, 
	ROUND(SUM(pps.assists)/NULLIF(SUM(pps.turnovers),0),2) AS assist_turnover
FROM public.prod_player_statistics pps
LEFT JOIN public.prod_players pp on pp.personId=pps.personId
WHERE playerteamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat')
GROUP BY pps.personId, pp.firstName, pp.lastName
HAVING SUM(pps.assists) >= 200
ORDER BY assist_turnover DESC
LIMIT 5;

--Q8: How has the Heat's offensive efficiency trended season over season?
-- Use a CTE to calculate the Heat's Effective Field Goal % for each NBA season
-- Join team statistics with the games table to get the game date for season derivation
-- Derive the NBA season using a CASE statement on the game date:
--   Games Oct-Dec belong to the current year's season, Jan-Sep belong to the previous year
--   Special case for the 2019-20 COVID bubble season which extended into October 2020
-- Calculate eFG% by summing field goals made plus half of three-pointers made, divided by total FGA
-- Filter for Heat games only and exclude preseason games
-- Group by season to get one eFG% per year
-- In the outer query, use LAG to get the previous season's eFG% and subtract to show
-- the year-over-year change — positive means improvement, negative means decline

WITH effective_FG as (
SELECT
	CASE
	    WHEN gameDateTimeEst < '2020-10-12' AND gameDateTimeEst >= '2019-10-01' THEN 2019
	    WHEN EXTRACT(MONTH FROM gameDateTimeEst) >= 10 THEN EXTRACT(YEAR FROM gameDateTimeEst)
	    ELSE EXTRACT(YEAR FROM gameDateTimeEst) - 1
	END AS season,
	ROUND((SUM(fieldGoalsMade) + 0.5 * SUM(threePointersMade)) / NULLIF(SUM(fieldGoalsAttempted), 0),3) as eFG_pct
FROM public.prod_team_statistics ts
LEFT JOIN public.prod_games g on g.gameId=ts.gameId
WHERE ts.teamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat') AND g.gameType != 'Preseason'
GROUP BY season
ORDER BY season ASC
)
SELECT 
	season,
	eFG_pct,
	eFG_pct - LAG(eFG_pct) OVER(ORDER BY season ASC) as prev_season_diff
FROM effective_FG


-- Q9: How has the Heat's opponents average points scored trended season over season?
-- Use a CTE to calculate the average opponent score per game for each NBA season
-- Join team statistics with the games table to get the game date for season derivation
-- Derive the NBA season using the same CASE logic as Q8 (including the COVID exception)
-- Average the opponentScore column from the Heat's own rows in team statistics
-- This measures how many points the Heat allow per game — lower is better defense
-- Filter for Heat games only and exclude preseason games
-- Group by season to get one average per year
-- In the outer query, use LAG to compare to the previous season
-- A negative difference means the defense improved (allowed fewer points)
-- A positive difference means the defense got worse (allowed more points)

WITH opp_scoring as (
SELECT
	CASE
	    WHEN gameDateTimeEst < '2020-10-12' AND gameDateTimeEst >= '2019-10-01' THEN 2019
	    WHEN EXTRACT(MONTH FROM gameDateTimeEst) >= 10 THEN EXTRACT(YEAR FROM gameDateTimeEst)
	    ELSE EXTRACT(YEAR FROM gameDateTimeEst) - 1
	END AS season,
	ROUND(AVG(opponentScore),2) as avg_opp_pts
FROM public.prod_team_statistics ts
LEFT JOIN public.prod_games g on g.gameId=ts.gameId
WHERE ts.teamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat') AND g.gameType != 'Preseason'
GROUP BY season
ORDER BY season ASC
)
SELECT 
	season,
	avg_opp_pts,
	avg_opp_pts - LAG(avg_opp_pts) OVER(ORDER BY season ASC) as opp_scoring_diff
FROM opp_scoring

--Q10: How has the Heat's rebounding differential trended season over season?
-- Use a CTE to calculate the Heat's average rebounds and their opponent's average rebounds per season
-- Join team statistics with the games table to get the game date for season derivation
-- Self-join team statistics on the same gameId where the teamId differs to get the opponent's
-- rebounding stats from the other row of the same game
-- Derive the NBA season using the same CASE logic as Q8 and Q9
-- Calculate the rebounding differential: Heat average rebounds minus opponent average rebounds
-- A positive differential means the Heat are out-rebounding their opponents
-- A negative differential means opponents are winning the rebounding battle
-- Filter for Heat games only and exclude preseason games
-- Group by season to get one differential per year
-- In the outer query, use LAG to show the year-over-year change in the differential

WITH rebound_differentials as (
SELECT
	CASE
	    WHEN gameDateTimeEst < '2020-10-12' AND gameDateTimeEst >= '2019-10-01' THEN 2019
	    WHEN EXTRACT(MONTH FROM gameDateTimeEst) >= 10 THEN EXTRACT(YEAR FROM gameDateTimeEst)
	    ELSE EXTRACT(YEAR FROM gameDateTimeEst) - 1
	END AS season,
	ROUND(AVG(ts.reboundsTotal),2) as avg_rebounds,
	ROUND(AVG(tsb.reboundsTotal),2) as avg_opp_rebounds,
	ROUND(AVG(ts.reboundsTotal),2) - ROUND(AVG(tsb.reboundsTotal),2) as rebound_diff
FROM public.prod_team_statistics ts
LEFT JOIN public.prod_games g on g.gameId=ts.gameId
JOIN public.prod_team_statistics tsb ON ts.gameId = tsb.gameId AND ts.teamId != tsb.teamId
WHERE ts.teamId = (SELECT teamId FROM public.prod_teams WHERE teamCity = 'Miami' AND teamName = 'Heat') AND g.gameType != 'Preseason'
GROUP BY season
ORDER BY season ASC
)
SELECT 
	season,
	rebound_diff,
	rebound_diff - LAG(rebound_diff) OVER(ORDER BY season ASC) as prevrebound_diff
FROM rebound_differentials
