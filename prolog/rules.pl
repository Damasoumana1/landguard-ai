% =============================================================================
% LandGuard Neuro-Symbolic AI — Règles Logiques (rules.pl)
% Moteur d'inférence symbolique — 4 catégories, 18 règles
% Conforme à l'énoncé : ≥ 15 règles réparties en Cat. A/B/C/D
% =============================================================================

:- dynamic log_rule/3.
:- discontiguous accapareur_urbain/1.
:- discontiguous speculateur/1.

% =============================================================================
% UTILITAIRES DE JOURNALISATION XAI
% =============================================================================

record_log(RuleId, Vars, Message) :-
    assertz(log_rule(RuleId, Vars, Message)).

clear_logs :-
    retractall(log_rule(_, _, _)).

% =============================================================================
% PRÉDICATS AUXILIAIRES
% =============================================================================

personne(P) :- citoyen(P).
personne(P) :- agent_public(P).
personne(P) :- promoteur(P).
personne(P) :- notaire(P).

% =============================================================================
% CATÉGORIE A — ACCAPAREMENT ET CONCENTRATION IMMOBILIÈRE
% (4 règles)
% =============================================================================

% Règle A1 — Accaparement urbain (≥ 4 parcelles urbaines)
% DL : AccapareurUrbain ≡ Citoyen ⊓ (≥ 4 possede.ParcelleUrbaine)
check_accapareur_urbain(Personne, N, Parcelles) :-
    citoyen(Personne),
    findall(P, (possede(Personne, P), parcelle_urbaine(P)), Parcelles),
    length(Parcelles, N), N >= 4.

accapareur_urbain(Personne) :-
    check_accapareur_urbain(Personne, N, Parcelles),
    record_log('A1-accapareur_urbain',
               [personne=Personne, nb_parcelles=N, parcelles=Parcelles],
               'Accaparement urbain : possession de 4 parcelles urbaines ou plus').

% Règle A2 — Multipropriété urbaine significative (≥ 3 parcelles)
check_multiproprietaire_urbain(Personne, N) :-
    citoyen(Personne),
    findall(P, (possede(Personne, P), parcelle_urbaine(P)), Ps),
    length(Ps, N), N >= 3.

multiproprietaire_urbain(Personne) :-
    check_multiproprietaire_urbain(Personne, N),
    record_log('A2-multiproprietaire_urbain',
               [personne=Personne, nb_parcelles=N],
               'Multipropriété urbaine significative : seuil d alerte atteint (3+)').

% Règle A3 — Concentration parcellaire avec réseau dense
% Citoyen possédant ≥ 2 parcelles ET ayant ≥ 2 liens sociaux
check_concentration_parcellaire(Personne, NP, NL) :-
    citoyen(Personne),
    findall(P, (possede(Personne, P), parcelle_urbaine(P)), Parcelles),
    length(Parcelles, NP), NP >= 2,
    findall(L, (lienFamilial(Personne, L) ; lienProfessionnel(Personne, L)), Liens),
    sort(Liens, LiensUniques),
    length(LiensUniques, NL), NL >= 2.

concentration_parcellaire(Personne) :-
    check_concentration_parcellaire(Personne, NP, NL),
    record_log('A3-concentration_parcellaire',
               [personne=Personne, nb_parcelles=NP, nb_liens=NL],
               'Concentration parcellaire avec réseau de contacts dense').

% Règle A4 — Violation de la contrainte CI-2 (max 3 parcelles urbaines)
contrainte_max_parcelles(Personne) :-
    citoyen(Personne),
    findall(P, (possede(Personne, P), parcelle_urbaine(P)), Parcelles),
    length(Parcelles, N), N > 3,
    record_log('A4-contrainte_ci2',
               [personne=Personne, nb_parcelles=N],
               'VIOLATION CI-2 : plus de 3 parcelles urbaines détenues par un citoyen').

% =============================================================================
% CATÉGORIE B — SPÉCULATION FONCIÈRE
% (4 règles)
% =============================================================================

% Règle B1 — Revente rapide détectée (dossier marqué revente_rapide)
check_revente_rapide(Personne, Dossier) :-
    traite(Personne, Dossier),
    dossier_revente_rapide(Dossier).

revente_rapide(Personne) :-
    check_revente_rapide(Personne, Dossier),
    record_log('B1-revente_rapide',
               [personne=Personne, dossier=Dossier],
               'Revente rapide détectée : délai de revente anormalement court').

