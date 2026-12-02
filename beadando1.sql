/*
Varga Dávid Márk - EIGT8Y - 1. beadandó
*/

--DQL feladatok
--2. feladat
SELECT department_name FROM departments ORDER BY department_name;

--3. feladat
SELECT * FROM jobs WHERE max_salary > 10000;

--5. feladat
SELECT city, state_province FROM locations WHERE state_province IS NOT NULL;

--8. feladat
SELECT job_id, start_date, end_date, end_date - start_date AS "Betöltött idő" FROM job_history;

--10. feladat
SELECT UPPER(region_name) FROM regions;

--11. feladat
SELECT COUNT(department_id) AS "Részlegek" FROM departments;

--15. feladat
SELECT e.last_name, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

--16 feladat
SELECT d.department_name, l.city
FROM departments d
JOIN locations l ON d.location_id = l.location_id;

--17. feladat
SELECT e.first_name || ' ' || e.last_name AS "Név", j.job_title, d.department_name
FROM employees e
JOIN jobs j ON e.job_id = j.job_id
JOIN departments d ON e.department_id = d.department_id;

--18. feladat
SELECT * FROM emp_details_view WHERE region_name = 'Europe';

--19. feladat
SELECT text
FROM all_source
WHERE NAME = 'SECURE_DML' AND TYPE = 'PROCEDURE';

--20. feladat
SELECT trigger_name, table_name, triggering_event
FROM all_triggers
WHERE trigger_name = 'UPDATE_JOB_HISTORY';

/*
PLSQL feladatok
1. feladat
*/

DECLARE
    v_nev pokemonok.nev%TYPE;
    v_tipus pokemonok.tipus%TYPE;
BEGIN
    SELECT nev, tipus
        INTO v_nev, v_tipus
        FROM pokemonok
        WHERE alap_hp IS NOT NULL
        ORDER BY alap_hp 
        FETCH FIRST 1 ROW ONLY;
    DBMS_OUTPUT.PUT_LINE('Név: ' || v_nev || ', Típus: ' || v_tipus);
END;
/

--2. feladat
CREATE OR REPLACE FUNCTION fibonacci(n NUMBER) RETURN NUMBER IS
BEGIN
    IF n <= 1 THEN
        RETURN n;
    END IF;
    RETURN fibonacci(n - 1) + fibonacci(n - 2);
END;
/

--első 10 és egy adott fibonacci szám kiírása
BEGIN
    FOR i IN 0 .. 9 LOOP
        DBMS_OUTPUT.PUT_LINE(fibonacci(i));
    END LOOP;
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE(fibonacci(10));
END;
/

