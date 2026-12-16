-- Какие пять команд имеют самые ранние известные даты основания?
-- При совпадении дат упорядочиваем по названию.
SELECT name, founded_date
FROM team
WHERE founded_date IS NOT NULL
ORDER BY founded_date, name
LIMIT 5;