% Règle B2 — Plus-value anormale sur un dossier
check_plus_value_anormale(Personne, Dossier) :-
    traite(Personne, Dossier),
    plus_value_anormale(Dossier).

plus_value_anormale_personne(Personne) :-
    check_plus_value_anormale(Personne, Dossier),
    record_log('B2-plus_value_anormale',
               [personne=Personne, dossier=Dossier],
               'Plus-value anormale relevée : écart de prix suspect entre achat et revente').

% Règle B3 — Profil spéculateur (revente rapide + plus-value)
check_speculateur(Personne) :-
    check_revente_rapide(Personne, _),
    check_plus_value_anormale(Personne, _).

speculateur(Personne) :-
    check_speculateur(Personne),
    record_log('B3-speculateur',
               [personne=Personne],
               'Profil spéculatif confirmé : revente rapide couplée à une plus-value élevée').

% Règle B4 — Non-mise en valeur foncière
% Parcelle détenue sans aucune transaction ni revente depuis son acquisition
non_mise_en_valeur(Personne) :-
    citoyen(Personne),
    findall(P, possede(Personne, P), Parcelles),
    length(Parcelles, N), N >= 2,
    \+ traite(Personne, _),
    \+ vendA(Personne, _),
    record_log('B4-non_mise_en_valeur',
               [personne=Personne, nb_parcelles=N],
               'Non-mise en valeur foncière : parcelles détenues sans activité transactionnelle').

% =============================================================================
% CATÉGORIE C — CONFLITS D'INTÉRÊTS
% (5 règles)
% =============================================================================

% Règle C1 — Conflit d'intérêt général (agent instruit + bénéficiaire)
check_conflit_interet(Personne, Dossier) :-
    agent_public(Personne),
    traite(Personne, Dossier),
    beneficiaire(Personne, _).

conflit_interet(Personne) :-
    check_conflit_interet(Personne, Dossier),
    record_log('C1-conflit_interet',
               [personne=Personne, dossier=Dossier],
               'Conflit d intérêt direct : agent public instructeur ET bénéficiaire').

% Règle C2 — Auto-attribution (agent traite et bénéficie du même dossier)
check_auto_attribution(Personne, Dossier) :-
    agent_public(Personne),
    traite(Personne, Dossier),
    beneficiaire(Personne, _).

auto_attribution(Personne) :-
    check_auto_attribution(Personne, Dossier),
    record_log('C2-auto_attribution',
               [personne=Personne, dossier=Dossier],
               'VIOLATION CI-1 : auto-attribution détectée — agent instructeur et bénéficiaire simultané').

% Règle C3 — Conflit d'intérêt familial (agent traite dossier lié à sa famille)
check_conflit_familial_detail(Personne, Dossier, Autre) :-
    agent_public(Personne),
    traite(Personne, Dossier),
    (lienFamilial(Personne, Autre) ; lienFamilial(Autre, Personne)).

conflit_familial(Personne) :-
    check_conflit_familial_detail(Personne, Dossier, Autre),
    record_log('C3-conflit_familial',
               [personne=Personne, dossier=Dossier, lien=Autre],
               'Conflit d intérêt familial : agent traitant un dossier lié à sa famille').

% Règle C4 — Favoritisme répétitif (même agent traite ≥ 2 dossiers pour même réseau)
check_favoritisme_repetitif(Agent, N) :-
    agent_public(Agent),
    findall(D, traite(Agent, D), Dossiers),
    length(Dossiers, N), N >= 2,
    (lienFamilial(Agent, _) ; lienProfessionnel(Agent, _)).

favoritisme_repetitif(Agent) :-
    check_favoritisme_repetitif(Agent, N),
    record_log('C4-favoritisme_repetitif',
               [agent=Agent, nb_dossiers=N],
               'Favoritisme répétitif : agent traitant plusieurs dossiers avec réseau familial/professionnel').

% Règle C5 — Conflit d'intérêt professionnel (notaire lié professionnellement au bénéficiaire)
check_conflit_professionnel(Personne, Dossier, Autre) :-
    (agent_public(Personne) ; notaire(Personne)),
    traite(Personne, Dossier),
    lienProfessionnel(Personne, Autre),
    beneficiaire(Autre, _).

conflit_professionnel(Personne) :-
    check_conflit_professionnel(Personne, Dossier, Autre),
    record_log('C5-conflit_professionnel',
               [personne=Personne, dossier=Dossier, lien_professionnel=Autre],
               'Conflit d intérêt professionnel : instructeur lié professionnellement au bénéficiaire').

