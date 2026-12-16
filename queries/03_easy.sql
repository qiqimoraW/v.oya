-- В каких регионах есть команды без известной даты основания?
SELECT DISTINCT region
FROM team
WHERE founded_date IS NULL
ORDER BY region;
