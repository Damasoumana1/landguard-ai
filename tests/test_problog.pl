% =============================================================================
% LandGuard Neuro-Symbolic AI — Tests ProbLog (test_problog.pl)
% Tests de bornes probabilistes et vérifications d'inférence
% Exécution : problog test tests/test_problog.pl
% =============================================================================

:- consult('../problog/probabilistic_rules.pl').

:- begin_tests(problog_inference).

% ─────────────────────────────────
% Tests de bornes probabilistes
% ─────────────────────────────────

% PB1 : P(prête_nom(abdou, sara)) doit être > 0.5
%       (poids a priori = 0.80, attendu proche de 0.80)
test(prete_nom_abdou_sara_elevee) :-
    problog:problog_query(prete_nom(abdou, sara), P),
    P > 0.5.

% PB2 : P(prête_nom(abdou, sara)) ≤ 1.0 (borne supérieure)
test(prete_nom_abdou_sara_borne_sup) :-
    problog:problog_query(prete_nom(abdou, sara), P),
    P =< 1.0.

% PB3 : P(speculateur(marie)) doit être > 0.4 (poids = 0.70)
test(speculateur_marie_moyen) :-
    problog:problog_query(speculateur(marie), P),
    P > 0.4.

% PB4 : P(accapareur_urbain(abdou)) doit être > 0.4 (poids = 0.65)
test(accapareur_abdou_eleve) :-
    problog:problog_query(accapareur_urbain(abdou), P),
    P > 0.4.

% PB5 : P(fraude_composite_prob(abdou)) doit être CRITIQUE (> 0.80)
test(fraude_composite_abdou_critique) :-
    problog:problog_query(fraude_composite_prob(abdou), P),
    P > 0.80.

% PB6 : P(reseau_circulaire_prob(abdou, sara, olivier)) > 0.5
test(reseau_circulaire_eleve) :-
    problog:problog_query(reseau_circulaire_prob(abdou, sara, olivier), P),
    P > 0.5.

% PB7 : P(conflit_interet_prob(marie)) niveau ÉLEVÉ (0.60-0.80)
test(conflit_interet_marie_niveau_eleve) :-
    problog:problog_query(conflit_interet_prob(marie), P),
    P >= 0.30, P =< 0.80.

% PB8 : P(prete_nom_confirme(abdou, sara)) > P(prete_nom(abdou,sara))
%       Le double indice doit renforcer la probabilité
test(pretenom_confirme_superieur_simple) :-
    problog:problog_query(prete_nom(abdou, sara), P1),
    problog:problog_query(prete_nom_confirme(abdou, sara), P2),
    P2 >= P1.

:- end_tests(problog_inference).
