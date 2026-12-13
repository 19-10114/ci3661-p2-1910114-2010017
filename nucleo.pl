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

mismo_num(X, Y, 1) :- X =:= Y.
mismo_num(X, Y, 0) :- X =\= Y.

mismo_atomo(X, Y, 1) :- X == Y.
mismo_atomo(X, Y, 0) :- X \== Y.
