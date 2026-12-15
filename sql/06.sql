SELECT m.name AS "Карта",first_team AS "Команда 1",a||':'||b AS "Счёт",second_team AS "Команда 2",a+b AS "Раундов"
FROM results r JOIN maps m ON m.id=r.map_id JOIN series s ON r.match_id=s.id
WHERE a+b=(SELECT max(a+b) FROM results);
