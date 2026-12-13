:- encoding(utf8).

% Proyecto 2 - Mundo Chiquito
% Autora: Nazareth Colmenarez (20-10017)
% Modulo de consultas.

% Obtiene el valor de una caracteristica del mostro.
caracteristica(nivel, mostro(_, N, _, _), N).
caracteristica(atributo, mostro(_, _, A, _), A).
caracteristica(poder, mostro(_, _, _, P), P).

% Operadores que permiten comparar valores de cualquier tipo.
comparar(=, A, B) :-
    A = B.

comparar(\=, A, B) :-
    A \= B.

% Las comparaciones de orden requieren valores numericos.
comparar(Op, A, B) :-
    member(Op, [<, >, =<, >=]),
    number(A),
    number(B),
    call(Op, A, B).

% Negacion de una condicion.
cumple(no C, Mostro) :-
    \+ cumple(C, Mostro).

% Ambas condiciones deben cumplirse.
cumple(C1 y C2, Mostro) :-
    cumple(C1, Mostro),
    cumple(C2, Mostro).

% Al menos una de las condiciones debe cumplirse.
cumple(C1 o C2, Mostro) :-
    (cumple(C1, Mostro) ; cumple(C2, Mostro)).

% Evaluacion de una condicion simple.
cumple(Cond, Mostro) :-
    compound(Cond),
    Cond =.. [Op, Car, Valor],
    caracteristica(Car, Mostro, Real),
    comparar(Op, Real, Valor).

% Obtiene los nombres de los mostros que cumplen una condicion.
% La lista resultante queda ordenada y sin duplicados.
cartas(Cond, L) :-
    findall(N,
            (mostro(N, Niv, Atr, Pod),
             cumple(Cond, mostro(N, Niv, Atr, Pod))),
            L0),
    sort(L0, L).

% Tokenizacion y normalizacion de consultas en espanol.
% Convierte el texto a minusculas y separa las palabras.
tokenizar(Texto, Tokens) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Palabras),
    maplist(normalizar_token, Palabras, Tokens).

% Convierte cada palabra en un numero o un atomo.
normalizar_token(Palabra, Token) :-
    ( Palabra = "cuántas" ->
        Token = cuantas
    ; solo_digitos(Palabra) ->
        number_string(Token, Palabra)
    ; atom_string(Token, Palabra)
    ).

% Comprueba que la palabra contiene unicamente digitos.
solo_digitos(Palabra) :-
    string_chars(Palabra, Caracteres),
    Caracteres = [_|_],
    maplist(es_digito, Caracteres).

% Reconoce un digito decimal.
es_digito(C) :-
    char_type(C, digit).
