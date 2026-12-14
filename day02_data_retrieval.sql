SELECT pizzeria.name,
       pizzeria.rating
FROM pizzeria
LEFT OUTER JOIN person_visits ON pizzeria.id = person_visits.pizzeria_id
WHERE person_visits.pizzeria_id IS NULL;

SELECT d::date AS missing_date
FROM generate_series('2022-01-01'::date, '2022-01-10'::date, '1 day') AS d
LEFT JOIN
    (SELECT visit_date
     FROM person_visits
     WHERE (person_id = 1
            OR person_id = 2)) AS pv ON pv.visit_date = d
WHERE pv.visit_date IS NULL
ORDER BY missing_date ASC;

SELECT COALESCE(ps.name, '-') AS person_name,
       pv.visit_date AS visit_date,
       COALESCE(pz.name, '-') AS pizzeria_name
FROM person AS ps
FULL JOIN
    (SELECT *
     FROM person_visits
     WHERE visit_date BETWEEN '2022-01-01' AND '2022-01-03') AS pv ON ps.id = pv.person_id
FULL JOIN pizzeria AS pz ON pv.pizzeria_id = pz.id
ORDER BY person_name ASC,
         visit_date ASC,
         pizzeria_name ASC;

WITH MissedDays AS
    (SELECT d::date AS missing_date
     FROM generate_series('2022-01-01'::date, '2022-01-10'::date, '1 day') AS d
     LEFT JOIN
         (SELECT visit_date
          FROM person_visits
          WHERE (person_id = 1
                 OR person_id = 2)) AS pv ON pv.visit_date = d
     WHERE pv.visit_date IS NULL)
SELECT *
FROM MissedDays
ORDER BY missing_date ASC;

SELECT mn.pizza_name AS pizza_name,
       pz.name AS pizzeria_name,
       mn.price AS price
FROM menu AS mn
LEFT JOIN pizzeria AS pz ON pz.id = mn.pizzeria_id
WHERE mn.pizza_name = 'mushroom pizza'
    OR mn.pizza_name = 'pepperoni pizza'
ORDER BY pizza_name,
         pizzeria_name;

SELECT name
FROM person
WHERE gender = 'female'
    AND age >= 25
ORDER BY name;

SELECT mn.pizza_name AS pizza_name,
       pz.name AS pizzeria_name
FROM person_order AS po
JOIN menu AS mn ON mn.id = po.menu_id
JOIN pizzeria AS pz ON pz.id = mn.pizzeria_id
JOIN person AS ps ON ps.id = po.person_id
WHERE ps.name = 'Denis'
    OR ps.name = 'Anna'
ORDER BY pizza_name,
         pizzeria_name;

SELECT pz.name AS pizzeria_name
FROM menu AS mn
INNER JOIN pizzeria AS pz ON pz.id = mn.pizzeria_id
INNER JOIN person_visits AS pv ON mn.pizzeria_id = pv.pizzeria_id
INNER JOIN person AS ps ON ps.id = pv.person_id
WHERE price < 800
  AND ps.name = 'Dmitriy'
  AND visit_date = '2022-01-08';

SELECT ps.name AS name
FROM person AS ps
JOIN person_order AS po ON po.person_id = ps.id
JOIN menu AS mn ON po.menu_id = mn.id
WHERE ps.gender = 'male'
    AND (ps.address = 'Moscow'
         OR ps.address = 'Samara')
    AND (mn.pizza_name = 'pepperoni pizza'
         OR mn.pizza_name = 'mushroom pizza')
ORDER BY name DESC;

WITH PizzaOrders AS
    (SELECT ps.id AS ps_id,
            ps.name AS ps_name,
            mn.pizza_name AS pizza
     FROM person AS ps
     LEFT JOIN person_order AS po ON po.person_id = ps.id
     LEFT JOIN menu AS mn ON mn.id = po.menu_id)
SELECT ps.name AS name
FROM person AS ps
WHERE ps.gender = 'female'
    AND ps.id IN
        (SELECT ps_id
         FROM PizzaOrders
         WHERE pizza = 'cheese pizza')
    AND ps.id IN
        (SELECT ps_id
         FROM PizzaOrders
         WHERE pizza = 'pepperoni pizza')
ORDER BY name ASC;

SELECT ps1.name AS person_name1,
       ps2.name AS person_name2,
       ps1.address AS common_address
FROM person AS ps1
JOIN
    (SELECT id,
            name,
            address
     FROM person) AS ps2 ON ps1.address = ps2.address
WHERE ps1.address = ps2.address
    AND ps1.id > ps2.id
ORDER BY person_name1 ASC,
         person_name2 ASC,
         common_address ASC;