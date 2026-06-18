% Faits d'exemple LandGuard AI

:- discontiguous traite/2.
:- discontiguous beneficiaire/2.
:- discontiguous plus_value_anormale/1.
:- discontiguous dossier_revente_rapide/1.

% Acteurs
citoyen(abdou).
citoyen(sara).
citoyen(olivier).
agent_public(marie).
agent_public(laurent).
promoteur(amandine).
notaire(nicolas).
notaire(elodie).

% Parcelles
parcelle_urbaine(p1).
parcelle_urbaine(p2).
parcelle_urbaine(p3).
parcelle_urbaine(p4).
parcelle_urbaine(p6).
parcelle_urbaine(p7).
parcelle_rurale(p5).
parcelle_rurale(p8).

% Possessions
possede(abdou, p1).
possede(abdou, p2).
possede(abdou, p3).
possede(abdou, p4).
possede(sara, p5).
possede(amandine, p6).
possede(olivier, p7).
possede(laurent, p8).

% Dossiers et transactions
traite(marie, dossier1).
beneficiaire(marie, attribution).
dossier_revente_rapide(dossier1).
plus_value_anormale(dossier1).

traite(laurent, dossier2).
beneficiaire(laurent, revente).
dossier_revente_rapide(dossier2).
plus_value_anormale(dossier2).

traite(nicolas, dossier3).
beneficiaire(nicolas, attribution).

% Liens sociaux et indices de réseau
lienFamilial(marie, olivier).
lienProfessionnel(laurent, amandine).
partageTelephone(abdou, '0600000000').
partageTelephone(sara, '0600000000').
partageAdresse(abdou, '10 rue A').
partageAdresse(sara, '10 rue A').
partageAdresse(amandine, '25 boulevard B').
partageAdresse(olivier, '25 boulevard B').
partageIban(abdou, 'FR7630007000110009970004942').
partageIban(sara, 'FR7630007000110009970004942').

% Transactions circulaires
vendA(abdou, sara).
vendA(sara, olivier).
vendA(olivier, abdou).
