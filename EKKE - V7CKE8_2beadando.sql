-- I. Kurzorok (Több sor feldolgozása)
-- 1. feladat
-- Írj egy PL/SQL blokkot, amelyben deklarálsz egy kurzort (c_pokemonok).
-- A kurzor kérdezze le az összes Pokémon nevét és típusát a pokemonok táblából.
-- Egy FOR ciklus segítségével iterálj végig a kurzoron, és írasd ki az adatokat "Név - Típus" formátumban!
DECLARE
    CURSOR c_pokemonok IS
        SELECT nev, tipus
        FROM pokemonok;
BEGIN
    FOR r IN c_pokemonok LOOP
        DBMS_OUTPUT.PUT_LINE(r.nev || ' - ' || r.tipus);
    END LOOP;
END;
/

-- 2. feladat
-- Készíts egy paraméteres kurzort! A kurzor neve legyen c_edzok, paraméterként kapjon egy régió nevet (p_regio),
-- és listázza ki az adott régióba tartozó edzők neveit. Futtasd le a kurzort a 'Kanto' régióra, és írasd ki az eredményeket!
DECLARE
    CURSOR c_edzok (p_regio edzok.regio%TYPE) IS
        SELECT nev
        FROM edzok
        WHERE regio = p_regio;
BEGIN
    FOR r IN c_edzok('Kanto') LOOP
        DBMS_OUTPUT.PUT_LINE(r.nev);
    END LOOP;
END;
/

-- 3. feladat
-- Készíts egy blokkot, amely beolvassa a 999-es azonosítójú Pokémon nevét egy változóba, majd kiírja azt.
-- (Mivel ilyen ID nincs, a program hibára fog futni). Írj a blokk végére egy kivételkezelő részt (EXCEPTION),
-- kapd el a NO_DATA_FOUND hibát, és a hibaüzenet helyett írd ki: "Nem található ilyen Pokémon a Pokedexben!"
DECLARE
    v_nev pokemonok.nev%TYPE;
BEGIN
    SELECT nev INTO v_nev
    FROM pokemonok
    WHERE id = 1;

    DBMS_OUTPUT.PUT_LINE(v_nev);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nem található ilyen Pokémon a Pokedexben!');
END;
/

-- 4. feladat
-- Próbálj meg beolvasni egy változóba olyan Pokémon nevet, aminek a típusa 'Tűz'.
-- (Mivel a korábbi feladatokban több Tűz típusút is beszúrtunk, ez hibát fog dobni).
-- Kapd el a TOO_MANY_ROWS kivételt, és írd ki: "Egyszerre több sor is érkezett, használj kurzort!"
DECLARE
    v_nev pokemonok.nev%TYPE;
BEGIN
    SELECT nev INTO v_nev
    FROM pokemonok
    WHERE tipus = 'Tűz';

    DBMS_OUTPUT.PUT_LINE(v_nev);
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;
/


-- 5. feladat
-- Hozz létre egy saját, egyéni kivételt! Olvasd be az 1-es azonosítójú edző tapasztalati pontját.
-- Ha ez az érték pontosan 1500, akkor válts ki (RAISE) egy saját, e_gyanus_pontszam nevű kivételt!
-- A kivételkezelő ágban kapd el, és írd ki: "Túl kerek ez a pontszám, valami gyanús!"
DECLARE
    v_xp edzok.tapasztalat_pont%TYPE;
    e_gyanus_pontszam EXCEPTION;
BEGIN
    SELECT tapasztalat_pont INTO v_xp
    FROM edzok
    WHERE id = 1;

    IF v_xp = 2000 THEN
        RAISE e_gyanus_pontszam;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Pontszám: ' || v_xp);
EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
END;
/

-- 6. feladat
-- Készíts egy kurzort, amely lekérdezi a 'Normál' típusú Pokémonok alap HP-ját (alap_hp) a táblából.
-- Használd a FOR UPDATE záradékot a kurzor deklarációjánál! Iterálj végig a sorokon,
-- és minden érintett Pokémon HP-ját növeld meg 10-zel egy UPDATE utasítás segítségével, amely a WHERE CURRENT OF szerkezetet használja!
-- A blokk végén véglegesítsd a tranzakciót (COMMIT), és írasd ki, hogy "A Normál típusok buffot kaptak!"
DECLARE
    CURSOR c_normal_pokemonok IS
        SELECT alap_hp
        FROM pokemonok
        WHERE tipus = 'Normál'
        FOR UPDATE;
