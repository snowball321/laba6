SELECT t.name AS "Команда",sum(won) AS "Взято",sum(lost) AS "Отдано",sum(won-lost) AS "Разница"
FROM team_maps x JOIN teams t ON t.id=x.team_id
GROUP BY t.id HAVING sum(won)>sum(lost) ORDER BY 4 DESC;
