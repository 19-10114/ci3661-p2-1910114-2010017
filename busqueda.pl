:- encoding(utf8).
% Módulo 2: Búsqueda en anchura (BFS) de cadenas mínimas entre mostros.
% Autor: Stefano Casale (19-10114)

% cadena_minima(+X, +Y, -Cadena)
% Encuentra el camino más corto de mostros del catálogo desde X hasta Y
% usando búsqueda en anchura (BFS). Falla si X o Y no existen o no hay camino.
cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    amplitud([[X]], Y, [X], Inv),
    reverse(Inv, Cadena).

amplitud([[Y | Resto] | _], Y, _, [Y | Resto]) :-
    !. % Corte rojo: el primer camino encontrado por BFS tiene longitud mínima; evita explorar caminos más largos en backtracking.
amplitud([[Actual | Resto] | Cola], Y, Vistos, Sol) :-
    findall(
        Sig,
        (compatibles(Actual, Sig), \+ member(Sig, Vistos)),
        Vecinos0
    ),
    sort(Vecinos0, Vecinos),
    maplist(anteponer_camino([Actual | Resto]), Vecinos, Hijos),
    append(Vistos, Vecinos, Vistos2),
    append(Cola, Hijos, Cola2),
    amplitud(Cola2, Y, Vistos2, Sol).

anteponer_camino(Camino, Sig, [Sig | Camino]).
