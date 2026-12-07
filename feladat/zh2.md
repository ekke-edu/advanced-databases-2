A megoldandó feladatok szövegét is bemásolom ide.

Próbálj meg beolvasni egy változóba olyan Pokémon nevet, aminek a típusa 'Tűz'. (Mivel a korábbi feladatokban több Tűz típusút is beszúrtunk, ez hibát fog dobni). Kapd el a TOO_MANY_ROWS kivételt, és írd ki: "Egyszerre több sor is érkezett, használj kurzort!"

DECLARE
v_pokemon_nev pokemonok.nev%TYPE;
BEGIN
SELECT nev
INTO v_pokemon_nev
FROM pokemonok
WHERE tipus = 'Tűz';
DBMS_OUTPUT.PUT_LINE(v_pokemon_nev);
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;



Hozz létre egy saját, egyéni kivételt! Olvasd be az 1-es azonosítójú edző tapasztalati pontját. Ha ez az érték pontosan 1500, akkor válts ki (RAISE) egy saját, e_gyanus_pontszam nevű kivételt! A kivételkezelő ágban kapd el, és írd ki: "Túl kerek ez a pontszám, valami gyanús!"

DECLARE
v_tapasztalat_pont edzok.tapasztalat_pont%TYPE;
e_gyanus_pontszam  EXCEPTION;
BEGIN
SELECT tapasztalat_pont
INTO v_tapasztalat_pont
FROM edzok
WHERE edzo_id = 1;
IF v_tapasztalat_pont = 1500 THEN
RAISE e_gyanus_pontszam;
END IF;
DBMS_OUTPUT.PUT_LINE(v_tapasztalat_pont);
EXCEPTION
WHEN e_gyanus_pontszam THEN
DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Nem található 1-es azonosítójú edző.');
END;


Készíts egy kurzort, amely lekérdezi a 'Normál' típusú Pokémonok alap HP-ját (alap_hp) a táblából. Használd a FOR UPDATE záradékot a kurzor deklarációjánál! Iterálj végig a sorokon, és minden érintett Pokémon HP-ját növeld meg 10-zel egy UPDATE utasítás segítségével, amely a WHERE CURRENT OF szerkezetet használja! A blokk végén véglegesítsd a tranzakciót (COMMIT), és írasd ki, hogy "A Normál típusok buffot kaptak!"


DECLARE
CURSOR c_normal_pokemonok IS
SELECT alap_hp
FROM pokemonok
WHERE tipus = 'Normál'
FOR UPDATE OF alap_hp;
BEGIN
FOR r_poke IN c_normal_pokemonok LOOP
UPDATE pokemonok
SET alap_hp = NVL(r_poke.alap_hp, 0) + 10
WHERE CURRENT OF c_normal_pokemonok;
END LOOP;
COMMIT;
DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;


Írj egy eljárást sp_szintlepes néven! Az eljárás paraméterként egy befogás azonosítóját (p_befogas_id) kapja. Növelje meg az adott befogás szintjét 1-gyel! Használd az implicit kurzor SQL%ROWCOUNT attribútumát: ha a módosított sorok száma 0, írja ki a konzolra, hogy "Hiba: Nem létezik ilyen befogás!", egyébként véglegesítse az adatokat és írja ki: "Sikeres szintlépés!"

CREATE OR REPLACE PROCEDURE sp_szintlepes (
p_befogas_id IN befogasok.befogas_id%TYPE
) AS
BEGIN
UPDATE befogasok
SET szint = NVL(szint, 0) + 1
WHERE befogas_id = p_befogas_id;
IF SQL%ROWCOUNT = 0 THEN
DBMS_OUTPUT.PUT_LINE('Hiba: Nem létezik ilyen befogás!');
ELSE
COMMIT;
DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');
END IF;
END sp_szintlepes;


Készíts egy sp_edzo_statisztika nevű eljárást, amely bemutatja az OUT paraméterek működését! Bemeneti (IN) paraméterként kapjon egy p_edzo_id-t. Kimeneti (OUT) paraméterként adjon vissza két értéket: az edző nevét (p_nev) és a befogott Pokémonjainak számát (p_db). Írj egy névtelen blokkot, ahol változókat deklarálsz, meghívod velük az eljárást, majd kiíratod a kapott értékeket!


CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
p_edzo_id IN  edzok.edzo_id%TYPE,
p_nev     OUT edzok.nev%TYPE,
p_db      OUT NUMBER
) IS
BEGIN
SELECT e.nev,
COUNT(b.befogas_id)
INTO p_nev,  p_db
FROM edzok e
LEFT JOIN befogasok b ON e.edzo_id = b.edzo_id
WHERE e.edzo_id = p_edzo_id
GROUP BY e.nev;

EXCEPTION
WHEN NO_DATA_FOUND THEN
p_nev := 'Ismeretlen edző';
p_db  := 0;
END sp_edzo_statisztika;


A teszt. 

DECLARE
    
v_id_1  edzok.edzo_id%TYPE := 1;
v_nev_1 edzok.nev%TYPE;
v_db_1  NUMBER;

    
v_id_2  edzok.edzo_id%TYPE := 2;
v_nev_2 edzok.nev%TYPE;
v_db_2  NUMBER;
BEGIN
    
sp_edzo_statisztika(v_id_1, v_nev_1, v_db_1);
DBMS_OUTPUT.PUT_LINE(v_nev_1 || ' befogott Pokémon db: ' || v_db_1);

sp_edzo_statisztika(v_id_2, v_nev_2, v_db_2);
DBMS_OUTPUT.PUT_LINE(v_nev_2 || ' befogott Pokémon db: ' || v_db_2);
END;



Írj egy trg_xp_vedelem nevű triggert! Ez a trigger az edzok tábla tapasztalat_pont oszlopának frissítése előtt fusson le soronként (BEFORE UPDATE OF tapasztalat_pont ON edzok FOR EACH ROW). Vizsgálja meg az új XP értéket: ha az kisebb mint 0, dobjon egy saját hibaüzenetet és állítsa meg a tranzakciót! (Használd a RAISE_APPLICATION_ERROR beépített eljárást -20001-es hibakóddal).

CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
 FOR EACH ROW
BEGIN
IF :NEW.tapasztalat_pont < 0 THEN
RAISE_APPLICATION_ERROR( -20001, 
         'Hiba: A tapasztalati pont (XP) nem lehet negatív! Megadott érték: ' || :NEW.tapasztalat_pont
);
END IF;
END trg_xp_vedelem;



Teszteld az adatvédelmet! Próbálj meg írni egy UPDATE utasítást, amely Ash Ketchum (id: 1) tapasztalati pontját beállítja -50-re. Figyeld meg a konzolon megjelenő hibaüzenetet, és ellenőrizd egy SELECT-tel, hogy a módosítás valóban nem történt meg!

UPDATE edzok 
SET tapasztalat_pont = -50 
where nev = 'Ash Ketchum';

