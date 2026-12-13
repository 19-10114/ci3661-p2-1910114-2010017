:- encoding(utf8).
% Módulo 3: Carga y guardado de archivos de mazo en formato Prolog (UTF-8).
% Autor: Stefano Casale (19-10114)

% cargar_mazo(+Archivo)
% Borra el catálogo, el mazo y la mano actuales y carga los hechos desde Archivo.
cargar_mazo(Archivo) :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, Stream, [encoding(utf8)]),
        leer_terminos(Stream),
        close(Stream)
    ).

leer_terminos(Stream) :-
    read(Stream, T),
    procesar_termino(T, Stream).

procesar_termino(end_of_file, _) :-
    !. % Corte verde: detiene la lectura al alcanzar el fin de archivo (mutuamente excluyente con T \== end_of_file).
procesar_termino(T, Stream) :-
    T \== end_of_file,
    hecho_mazo_valido(T),
    assertz(T),
    leer_terminos(Stream).

hecho_mazo_valido(mostro(_, _, _, _)).
hecho_mazo_valido(conjuro(_)).
hecho_mazo_valido(en_mazo(_, _)).
hecho_mazo_valido(en_mano(_)).

% guardar_mazo(+Archivo)
% Escribe el catálogo, el mazo y la mano actuales en Archivo como hechos Prolog,
% usando ~q para preservar átomos con acentos o caracteres especiales.
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Stream, [encoding(utf8)]),
        escribir_mazo(Stream),
        close(Stream)
    ).

escribir_mazo(Stream) :-
    forall(mostro(N, Niv, Atr, Pod),
           format(Stream, '~q.~n', [mostro(N, Niv, Atr, Pod)])),
    forall(conjuro(N),
           format(Stream, '~q.~n', [conjuro(N)])),
    forall(en_mazo(N, K),
           format(Stream, '~q.~n', [en_mazo(N, K)])),
    forall(en_mano(N),
           format(Stream, '~q.~n', [en_mano(N)])).
