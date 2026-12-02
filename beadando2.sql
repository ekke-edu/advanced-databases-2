/*
Varga Dávid Márk - EIGT8Y - 2. beadandó

Kurzorok, hibakezelés
4. feladat
*/
DECLARE
    v_nev pokemonok.nev%TYPE;
BEGIN
    SELECT nev
        INTO v_nev
        FROM pokemonok
        WHERE tipus = 'Tűz';

    DBMS_OUTPUT.PUT_LINE('Talált Pokémon: ' || v_nev);
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Egyszerre több sor is érkezett, használj kurzort!');
END;
/

--5. feladat

DECLARE
    v_xp edzok.tapasztalat_pont%TYPE;
    e_gyanus_pontszam EXCEPTION;
BEGIN
    SELECT tapasztalat_pont
        INTO v_xp
        FROM edzok
        WHERE id = 1;

    IF v_xp = 1500 THEN
        RAISE e_gyanus_pontszam;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Az edző tapasztalat pontja: ' || v_xp); 
EXCEPTION
    WHEN e_gyanus_pontszam THEN
        DBMS_OUTPUT.PUT_LINE('Túl kerek ez a pontszám, valami gyanús!');
END;
/

--6. feladat

DECLARE
    CURSOR c_normal_pkmn IS
        SELECT alap_hp
            FROM pokemonok
            WHERE tipus = 'Normál'
            FOR UPDATE OF alap_hp;
BEGIN
    FOR r_pkmn IN c_normal_pkmn LOOP
        UPDATE pokemonok
           SET alap_hp = alap_hp + 10
        WHERE CURRENT OF c_normal_pkmn;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('A Normál típusok buffot kaptak!');
END;
/

/*
Tárolt eljárások
4. feladat
*/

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
END sp_szintlepes;
/

SELECT * FROM befogasok WHERE id = 1;

BEGIN
    sp_szintlepes(1);
END;
/

--konzol: Sikeres szintlépés!

BEGIN
    sp_szintlepes(9999999);
END;
/
--konzol: Hiba: Nem létezik ilyen befogás!

--5. feladat

CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
    p_edzo_id IN edzok.id%TYPE,
    p_nev OUT edzok.nev%TYPE,
    p_db OUT NUMBER
) IS
BEGIN
    SELECT e.nev, COUNT(b.id)
        INTO p_nev, p_db
        FROM edzok e
        LEFT JOIN befogasok b ON e.id = b.edzo_id
        WHERE e.id = p_edzo_id
        GROUP BY e.nev;
    EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nem létezik ilyen edző!');
END sp_edzo_statisztika;
/

DECLARE
    v_nev edzok.nev%TYPE;
    v_db  NUMBER;
BEGIN
    sp_edzo_statisztika(1, v_nev, v_db);
    DBMS_OUTPUT.PUT_LINE('Edző: ' || v_nev || ', befogott Pokémonok: ' || v_db);
END;
/

/*
konzol:
Edző: Ash Ketchum, befogott Pokémonok: 1

hibánál:
Nem létezik ilyen edző!
Edző: , befogott Pokémonok:

*/


/*
Triggerek
4,5. feladat
*/

CREATE OR REPLACE TRIGGER trg_xp_vedelem
BEFORE UPDATE OF tapasztalat_pont ON edzok
FOR EACH ROW
BEGIN
    IF :NEW.tapasztalat_pont < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Hiba: Az xp nem lehet kisebb mint 0!');
    END IF;
END trg_xp_vedelem;
/

UPDATE edzok SET tapasztalat_pont = -50 WHERE id = 1;
/*
konzol:

Error starting at line : 1 in command -
UPDATE edzok SET tapasztalat_pont = -50 WHERE id = 1
Error report -
ORA-20001: Hiba: Az xp nem lehet kisebb mint 0!
ORA-06512: at "EIGT8Y.TRG_XP_VEDELEM", line 3
ORA-04088: error during execution of trigger 'EIGT8Y.TRG_XP_VEDELEM'
*/

SELECT id, nev, tapasztalat_pont FROM edzok WHERE id = 1;