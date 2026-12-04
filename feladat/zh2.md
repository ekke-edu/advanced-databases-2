A megoldandó feladatok szövegét is bemásolom ide.

Próbálj meg beolvasni egy változóba olyan Pokémon nevet, aminek a típusa 'Tűz'. (Mivel a korábbi feladatokban több Tűz típusút is beszúrtunk, ez hibát fog dobni). Kapd el a TOO_MANY_ROWS kivételt, és írd ki: "Egyszerre több sor is érkezett, használj kurzort!"

CREATE OR REPLACE PROCEDURE tuz_pokemon_keres AS
v_pokemon_nev pokemonok.nev%TYPE;
BEGIN
SELECT nev
INTO v_pokemon_nev
FROM pokemonok
WHERE tipus = 'Tűz';
DBMS_OUTPUT.PUT_LINE('v_pokemon_nev);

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
