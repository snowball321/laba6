-- ЛР6. Параметры для пунктов 2, 3 и 5 меняются здесь.
WITH params AS (
    SELECT 2400791 AS match_id, 'THE ONE'::text AS team, 2 AS min_games
)
SELECT json_build_object(
    '01. Матчи плей-офф', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT s.id AS "ID", to_char(starts_at AT TIME ZONE 'Asia/Singapore','DD.MM HH24:MI') AS "Время SGT",
                   g.name AS "Стадия",first_team AS "Команда 1",wins_a||':'||wins_b AS "Счёт",second_team AS "Команда 2"
            FROM series s JOIN stages g ON g.id=s.stage_id ORDER BY starts_at
        ) AS t
    ),
    '02. Карты матча', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT position AS "№",m.name AS "Карта",first_team AS "Команда 1",
                   a||':'||b AS "Раунды",second_team AS "Команда 2",
                   CASE WHEN a>b THEN first_team ELSE second_team END AS "Победитель"
            FROM results r JOIN maps m ON m.id=r.map_id JOIN series s ON s.id=r.match_id
            WHERE match_id=(SELECT match_id FROM params) ORDER BY position
        ) AS t
    ),
    '03. Путь команды', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT g.name AS "Стадия",CASE WHEN lower(first_team)=lower((SELECT team FROM params)) THEN second_team ELSE first_team END AS "Соперник",
                   CASE WHEN lower(first_team)=lower((SELECT team FROM params)) THEN wins_a||':'||wins_b ELSE wins_b||':'||wins_a END AS "Счёт команды"
            FROM series s JOIN stages g ON g.id=s.stage_id
            WHERE lower(first_team)=lower((SELECT team FROM params)) OR lower(second_team)=lower((SELECT team FROM params)) ORDER BY starts_at
        ) AS t
    ),
    '04. Процент побед', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT t.name AS "Команда", count(x.map_id) AS "Карт",
                   count(*) FILTER (WHERE won>lost) AS "Побед",
                   round(100.0*count(*) FILTER (WHERE won>lost)/nullif(count(x.map_id),0),1) AS "Победы, %"
            FROM teams t LEFT JOIN team_maps x ON x.team_id=t.id
            GROUP BY t.id ORDER BY 4 DESC NULLS LAST,3 DESC,1
        ) AS t
    ),
    '05. Популярность карт', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT m.name AS "Карта",count(*) AS "Игр", round(avg(a+b),2) AS "Среднее число раундов"
            FROM maps m JOIN results r ON m.id=r.map_id GROUP BY m.id
            HAVING count(*) >= (SELECT min_games FROM params) ORDER BY 2 DESC,1
        ) AS t
    ),
    '06. Максимум раундов', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT m.name AS "Карта",first_team AS "Команда 1",a||':'||b AS "Счёт",second_team AS "Команда 2",a+b AS "Раундов"
            FROM results r JOIN maps m ON m.id=r.map_id JOIN series s ON r.match_id=s.id
            WHERE a+b=(SELECT max(a+b) FROM results)
        ) AS t
    ),
    '07. Статистика по стадиям', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT g.name AS "Стадия",count(DISTINCT m.id) AS "Матчей",count(*) AS "Карт",sum(a+b) AS "Раундов"
            FROM stages g JOIN matches m ON m.stage_id=g.id JOIN results r ON r.match_id=m.id
            GROUP BY g.id ORDER BY g.id
        ) AS t
    ),
    '08. Положительная разница раундов', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT t.name AS "Команда",sum(won) AS "Взято",sum(lost) AS "Отдано",sum(won-lost) AS "Разница"
            FROM team_maps x JOIN teams t ON t.id=x.team_id
            GROUP BY t.id HAVING sum(won)>sum(lost) ORDER BY 4 DESC
        ) AS t
    ),
    '09. Лидеры по картам', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            WITH scores AS (
                SELECT m.name AS map,t.name AS team,sum(won-lost) AS diff,
                       dense_rank() OVER (PARTITION BY m.id ORDER BY sum(won-lost) DESC) AS place
                FROM team_maps x JOIN teams t ON t.id=x.team_id JOIN maps m ON m.id=x.map_id
                GROUP BY m.id,t.id
            )
            SELECT map AS "Карта",team AS "Лидер",diff AS "Разница раундов"
            FROM scores WHERE place=1 ORDER BY map,team
        ) AS t
    ),
    '10. Итог финала', (
        SELECT COALESCE(json_agg(t), '[]'::json)
        FROM (
            SELECT t.name AS "Турнир",t.venue AS "Арена",
                   CASE WHEN wins_a>wins_b THEN first_team ELSE second_team END AS "Чемпион",
                   greatest(wins_a,wins_b)||':'||least(wins_a,wins_b) AS "Счёт",
                   CASE WHEN wins_a>wins_b THEN second_team ELSE first_team END AS "Финалист"
            FROM series s JOIN tournaments t ON s.tournament_id=t.id JOIN stages g ON g.id=s.stage_id
            WHERE g.name='Финал' AND greatest(wins_a,wins_b)=g.best_of/2+1
        ) AS t
    )
) AS report;
