% =============================================================================
% LandGuard Neuro-Symbolic AI — Base de Connaissances (knowledge_base.pl)
% Logique de Description : TBox traduite en prédicats Prolog
% Conforme à l'énoncé Master IA Symbolique, Probabiliste & Neuro-Symbolique
% =============================================================================

% -----------------------------------------------------------------------------
% SECTION 1 : TAXONOMIE DES CONCEPTS (TBox — Hiérarchie des classes)
% -----------------------------------------------------------------------------

% Concept racine : Acteur
sous_concept(citoyen, acteur).
sous_concept(agent_public, acteur).
sous_concept(promoteur, acteur).
sous_concept(notaire, acteur).

% Concept racine : Parcelle
sous_concept(parcelle_urbaine, parcelle).
sous_concept(parcelle_rurale, parcelle).

% Concept racine : Affectation
sous_concept(attribution, affectation).
sous_concept(revente, affectation).
sous_concept(heritage, affectation).

% Concept racine : Dossier
sous_concept(dossier_actif, dossier).
sous_concept(dossier_suspect, dossier).

% Concept racine : LienSocial
sous_concept(familial, lien_social).
sous_concept(professionnel, lien_social).
sous_concept(financier, lien_social).

% Prédicat auxiliaire : appartenance à un concept
est_un(X, C) :- sous_concept(X, C).
est_un(X, C) :- sous_concept(X, M), est_un(M, C).

% -----------------------------------------------------------------------------
% SECTION 2 : DÉCLARATION DES RÔLES (Relations binaires)
% -----------------------------------------------------------------------------
% possede(Acteur, Parcelle)
% traite(Acteur, Dossier)
% beneficiaire(Acteur, Affectation)
% lienFamilial(Acteur, Acteur)
% lienProfessionnel(Acteur, Acteur)
% vendA(Acteur, Acteur)
% partageTelephone(Acteur, Telephone)
% partageAdresse(Acteur, Adresse)
% partageIban(Acteur, IBAN)

% Domaine et portée des rôles (Domain/Range constraints)
% domain(possede, acteur).   range(possede, parcelle).
% domain(traite, agent_public). range(traite, dossier).
% domain(vendA, acteur).     range(vendA, acteur).

% -----------------------------------------------------------------------------
% SECTION 3 : AXIOMES DE LA TBOX (10 axiomes DL formalisés en Prolog)
% -----------------------------------------------------------------------------

% Axiome 1 — Accapareur urbain
% DL : AccapareurUrbain ≡ Citoyen ⊓ (≥ 4 possede.ParcelleUrbaine)
% Un citoyen qui possède 4 parcelles urbaines ou plus est classé AccapareurUrbain.
axiome_accapareur_urbain(X) :-
    citoyen(X),
    findall(P, (possede(X, P), parcelle_urbaine(P)), Ps),
    length(Ps, N), N >= 4.

% Axiome 2 — Multipropriétaire urbain significatif
% DL : MultiproprietaireUrbain ⊑ Citoyen ⊓ (≥ 3 possede.ParcelleUrbaine)
axiome_multiproprietaire_urbain(X) :-
    citoyen(X),
    findall(P, (possede(X, P), parcelle_urbaine(P)), Ps),
    length(Ps, N), N >= 3.

% Axiome 3 — Conflit d'intérêt structurel
% DL : ConflitInteret ⊑ AgentPublic ⊓ (∃ traite.Dossier) ⊓ (∃ beneficiaire.Affectation)
axiome_conflit_interet(X) :-
    agent_public(X),
    traite(X, _Dossier),
    beneficiaire(X, _Affectation).

% Axiome 4 — Prête-nom suspect (double indice)
% DL : PreteNomSuspect ⊑ Citoyen ⊓ (∃ partageTelephone.{tel}) ⊓ (∃ partageAdresse.{addr})
axiome_pretenom_suspect(X) :-
    citoyen(X),
    partageTelephone(X, Tel),
    partageTelephone(Y, Tel), X \= Y,
    partageAdresse(X, Adr),
    partageAdresse(Z, Adr), X \= Z.

% Axiome 5 — Réseau transactionnel circulaire
% DL : ReseauCirculaire ⊑ (∃ vendA.(∃ vendA⁻.Self))
% Existence d'un cycle de longueur ≥ 2 revenant au même acteur.
axiome_reseau_circulaire(X) :-
    vendA(X, Y), Y \= X,
    chemin_circulaire(Y, X, [X, Y]).

chemin_circulaire(Courant, Origine, _Visite) :-
    vendA(Courant, Origine).
chemin_circulaire(Courant, Origine, Visite) :-
    vendA(Courant, Suivant),
    Suivant \= Origine,
    \+ member(Suivant, Visite),
    chemin_circulaire(Suivant, Origine, [Suivant | Visite]).

