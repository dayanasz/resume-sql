CREATE VIEW v_persons_female AS
SELECT *
FROM person
WHERE gender = 'female';

CREATE VIEW v_persons_male AS
SELECT *
FROM person
WHERE gender = 'male';

SELECT *
FROM v_persons_female;

SELECT *
FROM v_persons_male;

--------

SELECT name
FROM v_persons_female
UNION
SELECT name
FROM v_persons_male
ORDER BY name;

--------

CREATE VIEW v_generated_dates AS
SELECT d::date AS generated_date
FROM generate_series('2022-01-01'::date, '2022-01-31'::date, '1 day') AS d
ORDER BY generated_date;

SELECT *
FROM v_generated_dates;

SELECT count(*) = 31 AS CHECK,  --checlist check
      min(generated_date) AS check1,
      max(generated_date) AS check2
FROM v_generated_dates;

--------

SELECT generated_date AS missing_date
FROM v_generated_dates
EXCEPT
SELECT visit_date AS missing_date
FROM person_visits
ORDER BY missing_date;

--------

CREATE VIEW v_symmetric_union AS
    (SELECT person_id
     FROM person_visits
     WHERE visit_date = '2022-01-02'
     EXCEPT SELECT person_id
     FROM person_visits
     WHERE visit_date = '2022-01-06')
UNION
    (SELECT person_id
     FROM person_visits
     WHERE visit_date = '2022-01-06'
     EXCEPT SELECT person_id
     FROM person_visits
     WHERE visit_date = '2022-01-02')
ORDER BY person_id;

SELECT *
FROM v_symmetric_union;

--------

CREATE VIEW v_price_with_discount AS
SELECT ps.name AS name,
       mn.pizza_name AS pizza_name,
       mn.price AS price,
       ROUND(mn.price - mn.price * 0.1) AS discount_price
FROM person_order AS po
LEFT JOIN person AS ps ON po.person_id = ps.id
LEFT JOIN menu AS mn ON po.menu_id = mn.id
ORDER BY name,
         pizza_name;

SELECT *
FROM v_price_with_discount;

--------

CREATE MATERIALIZED VIEW mv_dmitriy_visits_and_eats AS
SELECT pz.name AS pizzeria_name
FROM menu AS mn
INNER JOIN pizzeria pz ON pz.id = mn.pizzeria_id
INNER JOIN person_visits pv ON mn.pizzeria_id = pv.pizzeria_id
INNER JOIN person ps ON ps.id = pv.person_id
WHERE price < 800
    AND ps.name = 'Dmitriy'
    AND visit_date = '2022-01-08';

SELECT *
FROM mv_dmitriy_visits_and_eats;

--------

INSERT INTO person_visits(id, person_id, pizzeria_id, visit_date)
VALUES ((SELECT max(id)+1 FROM person_visits), (SELECT id FROM person WHERE name = 'Dmitriy'), (SELECT id FROM pizzeria WHERE name = 'DoDo Pizza'), '2022-01-08');

REFRESH MATERIALIZED VIEW mv_dmitriy_visits_and_eats;

SELECT *
FROM mv_dmitriy_visits_and_eats;

DELETE
FROM person_visits
WHERE person_id =
        (SELECT id
         FROM person
         WHERE name = 'Dmitriy')
    AND visit_date = '2022-01-08'
    AND pizzeria_id =
        (SELECT id
         FROM pizzeria
         WHERE name = 'DoDo Pizza');

--------

DROP VIEW v_persons_female; --00 task

DROP VIEW v_persons_male;

DROP VIEW v_generated_dates; --02 task

DROP VIEW v_symmetric_union; --04 task

DROP VIEW v_price_with_discount; --05 task

DROP MATERIALIZED VIEW mv_dmitriy_visits_and_eats; --06 task