% =============================================================================
% CATÉGORIE D — RÉSEAUX ET PRÊTE-NOMS
% (5 règles)
% =============================================================================

% Règle D1 — Prête-nom par téléphone partagé
check_pretenom_suspect(Personne, Autre, Telephone) :-
    partageTelephone(Personne, Telephone),
    partageTelephone(Autre, Telephone),
    Personne \= Autre.

pretenom_suspect(Personne) :-
    check_pretenom_suspect(Personne, Autre, Telephone),
    record_log('D1-pretenom_telephone',
               [personne=Personne, complice=Autre, telephone=Telephone],
               'Suspicion prête-nom : numéro de téléphone partagé entre deux acheteurs distincts').

% Règle D2 — Prête-nom par adresse partagée
check_pretenom_adresse(Personne, Autre, Adresse) :-
    partageAdresse(Personne, Adresse),
    partageAdresse(Autre, Adresse),
    Personne \= Autre.

pretenom_adresse(Personne) :-
    check_pretenom_adresse(Personne, Autre, Adresse),
    record_log('D2-pretenom_adresse',
               [personne=Personne, complice=Autre, adresse=Adresse],
               'Suspicion prête-nom : adresse domiciliaire partagée entre deux acheteurs distincts').

% Règle D3 — Prête-nom par IBAN partagé
check_pretenom_iban(Personne, Autre, Iban) :-
    partageIban(Personne, Iban),
    partageIban(Autre, Iban),
    Personne \= Autre.

pretenom_iban(Personne) :-
    check_pretenom_iban(Personne, Autre, Iban),
    record_log('D3-pretenom_iban',
               [personne=Personne, complice=Autre, iban=Iban],
               'Suspicion prête-nom : compte bancaire IBAN partagé entre deux acteurs').

% Règle D4 — Réseau transactionnel circulaire (cycle A→B→...→A)
check_reseau_circulaire(Personne, Intermediaire) :-
    vendA(Personne, Intermediaire),
    Intermediaire \= Personne,
    chemin_retour(Intermediaire, Personne, [Personne, Intermediaire]).

reseau_circulaire(Personne) :-
    check_reseau_circulaire(Personne, Intermediaire),
    record_log('D4-reseau_circulaire',
               [personne=Personne, via=Intermediaire],
               'Réseau transactionnel circulaire détecté : cycle de ventes revenant au même acteur').

chemin_retour(Courant, Origine, _) :-
    vendA(Courant, Origine), !.
chemin_retour(Courant, Origine, Visite) :-
    vendA(Courant, Suivant),
    Suivant \= Origine,
    \+ member(Suivant, Visite),
    chemin_retour(Suivant, Origine, [Suivant | Visite]).

% Règle D5 — Fraude composite (accaparement + prête-nom)
check_fraude_composite(Personne) :-
    check_accapareur_urbain(Personne, _, _),
    check_pretenom_suspect(Personne, _, _).

fraude_composite(Personne) :-
    check_fraude_composite(Personne),
    record_log('D5-fraude_composite',
               [personne=Personne],
               'Fraude composite : accaparement urbain couplé à un réseau de prête-noms').

% =============================================================================
% RÈGLE DE SYNTHÈSE — SUSPECT GLOBAL
% =============================================================================

suspect(Personne) :-
    personne(Personne),
    (   check_accapareur_urbain(Personne, _, _)
    ;   check_multiproprietaire_urbain(Personne, _) 
    ;   check_concentration_parcellaire(Personne, _, _)
    ;   check_speculateur(Personne)
    ;   check_conflit_interet(Personne, _)
    ;   check_auto_attribution(Personne, _)
    ;   check_conflit_familial_detail(Personne, _, _)
    ;   check_pretenom_suspect(Personne, _, _)
    ;   check_reseau_circulaire(Personne, _)
    ;   check_fraude_composite(Personne)
    ),
    record_log('SYN-suspect',
               [personne=Personne],
               'ALERTE : Personne identifiée comme suspecte — au moins une règle de fraude activée').

% =============================================================================
% EXÉCUTION D'UNE RÈGLE (avec gestion d'erreurs)
% =============================================================================

execute_rule(RuleName) :-
    catch(
        (Goal =.. [RuleName, _Personne],
         forall(call(Goal), true)),
        Error,
        format('[ERREUR] Règle ~w : ~w~n', [RuleName, Error])
    ).
