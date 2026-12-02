-- DQL (órai+házi)
-- 1. feladat
-- Kérdezd le az összes dolgozó keresztnevét (FIRST_NAME), vezetéknevét (LAST_NAME) és e-mail címét (EMAIL) az EMPLOYEES táblából!
SELECT first_name,
       last_name,
       email
FROM employees;

-- 2. feladat
-- Listázd ki a részlegek nevét (DEPARTMENT_NAME) a DEPARTMENTS táblából, ábécésorrendbe rendezve!
SELECT department_name
FROM departments
ORDER BY department_name;

-- 3. feladat
-- Keresd meg azokat a munkaköröket a JOBS táblában, ahol a maximális fizetés (MAX_SALARY) meghaladja a 10 000-et!
SELECT job_title
FROM jobs
WHERE max_salary > 10000;

-- 4. feladat
-- Kérdezd le azoknak a dolgozóknak az adatait, akiknek nincs közvetlen felettesük (a MANAGER_ID mező üres az EMPLOYEES táblában)!
SELECT first_name,
       last_name,
       email
FROM employees
WHERE manager_id IS NULL;

-- 5. feladat
-- Listázd ki a LOCATIONS táblából a városokat (CITY) és az államokat/tartományokat (STATE_PROVINCE), de csak azokat a sorokat, ahol a tartomány ki van töltve!
SELECT city,
       state_province
FROM locations
WHERE state_province IS NOT NULL;

-- 6. feladat
-- Jelenítsd meg a dolgozók teljes nevét egyetlen oszlopban (pl. "Steven King"), és egy új oszlopban számold ki az éves fizetésüket (a SALARY oszlop 12-szeresét)!
SELECT first_name || ' ' || last_name AS teljes_nev,
       salary * 12 AS fizu
FROM employees;

-- 7. feladat
-- Írasd ki a dolgozók felvételi dátumát (HIRE_DATE) úgy, hogy csak az évet mutassa!
SELECT first_name,
       EXTRACT(YEAR FROM hire_date) AS felveteli_datum
FROM employees;

-- 8. feladat
-- A JOB_HISTORY táblából számold ki napokban, hogy az egyes korábbi munkaköröket mennyi ideig töltötték be (a START_DATE és END_DATE különbsége)!
SELECT job_id,
       SUM(end_date-start_date) AS osszes_nap
FROM job_history
GROUP BY job_id;

-- 9. feladat
-- Készíts egy riportot: ha a dolgozó fizetése (SALARY) nagyobb mint 8000, írja mellé, hogy 'Kiemelt', egyébként 'Átlagos'!
SELECT first_name,
       salary,
       CASE
           WHEN salary > 8000 THEN 'Kiemelt'
           ELSE 'Átlagos'
       END AS riport
FROM employees;

-- 10. feladat
-- Írasd ki a régiók nevét (REGION_NAME) a REGIONS táblából csupa nagybetűvel!
SELECT UPPER(region_name) AS regio_neve
FROM regions;

-- 11. feladat
-- Számold össze, hány részleg (DEPARTMENT_ID) található a DEPARTMENTS táblában!
SELECT COUNT(department_id) AS reszlegek_szama
FROM departments;

-- 12. feladat
-- Határozd meg a legalacsonyabb, a legmagasabb és az átlagos fizetést (SALARY) az egész cégre vonatkozóan az EMPLOYEES tábla alapján!
SELECT MIN(salary) AS minimum_ber,
       MAX(salary) AS maximum_ber,
       ROUND(AVG(salary), 2) AS atlag_ber
FROM employees;

-- 13. feladat
-- Csoportosítsd a dolgozókat a DEPARTMENT_ID alapján, és írasd ki, hogy melyik részlegen hány fő dolgozik!
SELECT department_id,
       COUNT(employee_id) AS dolgozok
FROM employees
GROUP BY department_id;

-- 14. feladat
-- Bővítsd az előző feladatot: csak azokat a részlegeket listázd ki, ahol az átlagos fizetés eléri a 7000-et!
SELECT department_id,
       ROUND(AVG(salary), 2) AS atlag_fizu
FROM employees
GROUP BY department_id
HAVING AVG(salary)>=7000;

-- 15. feladat
-- Kapcsold össze az EMPLOYEES és a DEPARTMENTS táblákat, és írasd ki a dolgozó vezetéknevét a részlege nevével együtt!
SELECT e.last_name,
       d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- 16. feladat
-- Kapcsold össze a DEPARTMENTS és LOCATIONS táblákat! Melyik részleg melyik városban található?
SELECT d.department_name,
       l.city
