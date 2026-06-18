% =============================================================================
% LandGuard Neuro-Symbolic AI — Requêtes ProbLog (queries.pl)
% Évaluation de la distribution de probabilité des fraudes complexes
% =============================================================================

% Inclure les règles probabilistes
:- consult('probabilistic_rules.pl').

% =============================================================================
% REQUÊTES PAR CATÉGORIE
% =============================================================================

% --- Catégorie D : Prête-noms ---
query(prete_nom(abdou, sara)).
query(prete_nom(amandine, olivier)).
query(prete_nom_adresse(abdou, sara)).
query(prete_nom_confirme(abdou, sara)).

% --- Catégorie B : Spéculation ---
query(speculateur(marie)).
query(speculateur(laurent)).

% --- Catégorie A : Accaparement ---
query(accapareur_urbain(abdou)).

% --- Catégorie C : Conflits d'intérêts ---
query(conflit_interet_prob(marie)).
query(conflit_indirect(nicolas, amandine)).

% --- Catégorie D : Réseaux ---
query(reseau_circulaire_prob(abdou, sara, olivier)).

% --- Synthèse : Fraude composite ---
query(fraude_composite_prob(abdou)).