BEGIN
    FOR r IN c_normal_pokemonok LOOP
        UPDATE pokemonok
        SET alap_hp = r.alap_hp + 10
        WHERE CURRENT OF c_normal_pokemonok;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/


-- I. Tárolt Függvények (Functions)
-- 1. feladat
-- Készíts egy fn_edzo_xp nevű tárolt függvényt, amely paraméterként vár egy edző azonosítót (p_edzo_id),
-- és visszatérési értékként (RETURN NUMBER) megadja az adott edző tapasztalati pontját!
-- (Kezeld le a NO_DATA_FOUND kivételt: ha nincs ilyen edző, térjen vissza 0-val!)
-- Írj egy teszt lekérdezést is (pl. SELECT fn_edzo_xp(1) FROM DUAL;)!
CREATE OR REPLACE FUNCTION fn_edzo_xp (
    p_edzo_id edzok.id%TYPE
) RETURN NUMBER IS
    v_xp edzok.tapasztalat_pont%TYPE;
BEGIN
    SELECT tapasztalat_pont INTO v_xp
    FROM edzok
    WHERE id = p_edzo_id;

    RETURN v_xp;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

SELECT fn_edzo_xp(1) FROM DUAL;

SELECT fn_edzo_xp(999) FROM DUAL;


-- 2. feladat
-- Írj egy fn_pokemon_szam nevű függvényt, amely egy edző azonosítóját kapja meg, és összeszámolja a befogasok táblából,
-- hogy az illetőnek hány Pokémonja van!
-- Próbáld ki úgy, hogy egy lekérdezésben listázod az összes edző nevét, mellé téve a függvényhívás eredményét!
CREATE OR REPLACE FUNCTION fn_pokemon_szam (
    p_edzo_id edzok.id%TYPE
) RETURN NUMBER IS
    v_db NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_db
    FROM befogasok
    WHERE edzo_id = p_edzo_id;

    RETURN v_db;
END;
/

SELECT nev, fn_pokemon_szam(id) FROM edzok;


-- 3. feladat
-- Készíts egy sp_uj_pokemon nevű tárolt eljárást, amely paraméterként várja egy új Pokémon adatait (p_id, p_nev, p_tipus, p_hp)!
-- Az eljárás szúrja be ezeket az adatokat a pokemonok táblába, és rögtön véglegesítse is (COMMIT).
-- Hívd meg az eljárást, és hozz létre egy 'Mewtwo' nevű Pokémont (id: 150, Pszicho, HP: 106)!
CREATE OR REPLACE PROCEDURE sp_uj_pokemon (
    p_id IN pokemonok.id%TYPE,
    p_nev IN pokemonok.nev%TYPE,
    p_tipus IN pokemonok.tipus%TYPE,
    p_hp IN pokemonok.alap_hp%TYPE
) IS
BEGIN
    INSERT INTO pokemonok (id, nev, tipus, alap_hp)
    VALUES (p_id, p_nev, p_tipus, p_hp);

    COMMIT;
END;
/

BEGIN
    sp_uj_pokemon(150, 'Mewtwo', 'Pszicho', 106);
END;
/


-- 4. feladat
-- Írj egy eljárást sp_szintlepes néven! Az eljárás paraméterként egy befogás azonosítóját (p_befogas_id) kapja.
-- Növelje meg az adott befogás szintjét 1-gyel! Használd az implicit kurzor SQL%ROWCOUNT attribútumát: ha a módosított sorok száma 0,
-- írja ki a konzolra, hogy "Hiba: Nem létezik ilyen befogás!", egyébként véglegesítse az adatokat és írja ki: "Sikeres szintlépés!"
CREATE OR REPLACE PROCEDURE sp_szintlepes (
    p_befogas_id IN befogasok.id%TYPE
) IS
BEGIN
    UPDATE befogasok
    SET szint = szint + 1
    WHERE id = p_befogas_id;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Hiba: Nem létezik ilyen befogás!');
    ELSE
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');
    END IF;
END;
/

BEGIN
    sp_szintlepes(1);
    sp_szintlepes(999);
END;
/


