%tercera persona en plural
personaje('Elara',5,100).
personaje('Kael',3,80).
personaje('Rin',7,120).

mision(m1,'Bosque de Sombras',2,50).
mision(m2,'Cueva del Dragon',5,120).
mision(m3,'Torre Arcana',7,200).

inventario('Elara',[espada,escudo,pocion]).
inventario('Kael',[arco,flechas]).
inventario('Rin',[varita,grimorio,pocion,amuleto]).

requiere(m2,escudo).
requiere(m2,pocion).
requiere(m3,pocion).
requiere(m3,pocion).

%-------REGLAS ARITMETICAS Y RECURSIVAS-------

%1. Verficacion de nivel (operdaor relaciona >=)
puede_aceptar(Personaje, Id_Mision):-
    personaje(Personaje, Nivel, _),
    mision(Id_Mision, _, Dificultad, _),
    Nivel >= Dificultad.

%Para dos personas
pueden_aceptar(P1,P2,ID_Mision):-
    personaje(P1,N1,_),
    personaje(P2,N2,_),
    P1 \== P2,
    mision(ID_Mision,_,Dificultad,_),
    N1 >= Dificultad,
    N2 >= Dificultad.


%2 Calculo recursivo de XP acumulada (Patron factorial de 2.1)
%Caso base: 0 misines = 0 XP
xp_acumulada(0,0).
%Paso recursivo: XP(N) = XP(N-1) + (30*N)
xp_acumulada(N, Total):- 
    N > 0,
    N1 is N - 1,         %Instanciacion obligatoria antes de recursion
    xp_acumulada(N1, Prev),
    Total is Prev + (30 * N).   % Precedencia: * antes +

%3 Verificacion de inventario con member/2
tiene_requerido(Personaje, Objeto):-
    inventario(Personaje,Lista),
    member(Objeto, Lista).       %Funcion built in (2.3)


mismo_nivel(P1,P2):-
    personaje(P1,N,_),
    personaje(P2,N,_),
    P1 \== P2.

es_balanceado(Personaje):-
    personaje(Peronaje,_,Vida),
    Vida =:= 100.


%--PROCESAMIENTO DE LISTAS Y NLP --

%1. Funcionar inventarios de dos personajes usando append/3 (2.3)
fusionar_equipo(P1,P2,EquipoFusionado):- 
    inventario(P1,L1),
    inventario(P2,L2),
    append(L1,L2,EquipoFusionado).

%2. Base de conjugacion (Adaptacion directa de conjugar_verbos/5 en 2.3)

tiempo(presente). tiempo(pasado). tiempo(futuro).
persona(primera). persona(segunda). persona(tercera).
numero(singular). numero(plural).

ser(presente,tercera,singular,"es").
ser(pasado,tercera,singular,"fue").
ser(futuro,tercera,singular,"sera").

ser(presente,primera,singular,"soy").
ser(presente,primera,plural,"somos").

ser(presente,tercera,plural,"son").

%3 Regla de inferencia con estructura condicional (2.3)

conjugar_accion(Verbo, Tiempo, Persona, Numero, Conjugacion):-
    tiempo(Tiempo),
    persona(Persona),
    numero(Numero),
    (
        Verbo = "ser"
        ->
        ser(Tiempo,Persona,Numero,Conjugacion)
        ;
        Conjugacion = Verbo
    ). %Si no es "ser", devuelve el infinitivo

%4. Generacion de reporte narrativo 
generar_reporte(Personaje,MisionID,Mensaje):-
    puede_aceptar(Personaje,MisionID),
    mision(MisionID,Nombre,_,XP),
    conjugar_accion("ser",presente,tercera,singular,FormaVerbal),

    atomic_list_concat(
        [Personaje,FormaVerbal,
        'capaz de completar',
        Nombre,'por',XP,'XP'],
        ' ',
        Mensaje
    ).


generar_reporte_grupo(P1,P2,MisionID,Mensaje):-
    pueden_aceptar(P1,P2,MisionID),

    mision(MisionID,Nombre,_,XP),

    conjugar_accion(
        "ser",
        presente,
        tercera,
        plural,
        FormaVerbal
    ),

    atomic_list_concat(
        [P1,'y',P2,
        FormaVerbal,
        'capaces de completar',
        Nombre,
        'por',
        XP,
        'XP'],
        ' ',
        Mensaje
    ).