% Axiome 6 — Promoteur fantôme (absence d'adresse stable)
% DL : PromoteurFantome ⊑ Promoteur ⊓ (¬ ∃ partageAdresse.AdresseValide)
axiome_promoteur_fantome(X) :-
    promoteur(X),
    \+ partageAdresse(X, _).

% Axiome 7 — Non-conflictualité agent/bénéficiaire
% DL : ⊤ ⊑ ¬(AgentPublic ⊓ (∃ traite.(∃ beneficiaire.Self)))
% Un agent public ne peut pas être bénéficiaire de ses propres dossiers traités.
axiome_non_conflictualite(X) :-
    agent_public(X),
    traite(X, Dossier),
    beneficiaire(X, _),
    format('[VIOLATION AX7] ~w traite dossier ~w et est bénéficiaire~n', [X, Dossier]).

% Axiome 8 — Disjonction Attribution ⊓ Héritage ⊑ ⊥
% Une affectation ne peut pas être à la fois une attribution ET un héritage.
axiome_disjonction_affectation :-
    \+ (attribution(X), heritage(X)).

% Axiome 9 — Acteur à haut risque
% DL : ActeurHautRisque ≡ (AccapareurUrbain ⊔ Speculateur) ⊔ PreteNomSuspect
axiome_acteur_haut_risque(X) :-
    (axiome_accapareur_urbain(X) ;
     axiome_speculateur_dl(X) ;
     axiome_pretenom_suspect(X)).

axiome_speculateur_dl(X) :-
    % Un acteur est spéculateur s'il possède un dossier de revente rapide avec plus-value
    (traite(X, D) ; (beneficiaire(X, D), revente(D))),
    dossier_revente_rapide(D),
    plus_value_anormale(D).

% Axiome 10 — Conflit d'intérêt familial indirect
% DL : ConflitInteretFamilial ⊑ (∃ lienFamilial.Acteur) ⊓ (∃ traite.Dossier)
% Un agent traitant un dossier lié à un membre de sa famille.
axiome_conflit_familial(X, Y) :-
    agent_public(X),
    (lienFamilial(X, Y) ; lienFamilial(Y, X)),
    traite(X, _Dossier).

% -----------------------------------------------------------------------------
% SECTION 4 : CONTRAINTES D'INTÉGRITÉ (CI-1 à CI-8)
% -----------------------------------------------------------------------------

% CI-1 : Un agent ne peut pas traiter son propre dossier
%   ⊤ ⊑ ¬(AgentPublic ⊓ possede.Dossier ⊓ traite.Dossier)
verifier_ci1(X) :-
    agent_public(X),
    traite(X, Dossier),
    \+ (beneficiaire(X, _), possede(X, _)),
    !.
violer_ci1(X) :-
    agent_public(X),
    traite(X, _D),
    beneficiaire(X, _).

% CI-2 : Un citoyen ne peut posséder plus de 3 parcelles urbaines
%   Citoyen ⊓ (≥4 possede.ParcelleUrbaine) ⊑ ⊥  (contrainte d'intégrité)
violer_ci2(X, N) :-
    citoyen(X),
    findall(P, (possede(X, P), parcelle_urbaine(P)), Ps),
    length(Ps, N), N > 3.

% CI-3 : Un dossier suspect ne peut bénéficier qu'à un acteur non encore déclaré
violer_ci3(Dossier) :-
    dossier_suspect(Dossier),
    beneficiaire(X, Dossier),
    citoyen(X).

% CI-4 : Même téléphone entre deux acheteurs distincts → suspicion prête-nom
violer_ci4(X, Y, Tel) :-
    partageTelephone(X, Tel),
    partageTelephone(Y, Tel),
    X \= Y.

% CI-5 : Même adresse entre deux acheteurs distincts → suspicion prête-nom
violer_ci5(X, Y, Adr) :-
    partageAdresse(X, Adr),
    partageAdresse(Y, Adr),
    X \= Y.

% CI-6 : Une parcelle urbaine ne peut appartenir à deux détenteurs simultanément
violer_ci6(P, X, Y) :-
    parcelle_urbaine(P),
    possede(X, P),
    possede(Y, P),
    X \= Y.

% CI-7 : Un agent public ne peut être à la fois notaire et bénéficiaire direct
violer_ci7(X) :-
    agent_public(X),
    notaire(X),
    beneficiaire(X, _).

% CI-8 : Un citoyen ne peut réémettre plus de 2 reventers dans le même jour
%   (Formalisé par décompte des reventes rapides)
violer_ci8(X) :-
    citoyen(X),
    findall(D, (traite(X, D), dossier_revente_rapide(D)), Ds),
    length(Ds, N), N > 2.

% -----------------------------------------------------------------------------
% SECTION 5 : VÉRIFICATION GLOBALE DE LA BASE DE CONNAISSANCES
% -----------------------------------------------------------------------------

verifier_base_connaissances :-
    format('=== Vérification TBox LandGuard AI ===~n'),
    format('--- Axiomes actifs ---~n'),
    (axiome_accapareur_urbain(X1) ->
        format('[AX1] AccapareurUrbain : ~w~n', [X1]) ; true),
    (axiome_conflit_interet(X3) ->
        format('[AX3] ConflitInteret : ~w~n', [X3]) ; true),
    (axiome_reseau_circulaire(X5) ->
        format('[AX5] ReseauCirculaire : ~w~n', [X5]) ; true),
    format('--- Contraintes d integrite ---~n'),
    (violer_ci2(Xci2, N2) ->
        format('[CI-2] VIOLATION : ~w possede ~w parcelles urbaines~n', [Xci2, N2]) ; true),
    (violer_ci4(Xci4a, Xci4b, Tel4) ->
        format('[CI-4] VIOLATION : ~w et ~w partagent le tel ~w~n', [Xci4a, Xci4b, Tel4]) ; true),
    (violer_ci5(Xci5a, Xci5b, Adr5) ->
        format('[CI-5] VIOLATION : ~w et ~w partagent l adresse ~w~n', [Xci5a, Xci5b, Adr5]) ; true),
    format('=== Vérification terminée ===~n').
