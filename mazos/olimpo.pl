% Mazo propio original para el Proyecto 2 (CI-3661, Sep-Dic 2026).
% Temática: Panteón Astral (produce al menos 8 ternas válidas).

% Catálogo
mostro(solis,   8,  luz,       2800).
mostro(selene,  7,  oscuridad, 2400).
mostro(ignis,   8,  fuego,     2600).
mostro(lumina,  4,  luz,       1500).
mostro(umbra,   7,  agua,      2100).
mostro(noctis,  3,  oscuridad, 1200).
mostro(ventus,  5,  viento,    2600).
mostro(terra,   4,  tierra,    1800).
mostro(aether,  9,  divino,    2800).
mostro(aqua,    7,  agua,      1500).
mostro(pyro,    5,  fuego,     2400).
mostro(kronos,  12, divino,    4000).

conjuro(mundo_chiquito).
conjuro(eclipse_astral).
conjuro(pacto_estelar).

% Mazo
en_mazo(ignis,   3).
en_mazo(lumina,  3).
en_mazo(umbra,   2).
en_mazo(noctis,  2).
en_mazo(ventus,  3).
en_mazo(terra,   3).
en_mazo(aether,  2).
en_mazo(aqua,    3).
en_mazo(pyro,    3).
en_mazo(kronos,  1).
en_mazo(mundo_chiquito, 3).
en_mazo(eclipse_astral, 2).
en_mazo(pacto_estelar,  2).

% Mano
en_mano(solis).
en_mano(selene).
