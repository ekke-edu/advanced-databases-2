--INSERT INTO pokemonok (pokedex_szam, nev, tipus, alap_hp)
--VALUES (37, 'Vulpix', 'Tűz', 38);

--COMMIT;



SET SERVEROUTPUT ON;

DECLARE
    nev_v VARCHAR2(100);
BEGIN
    SELECT nev INTO nev_v
    FROM pokemonok
    WHERE tipus = 'Tűz';
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;
/

-- 5. feladat

DECLARE
    pont NUMBER;
    e_gyanus_pontszam EXCEPTION;
BEGIN
    SELECT tapasztalat_pont INTO pont
    FROM edzok
    WHERE edzo_id = 1;

    IF pont = 1500 THEN
        RAISE e_gyanus_pontszam;
    END IF;
EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
END;
/

-- 6. feladat

DECLARE
    CURSOR c_pokemonok IS
        SELECT alap_hp
        FROM pokemonok
        WHERE tipus = 'Normál'
        FOR UPDATE;
BEGIN
    FOR p IN c_pokemonok LOOP
        UPDATE pokemonok
        SET alap_hp = alap_hp + 10
        WHERE CURRENT OF c_pokemonok;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/

--SELECT * FROM pokemonok WHERE tipus = 'Normál';