:- encoding(utf8).
% Módulo 1: Núcleo de jugadas de Mundo Chiquito.
% Autor: Stefano Casale (19-10114)

% compatibles(+A, +B) / compatibles(?A, ?B)
% Cierto si A y B son mostros distintos que comparten exactamente una
% característica (nivel, atributo o poder).
compatibles(A, B) :-
    mostro(A, NA, AA, PA),
    mostro(B, NB, AB, PB),
    A \== B,
    mismo_num(NA, NB, CN),
    mismo_atomo(AA, AB, CA),
    mismo_num(PA, PB, CP),
    1 =:= CN + CA + CP.

mismo_num(X, Y, 1) :-
    X =:= Y,
    !. % Corte verde: caso mutuamente excluyente con X =\= Y; evita choicepoints innecesarios.
mismo_num(X, Y, 0) :- X =\= Y.

mismo_atomo(X, Y, 1) :-
    X == Y,
    !. % Corte verde: caso mutuamente excluyente con X \== Y; evita choicepoints innecesarios.
mismo_atomo(X, Y, 0) :- X \== Y.

% terna(?M, ?P, ?B)
% Jugada válida de Mundo Chiquito: M está en la mano, P (puente) y B
% (buscado) están en el mazo, M es compatible con P y P con B.
% B puede coincidir con M solo si esa carta también tiene copias en el mazo.
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).

% mundo_chiquito/0
% Imprime todas las ternas válidas, una por línea, sin repetidos y en
% orden lexicográfico.
mundo_chiquito :-
    findall(M-P-B, terna(M, P, B), Ts0),
    sort(Ts0, Ts),
    forall(member(M-P-B, Ts), format('~w ~w ~w~n', [M, P, B])).

% puentes(+M, +B, -Ps)
% Ps es la lista ordenada y sin repetidos de los mostros del mazo que
% sirven de puente entre M y B (vacía si no hay).
puentes(M, B, Ps) :-
    findall(P, (en_mazo(P, _), compatibles(M, P), compatibles(P, B)), Ps0),
    sort(Ps0, Ps).
