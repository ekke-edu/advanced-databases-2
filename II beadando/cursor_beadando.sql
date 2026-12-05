--4

DECLARE
    v_pokemon_nev VARCHAR2(100);
BEGIN
    
    SELECT nev 
    INTO v_pokemon_nev 
    FROM pokemonok 
    WHERE tipus = 'Tűz';
    
    DBMS_OUTPUT.PUT_LINE('A Pokémon neve: ' || v_pokemon_nev);
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;
/

--5

DECLARE
    -- Kivetel
    e_gyanus_pontszam EXCEPTION;
    
    v_tapasztalati_pont NUMBER;
BEGIN
    -- ID -1 xp beolvasa
    SELECT tapasztalati_pont 
    INTO v_tapasztalati_pont 
    FROM edzok 
    WHERE id = 1;
    
    -- Gyanus
    IF v_tapasztalati_pont = 1500 THEN
        RAISE e_gyanus_pontszam;
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('A tapasztalati pont rendben van: ' || v_tapasztalati_pont);
EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nincs ilyen azonosítójú edző.');
END;
/

--6

DECLARE
    -- Kurzor 
    CURSOR c_normal_pokemon IS
        SELECT alap_hp 
        FROM pokemonok 
        WHERE tipus = 'Normál'
        FOR UPDATE;
BEGIN
    
    FOR r_pokemon IN c_normal_pokemon LOOP
        -- HP növelése 10-zel
        UPDATE pokemonok 
        SET alap_hp = alap_hp + 10 
        WHERE CURRENT OF c_normal_pokemon;
    END LOOP;
    
    
    COMMIT;
    
    
    DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/