COPY stg_teams
FROM '/path/to/TeamHistories.csv'
WITH (FORMAT csv, HEADER true);

COPY stg_players
FROM '/path/to/Players.csv'
WITH (FORMAT csv, HEADER true);

COPY stg_games
FROM '/path/to/Games.csv'
WITH (FORMAT csv, HEADER true);

COPY stg_team_statistics
FROM '/path/to/TeamStatistics.csv'
WITH (FORMAT csv, HEADER true);

COPY stg_player_statistics
FROM '/path/to/PlayerStatistics.csv'
WITH (FORMAT csv, HEADER true);