FROM departments d
JOIN locations l ON d.location_id = l.location_id;

-- 17. feladat
-- Írj háromtáblás lekérdezést! Kapcsold össze a dolgozókat, a munkaköröket (JOBS) és a részlegeket. Írasd ki a dolgozó nevét, a munkakör megnevezését és a részleg nevét!
SELECT e.first_name || ' ' || e.last_name AS dolgozo_neve,
       j.job_title,
       d.department_name
FROM employees e
JOIN jobs j ON e.job_id = j.job_id
JOIN departments d ON e.department_id = d.department_id;

-- 18. feladat
-- Kérdezd le az EMP_DETAILS_VIEW nézetből az összes dolgozót, majd szűrd ki azokat, akik a "Europe" régióban dolgoznak!
SELECT first_name,
    last_name,
    region_name
FROM emp_details_view
WHERE region_name = 'Europe';
    
-- 19. feladat
-- Keresd ki a SECURE_DML nevű tárolt eljárás forráskódját az ALL_SOURCE rendszernézetből!
SELECT line,
       text
FROM user_source
WHERE name = 'SECURE_DML'
      AND type = 'PROCEDURE'
ORDER BY line;

-- 20. feladat
-- Kérdezd le az ALL_TRIGGERS rendszernézetből, hogy az UPDATE_JOB_HISTORY trigger melyik táblához kapcsolódik, és milyen esemény váltja ki!
SELECT table_name,
       triggering_event,
       trigger_type
FROM all_triggers
WHERE trigger_name = 'UPDATE_JOB_HISTORY';


-- DDL (órai+házi)
-- 1. feladat
-- Hozd létre az edzok táblát! Tartalmazzon egy id oszlopot (legyen elsődleges kulcs, automatikusan generált sorszámmal),
-- egy nev (szöveg, max 50 karakter) és egy regio (szöveg, max 50 karakter) oszlopot!
CREATE TABLE edzok (
    id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    nev VARCHAR(50),
    regio VARCHAR(50)
);

-- 2. feladat
-- Hozd létre a pokemonok táblát! Oszlopai: id (szám, elsődleges kulcs), nev (szöveg, max 50), tipus (szöveg, max 50) és
-- alap_hp (szám). Itt az id ne legyen automatikusan generált, mert a hivatalos Pokédex számokat fogjuk használni!
CREATE TABLE pokemonok (
    id NUMBER PRIMARY KEY,
    nev VARCHAR(50),
    tipus Varchar(50),
    alap_hp NUMBER
);

-- 3. feladat
-- Hozd létre a befogasok kapcsolótáblát! Oszlopai: id (automatikusan generált elsődleges kulcs), szint (szám), valamint
-- két idegen kulcs: edzo_id (hivatkozzon az edzok táblára) és pokemon_id (hivatkozzon a pokemonok táblára).
CREATE TABLE befogasok (
    id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    szint NUMBER,
    edzo_id NUMBER REFERENCES edzok(id),
    pokemon_id NUMBER REFERENCES pokemonok(id)
);

-- 4. feladat
-- Módosítsd az edzok tábla szerkezetét (ALTER TABLE)! Adj hozzá két új oszlopot: kezdes_eve (szám) és tapasztalat_pont (szám).
ALTER TABLE edzok ADD (
    kezdes_eve NUMBER,
    tapasztalat_pont NUMBER
);

-- 5. feladat
-- Hozz létre egy teszt_tabla nevű táblát egyetlen tetszőleges oszloppal, majd azonnal töröld is le a rendszerből (DROP TABLE)!
Create Table teszt_tabla (
    teszt VARCHAR(50)
);
DROP TABLE teszt_tabla;


-- DML (órai+kieg)
-- 1. feladat
-- Szúrj be (INSERT) egy új edzőt az edzok táblába! A neve legyen 'Ash Ketchum', régiója 'Kanto', kezdés éve 1997, tapasztalati pontja pedig 1500.
-- (Az id oszlopot ne add meg, az automatikusan generálódik!)
INSERT INTO edzok (nev, regio, kezdes_eve, tapasztalat_pont) VALUES ('ASH', 'Kanto', 2026, 1500);
SELECT nev FROM edzok;

