INSERT INTO tournaments VALUES (1,'PGL Major Singapore 2026','Singapore Indoor Stadium')
ON CONFLICT (id) DO NOTHING;
INSERT INTO teams VALUES
(1,'THE ONE'),(2,'Vitality'),(3,'G2'),(4,'Ninjas in Pyjamas'),
(5,'FUT'),(6,'Natus Vincere'),(7,'FURIA'),(8,'Spirit')
ON CONFLICT (id) DO NOTHING;
INSERT INTO stages VALUES
(1,'Четвертьфинал',3),(2,'Полуфинал',3),(3,'Финал',5)
ON CONFLICT (id) DO NOTHING;
INSERT INTO maps VALUES
(1,'Cache'),(2,'Inferno'),(3,'Nuke'),(4,'Anubis'),
(5,'Ancient'),(6,'Dust II'),(7,'Mirage')
ON CONFLICT (id) DO NOTHING;
INSERT INTO matches VALUES
(2400789,1,1,'2026-12-10 17:00+08',3,4),
(2400790,1,1,'2026-12-10 20:00+08',5,6),
(2400791,1,1,'2026-12-11 17:00+08',1,2),
(2400792,1,1,'2026-12-11 20:00+08',7,8),
(2400793,1,2,'2026-12-12 17:00+08',3,6),
(2400794,1,2,'2026-12-12 20:00+08',7,1),
(2400796,1,3,'2026-12-13 18:00+08',7,6)
ON CONFLICT (id) DO NOTHING;
-- Матч, порядковый номер карты, карта, раунды первой и второй команд.
INSERT INTO results VALUES
(2400789,1,3,13,10),(2400789,2,4,13,9),
(2400790,1,5,10,13),(2400790,2,6,11,13),
(2400791,1,1,13,11),(2400791,2,2,13,7),
(2400792,1,5,10,13),(2400792,2,6,16,14),(2400792,3,7,13,8),
(2400793,1,7,9,13),(2400793,2,6,4,13),
(2400794,1,1,13,2),(2400794,2,6,13,9),
(2400796,1,6,13,5),(2400796,2,5,13,7),(2400796,3,2,8,13),(2400796,4,1,13,4)
ON CONFLICT (match_id,position) DO NOTHING;
