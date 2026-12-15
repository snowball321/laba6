WITH scores AS (
    SELECT m.name AS map,t.name AS team,sum(won-lost) AS diff,
           dense_rank() OVER (PARTITION BY m.id ORDER BY sum(won-lost) DESC) AS place
    FROM team_maps x JOIN teams t ON t.id=x.team_id JOIN maps m ON m.id=x.map_id
    GROUP BY m.id,t.id
)
SELECT map AS "Карта",team AS "Лидер",diff AS "Разница раундов"
FROM scores WHERE place=1 ORDER BY map,team;
