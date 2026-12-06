-- =====================================================================
-- Adatbázisrendszerek II. - Beadandó II.
-- =====================================================================

SET SERVEROUTPUT ON;

-- =====================================================================
-- 1. Kurzorok és kivételkezelés: 4., 5., 6. feladat
-- =====================================================================

-- Előkészítés a 4. feladathoz: a TOO_MANY_ROWS hibához legalább két
-- 'Tűz' típusú Pokémon kell. Az alap adatokban csak Charmander van,
-- ezért beszúrjuk Vulpixet is (ha már létezik, nem történik semmi).
MERGE INTO pokemonok p
USING (SELECT 37 AS pokedex_szam, 'Vulpix' AS nev, 'Tűz' AS tipus, 38 AS alap_hp FROM dual) s
ON (p.pokedex_szam = s.pokedex_szam)
WHEN NOT MATCHED THEN
   INSERT (pokedex_szam, nev, tipus, alap_hp)
   VALUES (s.pokedex_szam, s.nev, s.tipus, s.alap_hp);

COMMIT;

-- 4. Olvass be egy változóba egy 'Tűz' típusú Pokémon nevet,
--    és kapd el a TOO_MANY_ROWS kivételt!
DECLARE
   v_nev pokemonok.nev%TYPE;
BEGIN
   SELECT nev
   INTO v_nev
   FROM pokemonok
   WHERE tipus = 'Tűz';

   DBMS_OUTPUT.PUT_LINE('A Tűz típusú Pokémon neve: ' || v_nev);
EXCEPTION
   WHEN TOO_MANY_ROWS THEN
      DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
   WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Nincs Tűz típusú Pokémon a táblában!');
END;
/

-- 5. Saját kivétel: ha az 1-es edző tapasztalati pontja pontosan 1500,
--    váltsd ki az e_gyanus_pontszam kivételt!
DECLARE
   v_xp              edzok.tapasztalat_pont%TYPE;
   e_gyanus_pontszam EXCEPTION;
BEGIN
   SELECT tapasztalat_pont
   INTO v_xp
   FROM edzok
   WHERE edzo_id = 1;

   IF v_xp = 1500 THEN
      RAISE e_gyanus_pontszam;
   END IF;

   DBMS_OUTPUT.PUT_LINE('Az 1-es edző tapasztalati pontja: ' || v_xp);
EXCEPTION
   WHEN e_gyanus_pontszam THEN
      DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
   WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Nem található az 1-es azonosítójú edző!');
END;
/

-- 6. FOR UPDATE kurzor: a 'Normál' típusú Pokémonok alap HP-ja nő 10-zel
--    (WHERE CURRENT OF), majd COMMIT és kiírás.
DECLARE
   CURSOR c_normal_pokemonok IS
      SELECT alap_hp
      FROM pokemonok
      WHERE tipus = 'Normál'
      FOR UPDATE OF alap_hp;
BEGIN
   FOR r_pokemon IN c_normal_pokemonok LOOP
      UPDATE pokemonok
      SET alap_hp = alap_hp + 10
      WHERE CURRENT OF c_normal_pokemonok;
   END LOOP;

   COMMIT;
   DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/

-- =====================================================================
-- 2. Tárolt eljárások: 4., 5. feladat
-- =====================================================================

-- 4. sp_szintlepes: a megadott befogás szintje nő 1-gyel.
--    SQL%ROWCOUNT = 0 esetén hibaüzenet, egyébként COMMIT és siker üzenet.
CREATE OR REPLACE PROCEDURE sp_szintlepes (
   p_befogas_id IN befogasok.befogas_id%TYPE
) IS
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
END sp_szintlepes;
/

-- Teszt: létező (1) és nem létező (999) befogás
BEGIN
   sp_szintlepes(1);
   sp_szintlepes(999);
END;
/

-- 5. sp_edzo_statisztika: IN paraméter az edző azonosítója,
--    OUT paraméterek az edző neve és a befogott Pokémonjainak száma.
CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
   p_edzo_id IN  edzok.edzo_id%TYPE,
   p_nev     OUT edzok.nev%TYPE,
   p_db      OUT NUMBER
) IS
BEGIN
   SELECT nev
   INTO p_nev
   FROM edzok
   WHERE edzo_id = p_edzo_id;

   SELECT COUNT(*)
   INTO p_db
   FROM befogasok
   WHERE edzo_id = p_edzo_id;
EXCEPTION
   WHEN NO_DATA_FOUND THEN
      p_nev := NULL;
      p_db  := 0;
END sp_edzo_statisztika;
/

-- Teszt: névtelen blokk, változókkal hívjuk meg az eljárást
DECLARE
   v_nev edzok.nev%TYPE;
   v_db  NUMBER;
BEGIN
   sp_edzo_statisztika(1, v_nev, v_db);

   IF v_nev IS NULL THEN
      DBMS_OUTPUT.PUT_LINE('Nem létezik ilyen edző!');
   ELSE
      DBMS_OUTPUT.PUT_LINE('Edző neve: ' || v_nev);
      DBMS_OUTPUT.PUT_LINE('Befogott Pokémonok száma: ' || v_db);
   END IF;
END;
/

-- =====================================================================
-- 3. Triggerek: 4., 5. feladat
-- =====================================================================

-- 4. trg_xp_vedelem: negatív tapasztalati pont esetén hiba (-20001),
--    a módosítás nem történik meg.
CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
   IF :NEW.tapasztalat_pont < 0 THEN
      RAISE_APPLICATION_ERROR(
         -20001,
         'A tapasztalati pont nem lehet negatív!'
      );
   END IF;
END;
/

-- 5. Teszt: Ash Ketchum (id: 1) tapasztalati pontját -50-re próbáljuk
--    állítani. A konzolon az ORA-20001 hibaüzenetnek kell megjelennie.
UPDATE edzok
SET tapasztalat_pont = -50
WHERE edzo_id = 1;

-- Ellenőrzés: a tapasztalati pont nem változott (továbbra is 1500)
SELECT edzo_id, nev, tapasztalat_pont
FROM edzok
WHERE edzo_id = 1;
