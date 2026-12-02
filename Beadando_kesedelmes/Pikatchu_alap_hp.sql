SET SERVEROUTPUT ON;

DECLARE
    v_nev POKEMONOK.NEV%TYPE;
    v_hp  POKEMONOK.ALAP_HP%TYPE;
BEGIN
    -- Kiválasztjuk a legkisebb alap HP-val rendelkező pokémont
    SELECT NEV, ALAP_HP
    INTO v_nev, v_hp
    FROM POKEMONOK
    ORDER BY ALAP_HP ASC
    FETCH FIRST 1 ROWS ONLY;

    -- Kiíratás az eredményablakba
    DBMS_OUTPUT.PUT_LINE('A legkisebb alap HP-val rendelkező pokémon: ' || v_nev || ' (Alap HP: ' || v_hp || ')');
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nem található pokémon a táblában.');
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Több találat is érkezett.');
END;