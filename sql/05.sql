SELECT m.name AS "Карта",count(*) AS "Игр", round(avg(a+b),2) AS "Среднее число раундов"
FROM maps m JOIN results r ON m.id=r.map_id GROUP BY m.id
HAVING count(*) >= $1 ORDER BY 2 DESC,1;
