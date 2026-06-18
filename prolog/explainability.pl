% =============================================================================
% LandGuard Neuro-Symbolic AI — Module d'Explicabilité XAI (explainability.pl)
% Génère des traces logiques lisibles et des rapports d'explication détaillés
% =============================================================================

:- consult('inference_engine.pl').

% =============================================================================
% EXPLICATION INDIVIDUELLE D'UNE PERSONNE
% =============================================================================

explain(Personne) :-
    format('~n╔══════════════════════════════════════════╗~n'),
    format('║  RAPPORT XAI — ~w~n', [Personne]),
    format('╚══════════════════════════════════════════╝~n~n'),
    findall(
        (Regle, Vars, Message),
        (log_rule(Regle, Vars, Message), vars_contain(Vars, Personne)),
        Explications
    ),
    (   Explications = []
    ->  format('  ✓ Aucune alerte de fraude détectée pour ~w.~n~n', [Personne])
    ;   length(Explications, N),
        format('  ⚠ ~w alerte(s) détectée(s) :~n~n', [N]),
        forall(
            member((Regle, Vars, Message), Explications),
            print_explanation(Regle, Vars, Message)
        ),
        calcul_niveau_risque(Explications, Niveau),
        format('~n  📊 Niveau de risque estimé : ~w~n~n', [Niveau])
    ).

% =============================================================================
% VÉRIFICATION QU'UNE PERSONNE APPARAÎT DANS LES VARIABLES
% =============================================================================

vars_contain(Vars, Personne) :-
    member(_=Val, Vars),
    (Val == Personne ; (is_list(Val), member(Personne, Val))).
vars_contain(Vars, Personne) :-
    member(personne=Personne, Vars).
vars_contain(Vars, Personne) :-
    member(agent=Personne, Vars).

% =============================================================================
% AFFICHAGE FORMATÉ D'UNE EXPLICATION
% =============================================================================

print_explanation(Regle, Vars, Message) :-
    format('  ┌─ Règle : ~w~n', [Regle]),
    format('  │  Motif : ~w~n', [Message]),
    format('  │  Preuve :~n'),
    forall(
        member(Cle=Valeur, Vars),
        format('  │    • ~w = ~w~n', [Cle, Valeur])
    ),
    format('  └──────────────────────────────~n~n').

% =============================================================================
% CALCUL DU NIVEAU DE RISQUE SELON LE NOMBRE ET TYPE D'ALERTES
% =============================================================================

calcul_niveau_risque(Explications, Niveau) :-
    length(Explications, N),
    (   member(('D5-fraude_composite', _, _), Explications)
    ->  Niveau = 'CRITIQUE (fraude composite confirmée)'
    ;   member(('A1-accapareur_urbain', _, _), Explications),
        member(('D1-pretenom_telephone', _, _), Explications)
    ->  Niveau = 'CRITIQUE (accaparement + prête-nom)'
    ;   N >= 4
    ->  Niveau = 'ÉLEVÉ (≥ 4 alertes actives)'
    ;   N >= 2
    ->  Niveau = 'MOYEN (2-3 alertes actives)'
    ;   Niveau = 'FAIBLE (1 alerte isolée)'
    ).

% =============================================================================
% RAPPORT GLOBAL DE TOUS LES SUSPECTS
% =============================================================================

explain_all :-
    format('~n╔══════════════════════════════════════════╗~n'),
    format('║   RAPPORT XAI GLOBAL — LandGuard AI     ║~n'),
    format('╚══════════════════════════════════════════╝~n~n'),
    findall(P,
        (log_rule(_, Vars, _),
         (member(personne=P, Vars) ; member(agent=P, Vars))),
        Toutes),
    sort(Toutes, Suspects),
    (   Suspects = []
    ->  format('Aucun suspect détecté dans la base de faits courante.~n')
    ;   length(Suspects, NS),
        format('~w suspect(s) identifié(s) : ~w~n~n', [NS, Suspects]),
        forall(member(S, Suspects), explain(S))
    ).

% =============================================================================
% EXPORT DU RAPPORT XAI EN FICHIER TEXTE
% =============================================================================

xai_report_to_file(Fichier) :-
    open(Fichier, write, Stream),
    with_output_to(Stream,
        (write('========================================\n'),
         write('  RAPPORT XAI — LandGuard Neuro-Symbolic AI\n'),
         write('========================================\n\n'),
         forall(
             log_rule(Regle, Vars, Message),
             format('RÈGLE: ~w\nMOTIF: ~w\nPREUVE: ~w\n\n',
                    [Regle, Message, Vars])
         )
        )),
    close(Stream),
    format('Rapport XAI exporté dans : ~w~n', [Fichier]).

% =============================================================================
% TRACE LOGIQUE D'UNE RÈGLE SPÉCIFIQUE
% =============================================================================

trace_rule(RuleName, Personne) :-
    format('~n--- Trace de la règle ~w pour ~w ---~n', [RuleName, Personne]),
    Goal =.. [RuleName, Personne],
    (   catch(call(Goal), _, fail)
    ->  format('  → Règle ACTIVÉE~n'),
        findall((R, V, M),
            (log_rule(R, V, M), R = RuleName),
            Traces),
        forall(member((R, V, M), Traces),
               format('    [~w] ~w | ~w~n', [R, M, V]))
    ;   format('  → Règle non activée pour ~w~n', [Personne])
    ).

% =============================================================================
% RÉSUMÉ STATISTIQUE DES ALERTES
% =============================================================================

resume_alertes :-
    format('~n--- Résumé statistique des alertes ---~n'),
    findall(R, log_rule(R, _, _), Regles),
    sort(Regles, ReglesUniques),
    forall(
        member(R, ReglesUniques),
        (findall(_, log_rule(R, _, _), Instances),
         length(Instances, N),
         format('  ~w : ~w occurrence(s)~n', [R, N]))
    ),
    length(Regles, Total),
    format('  TOTAL : ~w alerte(s)~n', [Total]).
