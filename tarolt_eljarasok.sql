SET SERVEROUTPUT ON;

-- 4. feladat

CREATE OR REPLACE PROCEDURE sp_szintlepes(p_befogas_id NUMBER)
IS
BEGIN
    UPDATE befogasok
    SET szint = szint + 1
    WHERE befogas_id = p_befogas_id;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Hiba: Nem létezik ilyen befogás!');
    ELSE
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');
    END IF;
END;
/

--teszt
BEGIN
    sp_szintlepes(1);
    sp_szintlepes(999);
END;
/

-- 5. feladat

CREATE OR REPLACE PROCEDURE sp_edzo_statisztika(
    p_edzo_id IN NUMBER,
    p_nev OUT VARCHAR2,
    p_db OUT NUMBER)
IS
BEGIN
    SELECT nev INTO p_nev
    FROM edzok
    WHERE edzo_id = p_edzo_id;

    SELECT COUNT(*) INTO p_db
    FROM befogasok
    WHERE edzo_id = p_edzo_id;
END;
/

--teszt 

DECLARE
    nev_v VARCHAR2(100);
    db NUMBER;
BEGIN
    sp_edzo_statisztika(1, nev_v, db);
    DBMS_OUTPUT.PUT_LINE(nev_v);
    DBMS_OUTPUT.PUT_LINE(db);
END;
/