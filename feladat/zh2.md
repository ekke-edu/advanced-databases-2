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



