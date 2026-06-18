% =============================================================================
% LandGuard Neuro-Symbolic AI — Règles Probabilistes (probabilistic_rules.pl)
% Raisonnement sous incertitude via ProbLog
% Probabilités a priori calibrées sur le domaine foncier
% =============================================================================

% =============================================================================
% FAITS DÉTERMINISTES (ABox — instances terrain)
% =============================================================================

% Acteurs
citoyen(abdou).
citoyen(sara).
citoyen(olivier).
agent_public(marie).
agent_public(laurent).
promoteur(amandine).
notaire(nicolas).

% Parcelles urbaines
parcelle_urbaine(p1). parcelle_urbaine(p2).
parcelle_urbaine(p3). parcelle_urbaine(p4).
parcelle_urbaine(p6). parcelle_urbaine(p7).
parcelle_rurale(p5).  parcelle_rurale(p8).

% Possessions
possede(abdou, p1). possede(abdou, p2).
possede(abdou, p3). possede(abdou, p4).
possede(sara,   p5).
possede(amandine, p6).
possede(olivier, p7).

% Dossiers et transactions
traite(marie,   dossier1).  beneficiaire(marie,   attribution).
traite(laurent, dossier2).  beneficiaire(laurent, revente).
traite(nicolas, dossier3).  beneficiaire(nicolas, attribution).

dossier_revente_rapide(dossier1).
dossier_revente_rapide(dossier2).
plus_value_anormale(dossier1).
plus_value_anormale(dossier2).

% Liens sociaux
lienFamilial(marie,   olivier).
lienProfessionnel(laurent, amandine).
lienProfessionnel(nicolas, amandine).

% Contacts partagés
partageTelephone(abdou, '0600000000').
partageTelephone(sara,  '0600000000').
partageTelephone(amandine, '0700000000').

partageAdresse(abdou,    '10 rue A').
partageAdresse(sara,     '10 rue A').
partageAdresse(amandine, '25 boulevard B').
partageAdresse(olivier,  '25 boulevard B').

partageIban(abdou, 'FR7630001').
partageIban(sara,  'FR7630001').

% Transactions circulaires
vendA(abdou,    sara).
vendA(sara,     olivier).
vendA(olivier,  abdou).

% =============================================================================
% PRÉDICATS DÉRIVÉS DÉTERMINISTES
% =============================================================================

% Revente rapide : acteur ayant traité un dossier marqué revente_rapide
revente_rapide(X) :- traite(X, D), dossier_revente_rapide(D).

% Plus-value anormale : acteur ayant traité un dossier avec plus-value
plus_value_anormale_personne(X) :- traite(X, D), plus_value_anormale(D).

% Accapareur urbain déclaré (fait synthèse)
accapareur_urbain_fact(abdou).

% Cycle de transactions
cycle_transactionnel(X, Y, Z) :-
    vendA(X, Y), vendA(Y, Z), vendA(Z, X).

% =============================================================================
% RÈGLES PROBABILISTES (poids calibrés sur le domaine foncier)
% =============================================================================

% --- Catégorie D : Prête-noms ---

% P = 0.80 : Prête-nom via téléphone partagé
0.80::prete_nom(X, Y) :-
    partageTelephone(X, T), partageTelephone(Y, T), X \= Y.

% P = 0.70 : Prête-nom via adresse partagée
0.70::prete_nom_adresse(X, Y) :-
    partageAdresse(X, A), partageAdresse(Y, A), X \= Y.

% P = 0.85 : Prête-nom confirmé (double indice : téléphone ET adresse)
0.85::prete_nom_confirme(X, Y) :-
    partageTelephone(X, T), partageTelephone(Y, T), X \= Y,
    partageAdresse(X, A), partageAdresse(Y, A), X \= Y.

% --- Catégorie B : Spéculation ---

% P = 0.70 : Spéculateur (revente rapide + plus-value)
0.70::speculateur(X) :-
    revente_rapide(X), plus_value_anormale_personne(X).

% --- Catégorie A : Accaparement ---

% P = 0.65 : Accapareur urbain (basé sur le fait synthèse)
0.65::accapareur_urbain(X) :- accapareur_urbain_fact(X).

% --- Catégorie C : Conflits d'intérêts ---

% P = 0.60 : Conflit d'intérêt direct (agent instructeur et bénéficiaire)
0.60::conflit_interet_prob(X) :-
    agent_public(X), traite(X, D), plus_value_anormale(D).

% P = 0.55 : Conflit d'intérêt indirect via notaire lié
0.55::conflit_indirect(X, Y) :-
    notaire(X), lienProfessionnel(X, Y),
    traite(X, _D), beneficiaire(Y, _).

% --- Catégorie D : Réseaux circulaires ---

% P = 0.75 : Réseau circulaire de blanchiment (cycle à 3 acteurs)
0.75::reseau_circulaire_prob(X, Y, Z) :-
    cycle_transactionnel(X, Y, Z).

% --- Synthèse : Fraude composite ---

% P = 0.90 : Fraude composite (accaparement + prête-nom confirmé)
0.90::fraude_composite_prob(X) :-
    accapareur_urbain_fact(X),
    partageTelephone(X, T), partageTelephone(Y, T), X \= Y,
    partageAdresse(X, A), partageAdresse(Z, A), X \= Z.

% =============================================================================
% REQUÊTES D'INFÉRENCE PROBABILISTE
% =============================================================================

query(prete_nom(abdou, sara)).
query(prete_nom(amandine, abdou)).
query(prete_nom_adresse(abdou, sara)).
query(prete_nom_adresse(amandine, olivier)).
query(prete_nom_confirme(abdou, sara)).
query(speculateur(marie)).
query(speculateur(laurent)).
query(accapareur_urbain(abdou)).
query(conflit_interet_prob(marie)).
query(conflit_interet_prob(laurent)).
query(conflit_indirect(nicolas, amandine)).
query(reseau_circulaire_prob(abdou, sara, olivier)).
query(fraude_composite_prob(abdou)).
