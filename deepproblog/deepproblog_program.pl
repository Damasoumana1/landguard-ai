% DeepProbLog program for LandGuard AI (squelette runnable with DeepProbLog)
%
% This file declares a neural predicate `nn(fraud_model, [...], Label, [...])`
% and provides example rules combining neural output with symbolic checks.
%
% Note: run with DeepProbLog (deepproblog package). This PL file is
% intentionally minimal so it can be used as a template for experiments.

nn(fraud_model, [NbParcelles, FreqRev, RatioPV, NbLiens, PartageTel, Age], Label, [standard, atypique, speculateur, fraudeur_probable]).

% map numeric features to a fact for a given actor (example grounding)
features(abdou, [4, 0.2, 0.12, 3, 1, 52]).
features(sara, [1, 0.0, 0.00, 0, 0, 45]).

% neural predicate usage (DeepProbLog will connect the NN with facts)
% Example rule: an actor is suspected of fraud if NN predicts 'fraudeur_probable'
suspect_by_nn(A) :-
    features(A, F),
    nn(fraud_model, F, fraudeur_probable).

% Combine symbolic rule (accapareur_urbain) with neural suspicion
fraude_hybride(A) :-
    accapareur_urbain(A),
    suspect_by_nn(A).

% Queries for DeepProbLog
query(suspect_by_nn(abdou)).
query(fraude_hybride(abdou)).

% Note: to use this program with DeepProbLog you should:
% 1) Train the PyTorch model and export weights using `train_and_export.py`.
% 2) Create a DeepProbLog `network` Python wrapper class that loads the weights
%    (see `deepproblog/network.py`) and register it for DeepProbLog execution.
% 3) Run DeepProbLog according to your installation (API varies by version).
