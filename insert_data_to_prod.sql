INSERT INTO prod_teams (teamId, teamCity, teamName, teamAbbrev, 
    seasonFounded, seasonActiveUntil, league)
	SELECT CAST(NULLIF(team_id, '') AS BIGINT),
		   team_city, 
		   team_name, 
		   TRIM(team_abbrev), 
		   CAST(CAST(NULLIF(season_founded, '') AS DECIMAL) AS INT),
		   CAST(CAST(NULLIF(season_active_until, '') AS DECIMAL) AS INT),
		   league
	FROM stg_teams
	WHERE league in ('BAA', 'NBA');

INSERT INTO prod_players (personId, firstName, lastName, school, country, 
    heightInches, bodyWeightLbs, guard, forward, center, draftYear, draftRound, draftNumber)
	SELECT CAST(NULLIF(personId, '') AS BIGINT),	
		firstName,	
		lastName,	
		school,	
		country,
		CAST(CAST(NULLIF(heightInches, '') AS DECIMAL) AS INT),	
		CAST(CAST(NULLIF(bodyWeightLbs, '') AS DECIMAL) AS INT),
		CASE
			WHEN guard = 'false' THEN 0
     		ELSE CAST(CAST(NULLIF(guard, '') AS DECIMAL) AS INT)
			END,
		CASE
			WHEN forward = 'false' THEN 0
     		ELSE CAST(CAST(NULLIF(forward, '') AS DECIMAL) AS INT)
			END,
		CASE
			WHEN center = 'false' THEN 0
     		ELSE CAST(CAST(NULLIF(center, '') AS DECIMAL) AS INT)
			END,
		CASE
			WHEN NULLIF(draftYear, '') IS NULL THEN NULL
			WHEN CAST(CAST(draftYear AS DECIMAL) AS INT) < 0 THEN NULL
			ELSE CAST(CAST(draftYear AS DECIMAL) AS INT)
			END,
		CASE
			WHEN NULLIF(draftRound, '') IS NULL THEN NULL
			WHEN CAST(CAST(draftRound AS DECIMAL) AS INT) < 0 THEN NULL
			ELSE CAST(CAST(draftRound AS DECIMAL) AS INT)
			END,
		CASE
			WHEN NULLIF(draftNumber, '') IS NULL THEN NULL
			WHEN CAST(CAST(draftNumber AS DECIMAL) AS INT) < 0 THEN NULL
			ELSE CAST(CAST(draftNumber AS DECIMAL) AS INT)
			END 
	FROM stg_players;

INSERT INTO prod_games (gameId, gameDateTimeEst, hometeamId, awayteamId, 
    homeScore, awayScore, winner, gameType, gameLabel, seriesGameNumber)
    SELECT CAST(NULLIF(gameId, '') AS BIGINT),
        CAST(NULLIF(gameDateTimeEst, '') AS Timestamp),
        CAST(NULLIF(hometeamId, '') AS BIGINT),
        CAST(NULLIF(awayteamId, '') AS BIGINT),
        CAST(CAST(NULLIF(homeScore, '') AS DECIMAL) AS INT),
        CAST(CAST(NULLIF(awayScore, '') AS DECIMAL) AS INT),
        CAST(NULLIF(winner, '') AS BIGINT),
        gameType,
        gameLabel,
        CAST(CAST(NULLIF(seriesGameNumber, '') AS DECIMAL) AS INT)
    FROM stg_games;

INSERT INTO prod_player_statistics (personId, gameId, playerteamId, opponentteamId,
    win, home, numMinutes, points, assists, blocks, steals,
    fieldGoalsAttempted, fieldGoalsMade, fieldGoalsPercentage,
    threePointersAttempted, threePointersMade, threePointersPercentage,
    freeThrowsAttempted, freeThrowsMade, freeThrowsPercentage,
    reboundsDefensive, reboundsOffensive, reboundsTotal,
    foulsPersonal, turnovers, plusMinusPoints)
