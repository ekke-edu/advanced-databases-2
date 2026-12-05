--Trigger 4

CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalati_pont ON edzok
FOR EACH ROW
WHEN (NEW.tapasztalati_pont < 0) -- A fejlécben a NEW elé nem kell kettőspont!
BEGIN
    RAISE_APPLICATION_ERROR(-20001, 'A tapasztalati pont nem lehet negatív!');
END;
/

--5

SET SERVEROUTPUT ON;

DECLARE
    v_xp_elozo NUMBER;
    v_xp_utan   NUMBER;
BEGIN
    -- 1. Lekérdezzük az eredeti értéket
    SELECT tapasztalati_pont INTO v_xp_elozo FROM edzok WHERE id = 1;
    DBMS_OUTPUT.PUT_LINE('Eredeti tapasztalati pont (ID: 1): ' || v_xp_elozo);

    -- 2. Beállítás
    UPDATE edzok 
    SET tapasztalati_pont = -50 
    WHERE id = 1;
    
    
    COMMIT;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Elkapjuk a hibát
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Kezelt hibaüzenet a konzolon: ' || SQLERRM);
END;
/

-- Ellenőrzés
SELECT id, nev, tapasztalati_pont 
FROM edzok 
WHERE id = 1;