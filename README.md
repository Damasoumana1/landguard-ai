# LandGuard Neuro-Symbolic AI

**Projet de Master — IA Symbolique, Probabiliste & Neuro-Symbolique**

Système hybride innovant de régulation foncière combinant Logique de Description (DL), SWI-Prolog, ProbLog et réseaux de neurones (PyTorch via DeepProbLog).

## 🚀 Fonctionnalités
- **Raisonnement Symbolique** : Détection déterministe d'accaparement, de conflits d'intérêts et de prête-noms (18 règles).
- **Inférence Probabiliste** : Modélisation de l'incertitude sur les réseaux de fraude complexes.
- **Réseau Neuronal PyTorch** : Classification comportementale de 50 dossiers en 4 catégories.
- **Explicabilité (XAI)** : Génération automatique de traces logiques lisibles justifiant chaque alerte.

## ⚙️ Installation

1. Prérequis : Python 3.9+, SWI-Prolog (dans le PATH).
2. Installer les dépendances :
   ```bash
   pip install -r requirements.txt
   ```

## 🧠 Exécution du Pipeline Complet

Pour lancer l'analyse de bout en bout (PyTorch + Prolog + ProbLog + XAI) :

```bash
python main.py
```

Les rapports seront générés dans le dossier `reports/` :
- `rapport_execution.txt` : Résultats bruts de toutes les couches.
- `xai_report.txt` : Justifications détaillées des fraudes.

## 🧪 Tests

Exécuter la suite de tests unitaires et d'intégration (50+ tests au total) :

```bash
pytest tests/
```

Tests spécifiques Prolog / ProbLog :
```bash
swipl -g "run_tests" -t halt -s tests/test_prolog.pl
problog test tests/test_problog.pl
```

## 🖥️ Interface de Démonstration

Pour la présentation orale, une interface Streamlit permet de charger le dataset, lancer le pipeline complet et tester un dossier inconnu en direct :

```bash
streamlit run streamlit_app.py
```

L'interface ouvre un tableau de bord local avec :
- la vue du dataset et de ses statistiques,
- l'analyse complète Prolog / ProbLog / PyTorch,
- une zone d'injection pour un dossier inconnu,
- les alertes symboliques et scores de risque,
- les rapports à télécharger depuis `reports/`.

## 📁 Structure du Projet

- `knowledge/` : Ontologie (DL) et base de connaissances Prolog.
- `prolog/` : Moteur d'inférence symbolique (règles, faits, XAI).
- `problog/` : Règles probabilistes et requêtes.
- `deepproblog/` : Modèle PyTorch et pont neuro-symbolique.
- `data/` : Dataset synthétique de 50 dossiers.
- `reports/` : Rapports générés automatiquement.
- `tests/` : Suite complète de tests pytest et plunit.
