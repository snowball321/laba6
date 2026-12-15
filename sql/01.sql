SELECT s.id AS "ID", to_char(starts_at AT TIME ZONE 'Asia/Singapore','DD.MM HH24:MI') AS "Время SGT",
       g.name AS "Стадия",first_team AS "Команда 1",wins_a||':'||wins_b AS "Счёт",second_team AS "Команда 2"
FROM series s JOIN stages g ON g.id=s.stage_id ORDER BY starts_at;
