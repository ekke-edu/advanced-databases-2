
-- innentől HF---------

-- 4. Írj egy eljárást sp_szintlepes néven! Az eljárás paraméterként egy befogás azonosítóját (p_befogas_id) kapja. Növelje meg az adott befogás szintjét 1-gyel! Használd az implicit kurzor SQL%ROWCOUNT attribútumát: ha a módosított sorok száma 0, írja ki a konzolra, hogy "Hiba: Nem létezik ilyen befogás!", egyébként véglegesítse az adatokat és írja ki: "Sikeres szintlépés!"
-- exeption-nal oldjuk meg, nem sima if-fel

CREATE OR REPLACE PROCEDURE sp_szintlepes (
    p_befogas_id IN NUMBER
)
IS
    e_nincs_befogas EXCEPTION; -- saját kivétel
BEGIN
    UPDATE befogasok
    SET    szint = szint + 1
    WHERE  befogas_id = p_befogas_id;

    -- az UPDATE nem dob hibát, ha nem talál megfelelő sort,
    -- ezért ilyenkor mi váltjuk ki a saját kivételünket
    IF SQL%ROWCOUNT = 0 THEN
        RAISE e_nincs_befogas;
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');

EXCEPTION
    WHEN e_nincs_befogas THEN
        DBMS_OUTPUT.PUT_LINE('Hiba: Nem létezik ilyen befogás!');
END sp_szintlepes;
/

-- ellenőrzés
EXECUTE sp_szintlepes(1);




-- 5. Készíts egy sp_edzo_statisztika nevű eljárást, amely bemutatja az OUT paraméterek működését! Bemeneti (IN) paraméterként kapjon egy p_edzo_id-t. Kimeneti (OUT) paraméterként adjon vissza két értéket: az edző nevét (p_nev) és a befogott Pokémonjainak számát (p_db). 

CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
    p_edzo_id IN  NUMBER,
    p_nev    OUT edzok.nev%TYPE,
    p_db     OUT NUMBER
)
IS
BEGIN
    SELECT nev
    INTO   p_nev
    FROM   edzok
    WHERE  edzo_id = p_edzo_id;

    SELECT COUNT(*)
    INTO   p_db
    FROM   befogasok
    WHERE  edzo_id = p_edzo_id;
END sp_edzo_statisztika;
/

-- Írj egy névtelen blokkot, ahol változókat deklarálsz, meghívod velük az eljárást, majd kiíratod a kapott értékeket!

DECLARE
    v_nev edzok.nev%TYPE;
    v_db  NUMBER;
BEGIN
    -- az OUT paraméterek a változóinkba teszik az eredményeket
    sp_edzo_statisztika(1, v_nev, v_db); -- 1 helyére bármi mehet

    DBMS_OUTPUT.PUT_LINE('Edző neve: ' || v_nev);
    DBMS_OUTPUT.PUT_LINE('Befogott Pokémonok száma: ' || v_db);
END;
/