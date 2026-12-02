---------------------------------- innentől HF --

-- 4. Próbálj meg beolvasni egy változóba olyan Pokémon nevet, aminek a típusa 'Tűz'. (Mivel a korábbi feladatokban több Tűz típusút is beszúrtunk, ez hibát fog dobni). Kapd el a TOO_MANY_ROWS kivételt, és írd ki: "Egyszerre több sor is érkezett, használj kurzort!"
-- HF 
-- ha csak egy tűz van, csináljunk többet, hogy hibát dobjon!
-- declare lekérdezés, select into változóba mentés, EXCEPTION

DECLARE
    v_nev pokemonok.nev%TYPE;
BEGIN
    SELECT nev
    INTO v_nev
    FROM pokemonok
    WHERE tipus = 'Tűz';

    DBMS_OUTPUT.PUT_LINE('Név: ' || v_nev);

EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;
/

-- 5. Hozz létre egy saját, egyéni kivételt! Olvasd be az 1-es azonosítójú edző tapasztalati pontját. Ha ez az érték pontosan 1500, akkor válts ki (RAISE) egy saját, e_gyanus_pontszam nevű kivételt! A kivételkezelő ágban kapd el, és írd ki: "Túl kerek ez a pontszám, valami gyanús!"
-- HF
-- váltsuk ki a hibát! ha nincs 1500, akkor kérdezzük le a 7-est
-- edző pontja elmentés select into, vizsgálat, jó/nem jó exception. a gyanús pontszámot el kell rakni és kiíratni

DECLARE
    v_pontszam edzok.tapasztalat_pont%TYPE;
    e_gyanus_pontszam EXCEPTION; -- saját kivétel deklarálása
BEGIN
    SELECT tapasztalat_pont
    INTO v_pontszam
    FROM edzok
    WHERE edzo_id = 1; -- a teszteléshez átírható 7-re, ha neki van 1500 pontja

    IF v_pontszam = 1500 THEN
        RAISE e_gyanus_pontszam; -- kiváltjuk a saját kivételünket
    END IF;

    -- ez a kiíratás csak akkor fut le, ha nem váltottunk ki kivételt
    DBMS_OUTPUT.PUT_LINE('Tapasztalati pont: ' || v_pontszam);

EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
        DBMS_OUTPUT.PUT_LINE('A gyanús pontszám: ' || v_pontszam);
END;
/

--------------------------------------------
-- III. Adatmódosítás kurzorral (FOR UPDATE)
--------------------------------------------

-- 6. Készíts egy kurzort, amely lekérdezi a 'Normál' típusú Pokémonok alap HP-ját (alap_hp) a táblából. Használd a FOR UPDATE záradékot a kurzor deklarációjánál! Iterálj végig a sorokon, és minden érintett Pokémon HP-ját növeld meg 10-zel egy UPDATE utasítás segítségével, amely a WHERE CURRENT OF szerkezetet használja! A blokk végén véglegesítsd a tranzakciót (COMMIT), és írasd ki, hogy "A Normál típusok buffot kaptak!"


DECLARE
    CURSOR c_pokemonok IS
        SELECT alap_hp
        FROM pokemonok
        WHERE tipus = 'Normál'
        FOR UPDATE; -- zároljuk a módosítandó sorokat
BEGIN
    FOR r_pokemon IN c_pokemonok LOOP
        UPDATE pokemonok
        SET alap_hp = r_pokemon.alap_hp + 10
        WHERE CURRENT OF c_pokemonok; -- a kurzor aktuális sorát módosítjuk
    END LOOP;

    COMMIT; -- a ciklus után véglegesítjük az összes módosítást

    DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/
