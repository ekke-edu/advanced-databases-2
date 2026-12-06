-- 4. feladat

CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
    IF :NEW.tapasztalat_pont < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'A tapasztalati pont nem lehet negatív!');
    END IF;
END;
/

-- 5. feladat

UPDATE edzok
SET tapasztalat_pont = -50
WHERE edzo_id = 1;

SELECT * FROM edzok WHERE edzo_id = 1;