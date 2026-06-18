% =============================================================================
% LandGuard Neuro-Symbolic AI — Modèle DeepProbLog (deepproblog_model.pl)
% Fusion neuro-symbolique : prédictions PyTorch + contraintes logiques Prolog
% =============================================================================

% =============================================================================
% DÉCLARATION DU PRÉDICAT NEURONAL
% nn(NomModele, ListeFeatures, Label, ListeClasses)
% Le réseau PyTorch 'fraud_model' prend 6 features numériques en entrée
% et prédit une distribution sur 4 classes de comportement
% =============================================================================

nn(fraud_model,
   [NbParcelles, FreqRevente, RatioPlusValue, NbLiens, PartageTel, AgePremierAchat],
   Label,
   [standard, atypique, speculateur, fraudeur_probable]).

% =============================================================================
% ABox NUMÉRIQUE : features par acteur (extraites du dataset)
% features(Acteur, [nb_parcelles, freq_revente, ratio_pv, nb_liens, tel, age])
% =============================================================================

features(abdou,    [4, 0.20, 0.12, 3, 1, 52]).
features(sara,     [1, 0.00, 0.00, 1, 1, 45]).
features(olivier,  [1, 0.10, 0.05, 2, 1, 38]).
features(marie,    [0, 0.80, 0.45, 2, 0, 35]).
features(laurent,  [0, 0.90, 0.50, 3, 0, 31]).
features(amandine, [1, 0.30, 0.15, 3, 1, 48]).
features(nicolas,  [0, 0.10, 0.05, 2, 0, 50]).

% =============================================================================
% PRÉDICATS SYMBOLIQUES IMPORTÉS (résultats du moteur Prolog)
% Ces prédicats sont alimentés par inference_engine.pl lors de l'exécution
% =============================================================================

% accapareur_urbain(X)     — Cat. A : possession ≥ 4 parcelles urbaines
% speculateur(X)           — Cat. B : revente rapide + plus-value anormale
% conflit_interet(X)       — Cat. C : agent instructeur + bénéficiaire
% pretenom_suspect(X)      — Cat. D : téléphone partagé
% reseau_circulaire(X)     — Cat. D : cycle transactionnel

% Faits symboliques injectés depuis le moteur Prolog
accapareur_urbain(abdou).
pretenom_suspect(abdou).
pretenom_suspect(sara).
reseau_circulaire(abdou).

% =============================================================================
% RÈGLES HYBRIDES NEURO-SYMBOLIQUES
% Combinent la prédiction neuronale ET les contraintes logiques
% =============================================================================

% Règle HS1 — Suspect par le réseau de neurones uniquement
suspect_par_nn(A) :-
    features(A, F),
    nn(fraud_model, F, fraudeur_probable).

% Règle HS2 — Suspect atypique détecté par le réseau
atypique_detecte(A) :-
    features(A, F),
    nn(fraud_model, F, atypique).

% Règle HS3 — Fraude hybride confirmée
% Critère : NN prédit fraudeur_probable ET Prolog détecte accaparement
fraude_hybride(A) :-
    suspect_par_nn(A),
    accapareur_urbain(A).

% Règle HS4 — Fraude composite neuro-symbolique renforcée
% Critère : NN fraudeur + prête-nom + réseau circulaire
fraude_composite_ns(A) :-
    suspect_par_nn(A),
    pretenom_suspect(A),
    reseau_circulaire(A).

% Règle HS5 — Spéculateur confirmé neuro-symboliquement
speculateur_ns(A) :-
    features(A, F),
    nn(fraud_model, F, speculateur),
    (speculateur(A) ; conflit_interet(A)).

% Règle HS6 — Cas limite : atypique avec lien réseau
cas_limite(A) :-
    atypique_detecte(A),
    pretenom_suspect(A).

% =============================================================================
% REQUÊTES DEEPPROBLOG
% =============================================================================

query(suspect_par_nn(abdou)).
query(suspect_par_nn(marie)).
query(suspect_par_nn(laurent)).
query(fraude_hybride(abdou)).
query(fraude_composite_ns(abdou)).
query(speculateur_ns(marie)).
query(cas_limite(sara)).
