SELECT position AS "№",m.name AS "Карта",first_team AS "Команда 1",
       a||':'||b AS "Раунды",second_team AS "Команда 2",
       CASE WHEN a>b THEN first_team ELSE second_team END AS "Победитель"
FROM results r JOIN maps m ON m.id=r.map_id JOIN series s ON s.id=r.match_id
WHERE match_id=$1 ORDER BY position;