SELECT
    CAST(NULLIF(sp.personId, '') AS BIGINT),
    CAST(NULLIF(sp.gameId, '') AS BIGINT),
    pt.teamId,
    ot.teamId,
    CAST(NULLIF(sp.win, '') AS BOOLEAN),
    CAST(NULLIF(sp.home, '') AS BOOLEAN),
    CAST(NULLIF(sp.numMinutes, '') AS DECIMAL),
    CAST(CAST(NULLIF(sp.points, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.assists, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.blocks, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.steals, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.fieldGoalsAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.fieldGoalsMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(sp.fieldGoalsPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(sp.threePointersAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.threePointersMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(sp.threePointersPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(sp.freeThrowsAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.freeThrowsMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(sp.freeThrowsPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(sp.reboundsDefensive, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.reboundsOffensive, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.reboundsTotal, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.foulsPersonal, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.turnovers, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(sp.plusMinusPoints, '') AS DECIMAL) AS INT)
FROM stg_player_statistics sp
JOIN prod_teams pt
    ON sp.playerteamCity = pt.teamCity
    AND sp.playerteamName = pt.teamName
    AND pt.seasonActiveUntil = 2100
JOIN prod_teams ot
    ON sp.opponentteamCity = ot.teamCity
    AND sp.opponentteamName = ot.teamName
    AND ot.seasonActiveUntil = 2100;

INSERT INTO prod_team_statistics (gameId, teamId, opponentTeamId, home, win,
    teamScore, opponentScore, assists, blocks, steals,
    fieldGoalsAttempted, fieldGoalsMade, fieldGoalsPercentage,
    threePointersAttempted, threePointersMade, threePointersPercentage,
    freeThrowsAttempted, freeThrowsMade, freeThrowsPercentage,
    reboundsDefensive, reboundsOffensive, reboundsTotal,
    foulsPersonal, turnovers, plusMinusPoints, numMinutes,
    q1Points, q2Points, q3Points, q4Points,
    benchPoints, biggestLead, biggestScoringRun, leadChanges,
    pointsFastBreak, pointsFromTurnovers, pointsInThePaint,
    pointsSecondChance, timesTied, timeoutsRemaining,
    seasonWins, seasonLosses)
SELECT
    CAST(NULLIF(st.gameId, '') AS BIGINT),
    pt.teamId,
    ot.teamId,
    CAST(NULLIF(st.home, '') AS BOOLEAN),
    CAST(NULLIF(st.win, '') AS BOOLEAN),
    CAST(CAST(NULLIF(st.teamScore, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.opponentScore, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.assists, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.blocks, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.steals, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.fieldGoalsAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.fieldGoalsMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(st.fieldGoalsPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(st.threePointersAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.threePointersMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(st.threePointersPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(st.freeThrowsAttempted, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.freeThrowsMade, '') AS DECIMAL) AS INT),
    CAST(NULLIF(st.freeThrowsPercentage, '') AS DECIMAL),
    CAST(CAST(NULLIF(st.reboundsDefensive, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.reboundsOffensive, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.reboundsTotal, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.foulsPersonal, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.turnovers, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.plusMinusPoints, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.numMinutes, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.q1Points, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.q2Points, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.q3Points, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.q4Points, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.benchPoints, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.biggestLead, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.biggestScoringRun, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.leadChanges, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.pointsFastBreak, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.pointsFromTurnovers, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.pointsInThePaint, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.pointsSecondChance, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.timesTied, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.timeoutsRemaining, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.seasonWins, '') AS DECIMAL) AS INT),
    CAST(CAST(NULLIF(st.seasonLosses, '') AS DECIMAL) AS INT)
FROM stg_team_statistics st
JOIN prod_teams pt
    ON st.teamCity = pt.teamCity
    AND st.teamName = pt.teamName
    AND pt.seasonActiveUntil = 2100
JOIN prod_teams ot
    ON st.opponentTeamCity = ot.teamCity
    AND st.opponentTeamName = ot.teamName
    AND ot.seasonActiveUntil = 2100;