-- 2. feladat
-- Szúrj be három Pokémont a pokemonok táblába egyetlen tranzakción belül: Bulbasaur (id: 1, Fű, HP: 45),
-- Charmander (id: 4, Tűz, HP: 39) és Pikachu (id: 25, Elektromos, HP: 35). Véglegesítsd a módosításokat a rendszerben!
INSERT INTO pokemonok (id, nev, tipus, alap_hp) VALUES (1, 'as', 'Fű', 45);
INSERT INTO pokemonok (id, nev, tipus, alap_hp) VALUES (2, 'df', 'Tűz', 39);
INSERT INTO pokemonok (id, nev, tipus, alap_hp) VALUES (3, 'gh', 'Áram', 41);
COMMIT;

-- 3. feladat
-- Rögzítsd a befogasok táblába, hogy Ash (akinek az id-ja 1) befogta Pikachut (akinek az id-ja 25), és a Pokémon szintje 50-es! Véglegesítsd!
INSERT INTO befogasok (
    edzo_id,
    pokemon_id,
    szint
)
VALUES (1, 1, 50);
COMMIT;
SELECT * FROM befogasok;

-- 4. feladat
-- Módosítsd (UPDATE) Ash Ketchum tapasztalati pontját! Növeld meg a jelenlegi értékét 500-zal. Véglegesítsd!
UPDATE edzok
SET tapasztalat_pont = tapasztalat_pont + 500
WHERE nev = 'ASH';

COMMIT;

-- 5. feladat
-- Kezdj egy új tranzakciót! Töröld (DELETE) Ash Ketchum befogását a befogasok táblából.
-- Kérdezd le a táblát, hogy lásd, eltűnt.
-- Ezután vonjad vissza a tranzakciót (ROLLBACK), és ellenőrizd újra a táblát, hogy a törölt adat visszatért-e!
DELETE FROM befogasok
WHERE edzo_id = 1;

SELECT * FROM befogasok;

ROLLBACK;

SELECT * FROM befogasok;


-- PL/SQL (órai+kieg)
SET SERVEROUTPUT ON;
-- 1. feladat
-- Írj egy névtelen PL/SQL blokkot, amely a DBMS_OUTPUT.PUT_LINE segítségével kiírja a konzolra: "Üdvözöllek a PL/SQL világában!"
DECLARE
    -- változók, konstansok
BEGIN
    -- utasítások
    DBMS_OUTPUT.PUT_LINE('Hello world');
-- EXCEPTION
    -- hibakezelés
END;
/

-- 2. feladat
-- Készíts egy blokkot, amelyben deklarálsz egy szöveges változót (v_nev) 'Pikachu' értékkel, és egy szám típusú változót (v_szint) 10-es értékkel. Írasd ki őket egy mondatba fűzve!
DECLARE
    v_nev VARCHAR(50) := 'Pikachu';
    v_szint NUMBER := 10;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Pokémon neve: ' || v_nev || v_szint);    
END;
/

-- 3. feladat
-- Deklarálj egy v_edzo_nev változót az edzok tábla nev oszlopának típusával (%TYPE). Adj neki tetszőleges értéket, és írasd ki!
DECLARE
    v_edzo_nev edzok.nev%TYPE := 'Misty';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Edző neve: ' || v_edzo_nev);    
END;
/

-- 4. feladat
-- Írj egy blokkot, amely beolvassa a 25-ös azonosítójú Pokémon (Pikachu) alap HP-ját a pokemonok táblából egy változóba, majd kiírja azt!
SELECT alap_hp FROM pokemonok WHERE id = 3;

DECLARE
    v_hp pokemonok.alap_hp%TYPE;
BEGIN
    SELECT alap_hp
    INTO v_hp
    FROM pokemonok
    WHERE id = 3;
    DBMS_OUTPUT.PUT_LINE('Alap hp: ' || v_hp);
END;
/

-- 5. feladat
-- Kérdezd le az 1-es azonosítójú edző (Ash Ketchum) tapasztalati pontját (tapasztalat_pont) egy változóba!
-- Írj egy IF-ELSIF-ELSE szerkezetet: ha az XP > 2000, írja ki, hogy "Mester", ha > 1000, akkor "Haladó", egyébként "Kezdő"!
DECLARE
    v_tap edzok.tapasztalat_pont%TYPE;
BEGIN
    SELECT tapasztalat_pont
    INTO v_tap
    FROM edzok
    WHERE id = 1;

    IF v_tap > 2000 THEN
        DBMS_OUTPUT.PUT_LINE('Mester');
    ELSIF v_tap > 1000 THEN
        DBMS_OUTPUT.PUT_LINE('Haladó');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Kezdő');
    END IF;
END;
/

