--------------------------------- innentől HF


-- 3. Teszteld a triggert! Írj egy UPDATE utasítást, ami az 1-es azonosítójú befogás szintjét megnöveli 2-vel. Véglegesítsd (COMMIT), majd kérdezd le a naplo tábla tartalmát, hogy látod-e az automatikusan létrejött bejegyzést!

UPDATE befogasok
SET    szint = szint + 2
WHERE  befogas_id = 1;

COMMIT;

-- ellenőrzés: a legújabb bejegyzés legyen legfelül
SELECT id,
       esemeny_tipus,
       leiras,
       datum
FROM   naplo2
ORDER BY id DESC;


------------------------------------------------
-- II. Validáció és Adatvédelem (BEFORE Trigger)
------------------------------------------------

-- 4. Írj egy trg_xp_vedelem nevű triggert! Ez a trigger az edzok tábla tapasztalat_pont oszlopának frissítése előtt fusson le soronként (BEFORE UPDATE OF tapasztalat_pont ON edzok FOR EACH ROW). Vizsgálja meg az új XP értéket: ha az kisebb mint 0, dobjon egy saját hibaüzenetet és állítsa meg a tranzakciót! (Használd a RAISE_APPLICATION_ERROR beépített eljárást -20001-es hibakóddal).

-- 4. Negatív tapasztalati pont megakadályozása

CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
    -- ez a rész a :NEW a módosítás utáni, új értéket jelenti
    IF :NEW.tapasztalat_pont < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Hiba: A tapasztalati pont nem lehet negatív!'
        );
    END IF;
END;
/


-- 5. Teszteld az adatvédelmet! Próbálj meg írni egy UPDATE utasítást, amely Ash Ketchum (id: 1) tapasztalati pontját beállítja -50-re. Figyeld meg a konzolon megjelenő hibaüzenetet, és ellenőrizd egy SELECT-tel, hogy a módosítás valóban nem történt meg!

-- módosítás előtt ellenőrizzük az eredeti értéket
SELECT edzo_id,
       nev,
       tapasztalat_pont
FROM   edzok
WHERE  edzo_id = 1;

-- itt direkt kiváltunk egy hibát
UPDATE edzok
SET    tapasztalat_pont = -50
WHERE  edzo_id = 1;

-- Kapott hibaüzenet: ORA-20001: Hiba: A tapasztalati pont nem lehet negatív!

-- itt ellenőrizzük, hogy valóban nem történt módosíás
SELECT edzo_id,
       nev,
       tapasztalat_pont
FROM   edzok
WHERE  edzo_id = 1;