-- 5. feladat
-- Készíts egy sp_edzo_statisztika nevű eljárást, amely bemutatja az OUT paraméterek működését!
-- Bemeneti (IN) paraméterként kapjon egy p_edzo_id-t.
-- Kimeneti (OUT) paraméterként adjon vissza két értéket: az edző nevét (p_nev) és a befogott Pokémonjainak számát (p_db).
-- Írj egy névtelen blokkot, ahol változókat deklarálsz, meghívod velük az eljárást, majd kiíratod a kapott értékeket!
CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
    p_edzo_id IN  edzok.id%TYPE,
    p_nev OUT edzok.nev%TYPE,
    p_db OUT NUMBER
) IS
BEGIN
    SELECT nev INTO p_nev
    FROM edzok
    WHERE id = p_edzo_id;

    SELECT COUNT(*) INTO p_db
    FROM befogasok
    WHERE edzo_id = p_edzo_id;
END;
/

DECLARE
    v_edzo_nev edzok.nev%TYPE;
    v_pokemon_db NUMBER;
BEGIN
    sp_edzo_statisztika(1, v_edzo_nev, v_pokemon_db);

    DBMS_OUTPUT.PUT_LINE(v_edzo_nev || ' befogott Pokémonjainak száma: ' || v_pokemon_db);
END;
/


-- I. Naplózás (AFTER Trigger)
-- 1. feladat
-- Hozz létre egy naplo nevű táblát! Oszlopai: id (automatikusan generált elsődleges kulcs), esemeny_tipus (szöveg, max 50),
-- leiras (szöveg, max 200), és datum (DATE típus, alapértelmezett értéke legyen a rendszer aktuális ideje: DEFAULT SYSDATE).
CREATE TABLE naplo (
    id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    esemeny_tipus VARCHAR2(50),
    leiras VARCHAR2(200),
    datum DATE DEFAULT SYSDATE
);


-- 2. feladat
-- Készíts egy trg_szint_naplozas nevű triggert!
-- A trigger fusson le a befogasok táblán történt minden egyes sor szintjének módosítása után (AFTER UPDATE OF szint ON befogasok FOR EACH ROW).
-- A trigger szúrjon be egy sort a naplo táblába 'SZINTLÉPÉS' esemény típussal, a leírásban pedig fűzze össze a befogás azonosítóját, a régi szintet és az új szintet!
CREATE OR REPLACE TRIGGER trg_szint_naplozas
AFTER UPDATE OF szint ON befogasok
FOR EACH ROW
BEGIN
    INSERT INTO naplo (esemeny_tipus, leiras)
    VALUES (
        'SZINTLÉPÉS',
        'Befogás ' || :NEW.id || ': ' || :OLD.szint || ' -> ' || :NEW.szint
    );
END;
/

BEGIN
    sp_szintlepes(1);
END;
/

SELECT * FROM naplo;


-- 3. feladat
-- Teszteld a triggert! Írj egy UPDATE utasítást, ami az 1-es azonosítójú befogás szintjét megnöveli 2-vel.
-- Véglegesítsd (COMMIT), majd kérdezd le a naplo tábla tartalmát, hogy látod-e az automatikusan létrejött bejegyzést!
UPDATE befogasok
SET szint = szint + 2
WHERE id = 1;

COMMIT;

SELECT * FROM naplo;


-- 4. feladat
-- Írj egy trg_xp_vedelem nevű triggert! Ez a trigger az edzok tábla tapasztalat_pont oszlopának frissítése előtt fusson le soronként
-- (BEFORE UPDATE OF tapasztalat_pont ON edzok FOR EACH ROW).
-- Vizsgálja meg az új XP értéket: ha az kisebb mint 0, dobjon egy saját hibaüzenetet és állítsa meg a tranzakciót!
-- (Használd a RAISE_APPLICATION_ERROR beépített eljárást -20001-es hibakóddal).
CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
    IF :NEW.tapasztalat_pont < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Hiba: A tapasztalati pont nem lehet negatív!');
    END IF;
END;
/


-- 5. feladat
-- Teszteld az adatvédelmet! Próbálj meg írni egy UPDATE utasítást, amely Ash Ketchum (id: 1) tapasztalati pontját beállítja -50-re.
-- Figyeld meg a konzolon megjelenő hibaüzenetet, és ellenőrizd egy SELECT-tel, hogy a módosítás valóban nem történt meg!
UPDATE edzok
SET tapasztalat_pont = -50
WHERE id = 1;

SELECT id, nev, tapasztalat_pont
FROM edzok
WHERE id = 1;
