:- encoding(utf8).

% Proyecto 2 - Mundo Chiquito
% Autora: Nazareth Colmenarez (20-10017)
% Modulo de validacion de mazos.

% Cartas que pertenecen al catalogo.
en_catalogo(N) :-
    mostro(N, _, _, _).

en_catalogo(N) :-
    conjuro(N).

% Atributos permitidos para un mostro.
atributo_valido(A) :-
    member(A, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

% El nombre aparece mas de una vez en el catalogo.
error_mazo(duplicada(N)) :-
    setof(Nombre, en_catalogo(Nombre), Nombres),
    member(N, Nombres),
    aggregate_all(count, en_catalogo(N), Cantidad),
    Cantidad > 1.

% El nivel debe ser un entero entre 1 y 12.
error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    \+ (integer(V), V >= 1, V =< 12).

% El poder debe ser no negativo y multiplo de 50.
error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    \+ (integer(V), V >= 0, V mod 50 =:= 0).

% El atributo debe pertenecer a la lista permitida.
error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ atributo_valido(V).

% La cantidad de copias debe estar entre 1 y 3.
error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    \+ (integer(K), K >= 1, K =< 3).

% Una carta no debe tener varios registros en el mazo.
error_mazo(repetida_en_mazo(N)) :-
    setof(Nombre, K^en_mazo(Nombre, K), Nombres),
    member(N, Nombres),
    aggregate_all(count, en_mazo(N, _), Cantidad),
    Cantidad > 1.

% Toda carta del mazo o de la mano debe existir en el catalogo.
error_mazo(desconocida(N)) :-
    (en_mazo(N, _) ; en_mano(N)),
    \+ en_catalogo(N).

% La mano no puede contener conjuros.
error_mazo(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

% Obtiene todos los errores del mazo, ordenados y sin duplicados.
errores_mazo(Es) :-
    findall(E, error_mazo(E), Es0),
    sort(Es0, Es).

% Un mazo es valido cuando su lista de errores esta vacia.
mazo_valido :-
    errores_mazo([]).
