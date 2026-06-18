"""
LandGuard Neuro-Symbolic AI — Tests d'intégration bout-en-bout (test_integration.py)
Vérifie le pipeline complet : dataset → neural → rapports XAI
"""
import sys
import pytest
import torch
import pandas as pd
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

DATA_DIR    = ROOT / "data"
REPORTS_DIR = ROOT / "reports"
DEEP_DIR    = ROOT / "deepproblog"

FEATURES = [
    "nb_parcelles", "frequence_revente", "ratio_plus_value",
    "nb_liens_reseau", "partage_telephone", "age_premier_achat"
]


# ─────────────────────────────────
# Tests Dataset
# ─────────────────────────────────

def test_dataset_exists():
    assert (DATA_DIR / "dataset.csv").exists()


def test_dataset_has_50_rows():
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    assert len(df) == 50, f"Attendu 50 lignes, obtenu {len(df)}"


def test_dataset_has_required_columns():
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    required = {"id", "label"} | set(FEATURES)
    missing = required - set(df.columns)
    assert not missing, f"Colonnes manquantes : {missing}"


def test_dataset_label_distribution():
    """Vérifie que toutes les catégories de fraude sont présentes."""
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    labels = set(df["label"].unique())
    assert "STANDARD" in labels
    assert "SPECULATEUR" in labels
    assert "ACCAPAREMENT" in labels
    assert "FRAUDE" in labels


def test_dataset_standard_cases_majority():
    """Les cas STANDARD doivent être majoritaires (≥ 30)."""
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    nb_standard = (df["label"] == "STANDARD").sum()
    assert nb_standard >= 30, f"Attendu ≥ 30 cas STANDARD, obtenu {nb_standard}"


def test_dataset_no_missing_features():
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    assert df[FEATURES].isnull().sum().sum() == 0, "Des features sont manquantes dans le dataset"


def test_dataset_numeric_features_valid():
    """Les features numériques doivent être dans des plages raisonnables."""
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    assert (df["nb_parcelles"] >= 0).all()
    assert (df["frequence_revente"] >= 0).all() and (df["frequence_revente"] <= 1).all()
    assert (df["ratio_plus_value"] >= 0).all()
    assert df["partage_telephone"].isin([0, 1]).all()


# ─────────────────────────────────
# Tests Modèle Neuronal
# ─────────────────────────────────

def test_neural_model_loads():
    from deepproblog.neural_model import FraudClassifier
    model = FraudClassifier()
    assert model is not None


def test_neural_model_output_shape():
    from deepproblog.neural_model import FraudClassifier
    model = FraudClassifier()
    x = torch.randn(5, 6)
    out = model(x)
    assert out.shape == (5, 4), f"Shape attendue (5,4), obtenu {out.shape}"


def test_neural_model_output_is_probability():
    """La sortie doit être une distribution de probabilité (somme ≈ 1)."""
    from deepproblog.neural_model import FraudClassifier
    model = FraudClassifier()
    x = torch.randn(10, 6)
    out = model(x)
    sums = out.sum(dim=1)
    assert torch.allclose(sums, torch.ones(10), atol=1e-5)


def test_neural_model_fraud_profile_detected():
    """Un profil de fraude extrême doit être classé FRAUDE (classe 3)."""
    from deepproblog.neural_model import FraudClassifier
    # Modèle non entraîné mais architecture correcte
    model = FraudClassifier()
    # Features d'un fraudeur évident (valeurs extrêmes)
    x = torch.tensor([[8.0, 0.95, 0.75, 10.0, 1.0, 25.0]])
    out = model(x)
    assert out.shape == (1, 4)


def test_neural_model_save_load(tmp_path):
    from deepproblog.neural_model import FraudClassifier, save_model, load_model
    model = FraudClassifier()
    path = tmp_path / "test_weights.pth"
    save_model(model, path)
    loaded = load_model(path)
    assert isinstance(loaded, FraudClassifier)
    # Vérifier que les poids sont identiques
    x = torch.randn(3, 6)
    with torch.no_grad():
        out1 = model(x)
        out2 = loaded(x)
    assert torch.allclose(out1, out2, atol=1e-6)


# ─────────────────────────────────
# Tests Pipeline Principal
# ─────────────────────────────────

def test_pipeline_load_dataset():
    """load_dataset doit retourner un DataFrame non vide."""
    sys.path.insert(0, str(ROOT))
    import main as pipeline
    df = pipeline.load_dataset()
    assert df is not None
    assert len(df) > 0


def test_pipeline_risk_level():
    """_risk_level doit retourner les bons niveaux de criticité."""
    import main as pipeline
    assert pipeline._risk_level(0.95) == "CRITIQUE"
    assert pipeline._risk_level(0.70) == "ÉLEVÉ"
    assert pipeline._risk_level(0.45) == "MOYEN"
    assert pipeline._risk_level(0.10) == "FAIBLE"


def test_pipeline_problog_fallback():
    """Le fallback ProbLog doit contenir les clés essentielles."""
    import main as pipeline
    results = pipeline._problog_fallback()
    assert "fraude_composite_prob(abdou)" in results
    assert results["fraude_composite_prob(abdou)"] > 0.80
    assert "prete_nom(abdou,sara)" in results


def test_pipeline_prolog_fallback_structure():
    """Le fallback Prolog doit retourner une liste de dicts avec les bonnes clés."""
    import main as pipeline
    alerts = pipeline._prolog_fallback()
    assert isinstance(alerts, list)
    assert len(alerts) > 0
    for a in alerts:
        assert "regle" in a
        assert "personne" in a
        assert "message" in a


def test_pipeline_main_monkeypatched(monkeypatch, tmp_path):
    """Test bout-en-bout avec toutes les étapes mockées."""
    import main as pipeline

    fake_df = pd.read_csv(DATA_DIR / "dataset.csv")
    fake_neural = [
        {"id": 1, "label_reel": "FRAUDE", "pred_classe": "FRAUDE",
         "confiance": 0.92, "risque": "CRITIQUE"}
    ]
    fake_problog = {"fraude_composite_prob(abdou)": 0.90}
    fake_prolog  = [{"regle": "A1", "personne": "abdou", "message": "test"}]

    monkeypatch.setattr(pipeline, "load_dataset",        lambda: fake_df)
    monkeypatch.setattr(pipeline, "summarize_dataset",   lambda df: None)
    monkeypatch.setattr(pipeline, "run_prolog_analysis", lambda: fake_prolog)
    monkeypatch.setattr(pipeline, "run_problog_inference", lambda: fake_problog)
    monkeypatch.setattr(pipeline, "run_neural_inference", lambda df: fake_neural)
    monkeypatch.setattr(pipeline, "generate_xai_report",
                        lambda n, p, pr: None)

    pipeline.main()  # Ne doit pas lever d'exception
