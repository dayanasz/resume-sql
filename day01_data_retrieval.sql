SELECT id AS object_id,
       pizza_name AS object_name
FROM menu
UNION
SELECT id AS object_id,
       name AS object_name
FROM person
ORDER BY object_id,
         object_name;

SELECT *
FROM
    (SELECT name
     FROM person
     UNION ALL SELECT pizza_name
     FROM menu) AS object_name
ORDER BY object_name;

SELECT *
FROM
    (SELECT pizza_name
     FROM menu
     UNION SELECT pizza_name
     FROM menu)
ORDER BY pizza_name DESC;

SELECT *
FROM
    (SELECT order_date AS action_date,
            person_id
     FROM person_order INTERSECT SELECT visit_date AS action_date,
                                        person_id
     FROM person_visits)
ORDER BY action_date ASC,
         person_id DESC;

SELECT person_id
FROM person_order
WHERE order_date = '2022-01-07'
EXCEPT ALL
SELECT person_id
FROM person_visits
WHERE visit_date = '2022-01-07';

SELECT *
from person
CROSS JOIN pizzeria
ORDER BY person.id,
         pizzeria.id;

SELECT action_date,
       person.name AS person_name
FROM
    (SELECT order_date AS action_date,
            person_id
     FROM person_order INTERSECT SELECT visit_date AS action_date,
                                        person_id
     FROM person_visits) AS orderdates
INNER JOIN person ON orderdates.person_id = person.id
ORDER BY action_date ASC,
         person_name DESC;

SELECT order_date,
       name || ' (age:' || age || ')' AS person_information
FROM person
JOIN person_order ON person.id = person_order.person_id
ORDER BY order_date ASC,
         person_information ASC;

SELECT order_date,
       name || ' (age:' || age || ')' AS person_information
FROM person_order
NATURAL JOIN
    (SELECT id AS person_id,
            name,
            age
     FROM person)
ORDER BY order_date ASC,
         person_information ASC;

SELECT name
FROM pizzeria
WHERE id NOT IN
        (SELECT pizzeria_id
         FROM person_visits);

SELECT name
FROM pizzeria
WHERE NOT EXISTS
        (SELECT 1
         FROM person_visits
         WHERE person_visits.pizzeria_id = pizzeria.id);

SELECT person.name AS person_name,
       menu.pizza_name AS pizza_name,
       pizzeria.name AS pizzeria_name
FROM person_order
INNER JOIN person ON person.id = person_order.person_id
INNER JOIN menu ON menu.id = person_order.menu_id
INNER JOIN pizzeria ON menu.pizzeria_id = pizzeria.id
ORDER BY person_name ASC,
         pizza_name ASC,
         pizzeria_name ASC;