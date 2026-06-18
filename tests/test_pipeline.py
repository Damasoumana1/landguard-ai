"""
LandGuard Neuro-Symbolic AI — Tests du Pipeline (test_pipeline.py)
Tests des fonctions utilitaires et du flux d'orchestration
"""
import sys
import pytest
import pandas as pd
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

DATA_DIR    = ROOT / "data"
REPORTS_DIR = ROOT / "reports"


# ─────────────────────────────────
# Tests Dataset de base
# ─────────────────────────────────

def test_dataset_exists():
    path = DATA_DIR / "dataset.csv"
    assert path.exists(), f"Le dataset doit exister à {path}"


def test_dataset_columns():
    df = pd.read_csv(DATA_DIR / "dataset.csv")
    assert "id" in df.columns
    assert "label" in df.columns
    assert "nb_parcelles" in df.columns
    assert "frequence_revente" in df.columns
    assert "ratio_plus_value" in df.columns


def test_train_csv_exists():
    assert (DATA_DIR / "train.csv").exists()


def test_test_csv_exists():
    assert (DATA_DIR / "test.csv").exists()


# ─────────────────────────────────
# Tests fonctions utilitaires main.py
# ─────────────────────────────────

def test_risk_level_critique():
    import main
    assert main._risk_level(0.85) == "CRITIQUE"
    assert main._risk_level(0.80) == "CRITIQUE"


def test_risk_level_eleve():
    import main
    assert main._risk_level(0.75) == "ÉLEVÉ"
    assert main._risk_level(0.60) == "ÉLEVÉ"


def test_risk_level_moyen():
    import main
    assert main._risk_level(0.50) == "MOYEN"
    assert main._risk_level(0.30) == "MOYEN"


def test_risk_level_faible():
    import main
    assert main._risk_level(0.10) == "FAIBLE"
    assert main._risk_level(0.00) == "FAIBLE"


def test_load_dataset_returns_dataframe():
    import main
    df = main.load_dataset()
    assert isinstance(df, pd.DataFrame)
    assert len(df) == 50


def test_problog_fallback_returns_dict():
    import main
    result = main._problog_fallback()
    assert isinstance(result, dict)
    assert len(result) > 0


def test_problog_fallback_critical_fraud():
    import main
    result = main._problog_fallback()
    # La fraude composite d'abdou doit être critique
    assert result.get("fraude_composite_prob(abdou)", 0) >= 0.80


def test_prolog_fallback_returns_list():
    import main
    alerts = main._prolog_fallback()
    assert isinstance(alerts, list)
    assert all("regle" in a and "personne" in a for a in alerts)


# ─────────────────────────────────
# Tests rapport XAI
# ─────────────────────────────────

def test_xai_report_generated(tmp_path, monkeypatch):
    """generate_xai_report doit créer les fichiers de rapport."""
    import main

    # Rediriger REPORTS_DIR vers tmp_path
    monkeypatch.setattr(main, "REPORTS_DIR", tmp_path)

    fake_neural = [
        {"id": 1, "label_reel": "FRAUDE", "pred_classe": "FRAUDE",
         "confiance": 0.93, "risque": "CRITIQUE"},
    ]
    fake_problog = {"fraude_composite_prob(abdou)": 0.90}
    fake_prolog  = [{"regle": "A1", "personne": "abdou", "message": "test alert"}]

    main.generate_xai_report(fake_neural, fake_problog, fake_prolog)

    assert (tmp_path / "rapport_execution.txt").exists()
    assert (tmp_path / "xai_report.txt").exists()


def test_xai_report_content(tmp_path, monkeypatch):
    """Le rapport XAI doit contenir les suspects détectés."""
    import main
    monkeypatch.setattr(main, "REPORTS_DIR", tmp_path)

    fake_neural = [
        {"id": 31, "label_reel": "FRAUDE", "pred_classe": "FRAUDE",
         "confiance": 0.95, "risque": "CRITIQUE"},
    ]
    fake_problog = {"fraude_composite_prob(abdou)": 0.90}
    fake_prolog  = []

    main.generate_xai_report(fake_neural, fake_problog, fake_prolog)

    content = (tmp_path / "rapport_execution.txt").read_text(encoding="utf-8")
    assert "FRAUDE" in content
    assert "fraude_composite_prob" in content
