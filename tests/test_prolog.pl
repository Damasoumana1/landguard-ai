% =============================================================================
% LandGuard Neuro-Symbolic AI — Tests Prolog (test_prolog.pl)
% Suite complète : ≥ 15 tests couvrant les 4 catégories A/B/C/D
% Exécution : swipl -g "run_tests" -t halt -s tests/test_prolog.pl
% =============================================================================

:- consult('../prolog/facts.pl').
:- consult('../prolog/rules.pl').

:- begin_tests(prolog_rules).

% ─────────────────────────────────
% CATÉGORIE A — Accaparement
% ─────────────────────────────────

% A1 : abdou possède 4 parcelles urbaines → accapareur urbain
test(cat_a_accapareur_urbain, [nondet]) :-
    accapareur_urbain(abdou).

% A2 : sara possède 1 parcelle → PAS accapareur urbain
test(cat_a_non_accapareur, [fail]) :-
    accapareur_urbain(sara).

% A3 : abdou ≥ 3 parcelles → multipropriétaire
test(cat_a_multiproprietaire, [nondet]) :-
    multiproprietaire_urbain(abdou).

% A4 : abdou > 3 parcelles → violation CI-2
test(cat_a_violation_ci2, [nondet]) :-
    contrainte_max_parcelles(abdou).

% ─────────────────────────────────
% CATÉGORIE B — Spéculation
% ─────────────────────────────────

% B1 : marie traite dossier1 (revente rapide) → revente_rapide détectée
test(cat_b_revente_rapide_marie, [nondet]) :-
    revente_rapide(marie).

% B2 : laurent traite dossier2 (revente rapide) → revente_rapide détectée
test(cat_b_revente_rapide_laurent, [nondet]) :-
    revente_rapide(laurent).

% B3 : marie → plus-value anormale
test(cat_b_plus_value_marie, [nondet]) :-
    plus_value_anormale_personne(marie).

% B4 : marie = revente rapide + plus-value → spéculateur
test(cat_b_speculateur_marie, [nondet]) :-
    speculateur(marie).

% B5 : olivier n'a pas de dossier revente → PAS spéculateur
test(cat_b_non_speculateur_olivier, [fail]) :-
    speculateur(olivier).

% ─────────────────────────────────
% CATÉGORIE C — Conflits d'intérêts
% ─────────────────────────────────

% C1 : marie est agent_public, traite dossier1, bénéficiaire → conflit_interet
test(cat_c_conflit_interet_marie, [nondet]) :-
    conflit_interet(marie).

% C2 : marie = agent_public + bénéficiaire → auto_attribution
test(cat_c_auto_attribution_marie, [nondet]) :-
    auto_attribution(marie).

% C3 : marie a lienFamilial(marie, olivier) → conflit_familial
test(cat_c_conflit_familial_marie, [nondet]) :-
    conflit_familial(marie).

% C4 : notaire nicolas n'est pas agent_public → pas conflit_interet direct
test(cat_c_nicolas_pas_conflit, [fail]) :-
    conflit_interet(nicolas).

% ─────────────────────────────────
% CATÉGORIE D — Réseaux et prête-noms
% ─────────────────────────────────

% D1 : abdou et sara partagent le même téléphone → pretenom_suspect
test(cat_d_pretenom_telephone_abdou, [nondet]) :-
    pretenom_suspect(abdou).

% D2 : abdou et sara partagent la même adresse → pretenom_adresse
test(cat_d_pretenom_adresse_abdou, [nondet]) :-
    pretenom_adresse(abdou).

% D3 : abdou et sara partagent l'IBAN → pretenom_iban
test(cat_d_pretenom_iban_abdou, [nondet]) :-
    pretenom_iban(abdou).

% D4 : abdou→sara→olivier→abdou → reseau_circulaire
test(cat_d_reseau_circulaire, [nondet]) :-
    reseau_circulaire(abdou).

% D5 : abdou (accapareur + pretenom) → fraude_composite
test(cat_d_fraude_composite_abdou, [nondet]) :-
    fraude_composite(abdou).

% ─────────────────────────────────
% SYNTHÈSE — Suspects
% ─────────────────────────────────

% S1 : abdou est suspect
test(synth_suspect_abdou, [nondet]) :-
    suspect(abdou).

% S2 : marie est suspecte
test(synth_suspect_marie, [nondet]) :-
    suspect(marie).

% ─────────────────────────────────
% CONTRAINTES D'INTÉGRITÉ
% ─────────────────────────────────

% CI1 : le prédicat personne/1 couvre citoyen, agent_public, promoteur, notaire
test(util_personne_citoyen, [nondet]) :-
    personne(abdou).

test(util_personne_agent, [nondet]) :-
    personne(marie).

test(util_personne_promoteur, [nondet]) :-
    personne(amandine).

:- end_tests(prolog_rules).

:- initialization(run_tests, main).