-- 6. feladat
-- Deklarálj egy v_tipus változót 'Tűz' kezdőértékkel. Készíts egy CASE szerkezetet (IF nélkül!), ami megvizsgálja a változót:
-- ha 'Tűz', írja ki: "Támadó"; ha 'Víz', akkor "Kiegyensúlyozott"; egyébként "Egyéb".
DECLARE
    v_tipus VARCHAR2(50) := 'Tűz';
BEGIN
    CASE v_tipus
        WHEN 'Tűz' THEN
            DBMS_OUTPUT.PUT_LINE('Támadó');
        WHEN 'Víz' THEN
            DBMS_OUTPUT.PUT_LINE('Kiegyensúlyozott');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Egyéb');
    END CASE;
END;
/

-- 7. feladat
-- Készíts egy egyszerű LOOP ciklust, ami 1-től 5-ig elszámol, és minden lépésben kiírja az aktuális számot! Ne felejtsd el az EXIT WHEN kilépési feltételt!
DECLARE
    v_szam NUMBER := 1;
BEGIN
    LOOP
        DBMS_OUTPUT.PUT_LINE(v_szam);
        v_szam := v_szam + 1;
        EXIT WHEN v_szam > 5;
    END LOOP;
END;
/

-- 8. feladat
-- Írj egy WHILE ciklust, ami egy v_hp változót növel 10-ről 50-re, tízesével lépkedve, és kiírja az értékeket!
DECLARE
    v_hp NUMBER := 10;
BEGIN
    WHILE v_hp <= 50 LOOP
        DBMS_OUTPUT.PUT_LINE(v_hp);
        v_hp := v_hp + 10;
    END LOOP;
END;
/

-- 9. feladat
-- Készíts egy FOR ciklust, ami 1-től 3-ig fut. Írja ki a konzolra: "Ciklus iteráció: [szám]"!
BEGIN
    FOR i IN 1..3 LOOP
        DBMS_OUTPUT.PUT_LINE('Ciklus iteráció: ' || i);
    END LOOP;
END;
/

-- 10. feladat
-- Komplex: Használj egy FOR ciklust (1..3), és minden iterációban szúrj be (INSERT) egy új fiktív Pokémont a pokemonok táblába.
-- Az id legyen 100 + a ciklusváltozó, a neve "Tesztmon " és a ciklusváltozó, a típusa "Normál". A blokk végén véglegesíts (COMMIT)!
BEGIN
    FOR i IN 1..3 LOOP
        INSERT INTO pokemonok (id, nev, tipus, alap_hp)
        VALUES (100 + i, 'Tesztmon ' || i, 'Normál', 50);
    END LOOP;

    COMMIT;
END;
/


-- HÁZI FELADAT
-- A pokemonok táblát használva írj PL/SQL blokkot: Lekéri és kiíratja a legkisebb ALAP_HP-val rendelkező pokémon nevét és típusát
DECLARE
    v_nev pokemonok.nev%TYPE;
    v_tipus pokemonok.tipus%TYPE;
BEGIN
    SELECT nev,
           tipus
    INTO v_nev,
         v_tipus
    FROM pokemonok
    WHERE alap_hp = (SELECT MIN(alap_hp) FROM pokemonok)
    FETCH FIRST 1 ROW ONLY;

    DBMS_OUTPUT.PUT_LINE('Név: ' || v_nev || ', Típus: ' || v_tipus);
END;
/

-- Fibonacci
DECLARE
    v_hanyadik NUMBER := 10;
    v_a NUMBER := 0;
    v_b NUMBER := 1;
    v_kovetkezo NUMBER;
BEGIN
    FOR i IN 2..v_hanyadik LOOP
        v_kovetkezo := v_a + v_b;
        v_a := v_b;
        v_b := v_kovetkezo;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('A ' || v_hanyadik || '. Fibonacci-szám: ' || v_b);
END;
/
-- Fügvénnyel
CREATE FUNCTION fibonacci (p_hanyadik IN NUMBER)
RETURN NUMBER
IS
    v_a NUMBER := 0;
    v_b NUMBER := 1;
    v_temp NUMBER;
BEGIN
    IF p_hanyadik <= 0 THEN
        RETURN 0;
    ELSIF p_hanyadik = 1 THEN
        RETURN 1;
    END IF;

    FOR i IN 2..p_hanyadik LOOP
        v_temp := v_a + v_b;
        v_a := v_b;
        v_b := v_temp;
    END LOOP;

    RETURN v_b;
END;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('A 10. Fibonacci-szám: ' || fibonacci(10));
END;
/