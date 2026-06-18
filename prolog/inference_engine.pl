% =============================================================================
% LandGuard Neuro-Symbolic AI — Moteur d'Inférence (inference_engine.pl)
% Orchestre l'exécution des règles, la journalisation et l'export des résultats
% =============================================================================

:- consult('facts.pl').
:- consult('rules.pl').

% =============================================================================
% LISTE COMPLÈTE DES RÈGLES (18 règles — 4 catégories)
% =============================================================================

all_rules([
    % Catégorie A — Accaparement
    accapareur_urbain,
    multiproprietaire_urbain,
    concentration_parcellaire,
    contrainte_max_parcelles,
    % Catégorie B — Spéculation
    revente_rapide,
    plus_value_anormale_personne,
    speculateur,
    non_mise_en_valeur,
    % Catégorie C — Conflits d'intérêts
    conflit_interet,
    auto_attribution,
    conflit_familial,
    favoritisme_repetitif,
    conflit_professionnel,
    % Catégorie D — Réseaux et prête-noms
    pretenom_suspect,
    pretenom_adresse,
    pretenom_iban,
    reseau_circulaire,
    fraude_composite,
    % Synthèse
    suspect
]).

% =============================================================================
% ANALYSE COMPLÈTE (toutes personnes, toutes règles)
% =============================================================================

run_analysis :-
    retractall(log_rule(_, _, _)),
    format('~n========================================~n'),
    format('  LandGuard AI — Analyse Symbolique~n'),
    format('========================================~n~n'),
    all_rules(Rules),
    forall(
        member(Rule, Rules),
        run_rule_safe(Rule)
    ),
    format('~n--- Récapitulatif des alertes ---~n'),
    show_logs,
    format('~n========================================~n').

% =============================================================================
% ANALYSE POUR UNE PERSONNE SPÉCIFIQUE
% =============================================================================

run_analysis_for(Personne) :-
    retractall(log_rule(_, _, _)),
    format('~n--- Analyse de ~w ---~n', [Personne]),
    all_rules(Rules),
    forall(
        member(Rule, Rules),
        run_rule_for_safe(Rule, Personne)
    ).

run_rule_for_safe(RuleName, Personne) :-
    catch(
        (Goal =.. [RuleName, Personne], ignore(call(Goal))),
        Error,
        format('[ERREUR] Règle ~w pour ~w : ~w~n', [RuleName, Personne, Error])
    ).

% =============================================================================
% EXÉCUTION SÉCURISÉE D'UNE RÈGLE (avec catch/3)
% =============================================================================

run_rule_safe(RuleName) :-
    catch(
        (Goal =.. [RuleName, _X],
         forall(call(Goal), true)),
        Error,
        format('[ERREUR] Règle ~w : ~w~n', [RuleName, Error])
    ).

% =============================================================================
% AFFICHAGE DES LOGS
% =============================================================================

show_logs :-
    findall(log_rule(R, V, M), log_rule(R, V, M), Logs),
    length(Logs, NbAlertes),
    format('Nombre total d alertes : ~w~n~n', [NbAlertes]),
    forall(
        log_rule(Regle, Vars, Message),
        format('[~w] ~w~n    Variables : ~w~n', [Regle, Message, Vars])
    ).

% =============================================================================
% EXPORT DES LOGS DANS UN FICHIER TEXTE
% =============================================================================

export_logs(Fichier) :-
    open(Fichier, write, Stream),
    write(Stream, 'Rapport d execution LandGuard AI\n'),
    write(Stream, '================================\n\n'),
    forall(
        log_rule(Regle, Vars, Message),
        format(Stream, '[~w] ~w\n  Variables: ~w\n\n', [Regle, Message, Vars])
    ),
    close(Stream),
    format('Rapport exporté : ~w~n', [Fichier]).

% =============================================================================
% LISTE DES SUSPECTS DÉTECTÉS
% =============================================================================

list_suspects :-
    format('~n--- Suspects détectés ---~n'),
    (   findall(P, log_rule('SYN-suspect', [personne=P], _), Suspects),
        sort(Suspects, SuspectsUniques),
        SuspectsUniques \= []
    ->  forall(member(S, SuspectsUniques),
               format('  >> ~w~n', [S]))
    ;   format('  Aucun suspect détecté.~n')
    ).
