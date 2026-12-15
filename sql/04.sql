SELECT t.name AS "Команда", count(x.map_id) AS "Карт",
       count(*) FILTER (WHERE won>lost) AS "Побед",
       round(100.0*count(*) FILTER (WHERE won>lost)/nullif(count(x.map_id),0),1) AS "Победы, %"
FROM teams t LEFT JOIN team_maps x ON x.team_id=t.id
GROUP BY t.id ORDER BY 4 DESC NULLS LAST,3 DESC,1;
