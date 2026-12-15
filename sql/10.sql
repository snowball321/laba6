SELECT t.name AS "Турнир",t.venue AS "Арена",
       CASE WHEN wins_a>wins_b THEN first_team ELSE second_team END AS "Чемпион",
       greatest(wins_a,wins_b)||':'||least(wins_a,wins_b) AS "Счёт",
       CASE WHEN wins_a>wins_b THEN second_team ELSE first_team END AS "Финалист"
FROM series s JOIN tournaments t ON s.tournament_id=t.id JOIN stages g ON g.id=s.stage_id
WHERE g.name='Финал' AND greatest(wins_a,wins_b)=g.best_of/2+1;
