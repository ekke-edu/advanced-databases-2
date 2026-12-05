--4

CREATE OR REPLACE PROCEDURE sp_szintlepes (p_befogas_id IN NUMBER) AS
BEGIN
    -- A szint növelés
    UPDATE befogasok 
    SET szint = szint + 1 
    WHERE id = p_befogas_id;
    
    -- Kurzor SQL%ROWCOUNT attribútumának vizsgálata
    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Hiba: Nem létezik ilyen befogás!');
    ELSE
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');
    END IF;
END;
/

--5

-- Eljárás
CREATE OR REPLACE PROCEDURE sp_edzo_statisztika (
    p_edzo_id IN NUMBER,
    p_nev     OUT VARCHAR2,
    p_db      OUT NUMBER
) AS
BEGIN
   
    SELECT e.nev, COUNT(b.pokemon_id)
    INTO p_nev, p_db
    FROM edzok e
    LEFT JOIN befogasok b ON e.id = b.edzo_id
    WHERE e.id = p_edzo_id
    GROUP BY e.nev;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_nev := 'Ismeretlen edző';
        p_db := 0;
END;
/


DECLARE
    v_edzo_nev VARCHAR2(100);
    v_pokemon_db NUMBER;
    v_keresett_id NUMBER := 1; -- Példaként az 1-es azonosítójú edző
BEGIN
    -- Eljárás meghívása (a kimeneti változókat átadjuk OUT paraméterként)
    sp_edzo_statisztika(
        p_edzo_id => v_keresett_id,
        p_nev     => v_edzo_nev,
        p_db      => v_pokemon_db
    );
    
    -- Kiiratas
    DBMS_OUTPUT.PUT_LINE('Edző neve: ' || v_edzo_nev);
    DBMS_OUTPUT.PUT_LINE('Befogott Pokémonok száma: ' || v_pokemon_db);
END;
/