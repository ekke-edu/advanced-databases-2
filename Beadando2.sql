--kurzorok 4.feladat

declare
    v_nev pokemonok.nev%type;

begin
    select nev
    into v_nev
    from pokemonok
    where tipus = 'Tűz';

    dbms_output.put_line('A Pokémon neve: ' || v_nev);

exception
    when TOO_MANY_ROWS then
        dbms_output.put_line('Egyszerre több sor is érkezett, használj kurzort');
end;
/
--kurzorok 5.feladat

declare
    e_gyanus_pontszam exception;
    v_xp edzok.tapasztalat_pont%type;

begin
    select tapasztalat_pont
    into v_xp
    from edzok
    where id = 1;

    if v_xp = 15000 then
        raise e_gyanus_pontszam;
    end if;
exception
    when e_gyanus_pontszam then
        dbms_output.put_line('Túl kerek ez a pontszám, valami gyanús!');
end;
/

--kurzorok 6.feladat
declare    
    cursor pokemon_kurzor IS   
        select id,alap_hp
        from POKEMONOK
        where tipus = 'Normál'
        for update;
    
    begin
     for p in pokemon_kurzor loop

     update pokemonok
     set alap_hp = alap_hp +10
     where current of pokemon_kurzor;

     end loop;
     commit;
     DBMS_OUTPUT.PUT_LINE('A normál típusok buffot kaptak!');

     end;
     /

     --tárolt eljárások 4. feladat

     create or replace procedure sp_szintlepes (
        p_befogas_id in number
     )
     is
     begin
      update BEFOGASOK
        set szint = szint+1
        where id = p_befogas_id;

        if sql%rowcount = 0 then
        DBMS_OUTPUT.PUT_LINE('Nem létezik ilyen befogás!');
        else
        commit;
        DBMS_OUTPUT.PUT_LINE('Sikeres szintlépés!');
        end if;
        end;
        /

execute sp_szintlepes(2);

--tárolt eljárások 5.feladat

create or replace procedure sp_edzo_statisztika
(
    p_edzo_id in number,
    p_nev out varchar2,
    p_db out number
)
is 
begin
 select nev
 into p_nev
 from EDZOK
 where id = p_edzo_id;

 select count(*)
 into p_db
 from BEFOGASOK
 where edzo_id = p_edzo_id;

end;
/
--itt hívjuk meg
declare
    v_nev VARCHAR2(50);
    v_db NUMBER;
begin
    sp_edzo_statisztika(2, v_nev, v_db);

    DBMS_OUTPUT.PUT_LINE(v_nev);
    DBMS_OUTPUT.PUT_LINE(v_db);
end;
/

--utolsó 2 feladatot nem tudtam megcsinálni, mert valami mágikus módon megint nem jó a vpn,
--és nem akartam tesztelés nélkül beadni. 





    
  



    


   

 
