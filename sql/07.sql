SELECT g.name AS "Стадия",count(DISTINCT m.id) AS "Матчей",count(*) AS "Карт",sum(a+b) AS "Раундов"
FROM stages g JOIN matches m ON m.stage_id=g.id JOIN results r ON r.match_id=m.id
GROUP BY g.id ORDER BY g.id;
