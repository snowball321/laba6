SELECT g.name AS "Стадия",CASE WHEN lower(first_team)=lower($1) THEN second_team ELSE first_team END AS "Соперник",
       CASE WHEN lower(first_team)=lower($1) THEN wins_a||':'||wins_b ELSE wins_b||':'||wins_a END AS "Счёт команды"
FROM series s JOIN stages g ON g.id=s.stage_id
WHERE lower(first_team)=lower($1) OR lower(second_team)=lower($1) ORDER BY starts_at;
