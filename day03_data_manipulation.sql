SELECT mn.pizza_name AS pizza_name,
       mn.price AS price,
       pz.name AS pizzeria_name,
       pv.visit_date AS visit_date
FROM person_visits AS pv
LEFT JOIN menu AS mn ON mn.pizzeria_id = pv.pizzeria_id
LEFT JOIN person AS ps ON ps.id = pv.person_id
LEFT JOIN pizzeria AS pz ON pz.id = pv.pizzeria_id
WHERE ps.name = 'Kate'
    AND price BETWEEN 800 AND 1000
ORDER BY pizza_name ASC,
         price ASC,
         pizzeria_name ASC;

SELECT id AS menu_id
FROM menu
WHERE id NOT IN
        (SELECT menu_id
         FROM person_order)
ORDER BY menu_id;

SELECT mn.pizza_name AS pizza_name,
       mn.price AS price,
       pz.name AS pizzeria_name
FROM menu AS mn
LEFT JOIN pizzeria AS pz ON pz.id = mn.pizzeria_id
WHERE mn.id NOT IN
        (SELECT menu_id
         FROM person_order)
ORDER BY pizza_name,
         price;

WITH pz_visits AS
    (SELECT pz.name AS pizzeria_name,
            ps.gender AS gender
     FROM pizzeria AS pz
     FULL JOIN person_visits AS pv ON pv.pizzeria_id = pz.id
     FULL JOIN person AS ps ON ps.id = pv.person_id)
    (SELECT pizzeria_name
     FROM pz_visits
     WHERE pz_visits.gender = 'female'
     EXCEPT ALL SELECT pizzeria_name
     FROM pz_visits
     WHERE pz_visits.gender = 'male')
UNION  ALL
    (SELECT pizzeria_name
     FROM pz_visits
     WHERE pz_visits.gender = 'male'
     EXCEPT ALL SELECT pizzeria_name
     FROM pz_visits
     WHERE pz_visits.gender = 'female')
ORDER BY pizzeria_name;

WITH pz_orders AS
    (SELECT pz.name AS pizzeria_name,
            ps.gender AS gender
     FROM pizzeria AS pz
     FULL JOIN menu AS mn ON mn.pizzeria_id = pz.id
     FULL JOIN person_order AS po ON po.menu_id = mn.id
     FULL JOIN person AS ps ON ps.id = po.person_id)
    (SELECT pizzeria_name
     FROM pz_orders
     WHERE pz_orders.gender = 'female'
     EXCEPT SELECT pizzeria_name
     FROM pz_orders
     WHERE pz_orders.gender = 'male')
UNION
    (SELECT pizzeria_name
     FROM pz_orders
     WHERE pz_orders.gender = 'male'
     EXCEPT SELECT pizzeria_name
     FROM pz_orders
     WHERE pz_orders.gender = 'female')
ORDER BY pizzeria_name;

SELECT pz.name AS pizzeria_name
FROM pizzeria AS pz
JOIN person_visits AS pv ON pv.pizzeria_id = pz.id
JOIN person AS ps ON ps.id = pv.person_id
WHERE ps.name = 'Andrey'
EXCEPT
SELECT pz.name AS pizzeria_name
FROM pizzeria AS pz
JOIN menu AS mn ON mn.pizzeria_id = pz.id
JOIN person_order AS po ON po.menu_id = mn.id
JOIN person AS ps ON ps.id = po.person_id
WHERE ps.name = 'Andrey'
ORDER BY pizzeria_name;

SELECT mn1.pizza_name AS pizza_name,
       pz1.name AS pizzeria_name_1,
       pz2.name AS pizzeria_name_2,
       mn1.price AS price
FROM menu AS mn1
JOIN menu AS mn2 ON mn2.id <> mn1.id
AND mn2.price = mn1.price
AND mn1.pizzeria_id > mn2.pizzeria_id
AND mn1.pizza_name = mn2.pizza_name
JOIN pizzeria AS pz1 ON pz1.id = mn1.pizzeria_id
JOIN pizzeria AS pz2 ON pz2.id = mn2.pizzeria_id
ORDER BY pizza_name;

INSERT INTO menu(id, pizzeria_id, pizza_name, price)
VALUES (19, 2, 'greek pizza', 800);

INSERT INTO menu(id, pizzeria_id, pizza_name, price)
VALUES ((SELECT id FROM menu ORDER BY id DESC FETCH FIRST 1 ROWS ONLY)+1, (SELECT id FROM pizzeria WHERE name = 'Dominos'), 'sicilian pizza', 900);

insert into person_visits(id, person_id, pizzeria_id, visit_date)
values ((SELECT max(id)+1 FROM person_visits), (SELECT id FROM person WHERE name = 'Denis'), (SELECT id FROM pizzeria WHERE name = 'Dominos'), '2022-02-24');


insert into person_visits(id, person_id, pizzeria_id, visit_date)
values ((SELECT max(id)+1 FROM person_visits), (SELECT id FROM person WHERE name = 'Irina'), (SELECT id FROM pizzeria WHERE name = 'Dominos'), '2022-02-24');

insert into person_order(id, person_id, menu_id, order_date)
values ((SELECT max(id)+1 FROM person_order), (SELECT id FROM person WHERE name = 'Denis'), (SELECT id FROM menu WHERE pizza_name = 'sicilian pizza'), '2022-02-24');


insert into person_order(id, person_id, menu_id, order_date)
values ((SELECT max(id)+1 FROM person_order), (SELECT id FROM person WHERE name = 'Irina'), (SELECT id FROM menu WHERE pizza_name = 'sicilian pizza'), '2022-02-24');

UPDATE menu
SET price = price - price * 0.1
WHERE pizza_name = 'greek pizza';

INSERT INTO person_order(id, person_id, menu_id, order_date)
SELECT
    (SELECT max(id)
     FROM person_order) + num,
       ps.id,
       mn.id,
       '2022-02-25'
FROM generate_series(
                         (SELECT min(id)
                          FROM person),
                         (SELECT max(id)
                          FROM person)) as num
JOIN person AS ps ON ps.id = num
CROSS JOIN menu AS mn
WHERE mn.pizza_name = 'greek pizza';

DELETE
FROM menu
WHERE pizza_name = 'greek pizza';

DELETE
FROM person_order
WHERE order_date = '2022-02-25';