# Beadandó

## I.

### DQL

```sql
-- 2.
SELECT department_name FROM departments ORDER BY department_name;

-- 3.
SELECT job_id, job_title, max_salary FROM jobs WHERE max_salary > 10000;

-- 5.
SELECT city, state_province FROM locations WHERE state_province IS NOT NULL;

-- 8.
SELECT employee_id, job_id, end_date - start_date AS napok FROM job_history;

-- 10.
SELECT UPPER(region_name) AS region_name FROM regions;

-- 11.
SELECT COUNT(department_id) AS reszlegek_szama FROM departments;

-- 15.
SELECT e.last_name, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- 16.
SELECT d.department_name, l.city
FROM departments d
JOIN locations l ON d.location_id = l.location_id;

-- 17.
SELECT e.first_name || ' ' || e.last_name AS nev, j.job_title, d.department_name
FROM employees e
JOIN jobs j        ON e.job_id = j.job_id
JOIN departments d ON e.department_id = d.department_id;

-- 18.
SELECT * FROM emp_details_view;
SELECT * FROM emp_details_view WHERE region_name = 'Europe';

-- 19.
SELECT line, text FROM all_source
WHERE name = 'SECURE_DML' AND type = 'PROCEDURE'
ORDER BY line;

-- 20.
SELECT table_name, triggering_event, trigger_type
FROM all_triggers
WHERE trigger_name = 'UPDATE_JOB_HISTORY';
```

### PL/SQL blokk

```sql
SET SERVEROUTPUT ON;

DECLARE
    v_nev   pokemonok.nev%TYPE;
    v_tipus pokemonok.tipus%TYPE;
BEGIN
    SELECT nev, tipus INTO v_nev, v_tipus
    FROM pokemonok
    ORDER BY alap_hp
    FETCH FIRST 1 ROW ONLY;

    DBMS_OUTPUT.put_line(v_nev || ' (' || v_tipus || ')');
END;
/
```

### Fibonacci

```sql
CREATE OR REPLACE FUNCTION fn_fibonacci(p_n IN NUMBER) RETURN NUMBER IS
    v_elozo NUMBER := 0;
    v_akt   NUMBER := 1;
    v_uj    NUMBER;
BEGIN
    IF p_n <= 0 THEN
        RETURN 0;
    END IF;

    FOR i IN 2 .. p_n LOOP
        v_uj    := v_elozo + v_akt;
        v_elozo := v_akt;
        v_akt   := v_uj;
    END LOOP;

    RETURN v_akt;
END fn_fibonacci;
/

BEGIN
    FOR i IN 0 .. 10 LOOP
        DBMS_OUTPUT.put_line('F(' || i || ') = ' || fn_fibonacci(i));
    END LOOP;
END;
/
```

## II.

### Kurzor 4.

```sql
DECLARE
    v_nev pokemonok.nev%TYPE;
BEGIN
    SELECT nev INTO v_nev FROM pokemonok WHERE tipus = 'Tűz';
    DBMS_OUTPUT.put_line(v_nev);
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.put_line('Egyszerre több sor is érkezett, használj kurzort!');
END;
/
```

### Kurzor 5.

```sql
DECLARE
    v_pont            edzok.tapasztalat_pont%TYPE;
    e_gyanus_pontszam EXCEPTION;
BEGIN
    SELECT tapasztalat_pont INTO v_pont FROM edzok WHERE edzo_id = 1;

    IF v_pont = 1500 THEN
        RAISE e_gyanus_pontszam;
    END IF;

    DBMS_OUTPUT.put_line(v_pont);
EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.put_line('Túl kerek ez a pontszám, valami gyanús!');
END;
/
```

### Kurzor 6.

```sql
DECLARE
    CURSOR c_normal IS
        SELECT alap_hp FROM pokemonok
        WHERE tipus = 'Normál'
        FOR UPDATE OF alap_hp;
BEGIN
    FOR r IN c_normal LOOP
        UPDATE pokemonok SET alap_hp = alap_hp + 10
        WHERE CURRENT OF c_normal;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.put_line('A Normál típusok buffot kaptak!');
END;
/
```

### Tárolt eljárás 4.

```sql
CREATE OR REPLACE PROCEDURE sp_szintlepes(p_befogas_id IN befogasok.befogas_id%TYPE) IS
BEGIN
    UPDATE befogasok SET szint = szint + 1 WHERE befogas_id = p_befogas_id;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.put_line('Hiba: Nem létezik ilyen befogás!');
    ELSE
        COMMIT;
        DBMS_OUTPUT.put_line('Sikeres szintlépés!');
    END IF;
END sp_szintlepes;
/

EXECUTE sp_szintlepes(1);
EXECUTE sp_szintlepes(999);
```

### Tárolt eljárás 5.

```sql
CREATE OR REPLACE PROCEDURE sp_edzo_statisztika(
    p_edzo_id IN  edzok.edzo_id%TYPE,
    p_nev     OUT edzok.nev%TYPE,
    p_db      OUT NUMBER
) IS
BEGIN
    SELECT nev INTO p_nev FROM edzok WHERE edzo_id = p_edzo_id;
    SELECT COUNT(*) INTO p_db FROM befogasok WHERE edzo_id = p_edzo_id;
END sp_edzo_statisztika;
/

DECLARE
    v_nev edzok.nev%TYPE;
    v_db  NUMBER;
BEGIN
    sp_edzo_statisztika(1, v_nev, v_db);
    DBMS_OUTPUT.put_line(v_nev || ': ' || v_db);
END;
/
```

### Trigger 4.

```sql
CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
    IF :NEW.tapasztalat_pont < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'A tapasztalati pont nem lehet negatív!');
    END IF;
END;
/
```

### Trigger 5.

```sql
UPDATE edzok SET tapasztalat_pont = -50 WHERE edzo_id = 1;

SELECT nev, tapasztalat_pont FROM edzok WHERE edzo_id = 1;
```
