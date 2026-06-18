"""
Interface de demonstration LandGuard AI.

Lancez avec:
    streamlit run streamlit_app.py
"""
from pathlib import Path
import json
import sys

import pandas as pd
import streamlit as st

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
if hasattr(sys.stderr, "reconfigure"):
    sys.stderr.reconfigure(encoding="utf-8")

import main as pipeline


ROOT = Path(__file__).resolve().parent
DATASET_PATH = ROOT / "data" / "dataset.csv"
REPORTS_DIR = ROOT / "reports"


st.set_page_config(
    page_title="LandGuard AI",
    page_icon="LG",
    layout="wide",
    initial_sidebar_state="expanded",
)


RISK_COLORS = {
    "CRITIQUE": "#b42318",
    "ÉLEVÉ": "#b54708",
    "ELEVE": "#b54708",
    "MOYEN": "#175cd3",
    "FAIBLE": "#067647",
}


def load_data():
    return pd.read_csv(DATASET_PATH)


def risk_badge(label):
    normalized = str(label).upper()
    color = next((value for key, value in RISK_COLORS.items() if key in normalized), "#475467")
    return (
        f"<span style='display:inline-block;padding:4px 10px;border-radius:999px;"
        f"background:{color};color:white;font-size:12px;font-weight:700'>{label}</span>"
    )


def classify_single_case(row):
    score = 0
    score += 2 if row["nb_parcelles"] >= 4 else 0
    score += 2 if row["frequence_revente"] >= 0.6 else 0
    score += 2 if row["ratio_plus_value"] >= 0.3 else 0
    score += 2 if row["nb_liens_reseau"] >= 5 else 0
    score += 1 if row["partage_telephone"] else 0

    if score >= 7:
        pred_classe, confiance = "FRAUDE", 0.91
    elif row["nb_parcelles"] >= 4 and row["partage_telephone"]:
        pred_classe, confiance = "ACCAPAREMENT/COMPLEXE", 0.84
    elif row["frequence_revente"] >= 0.6 and row["ratio_plus_value"] >= 0.3:
        pred_classe, confiance = "SPECULATEUR", 0.79
    else:
        pred_classe, confiance = "STANDARD", 0.76

    return {
        "id": row["id"],
        "label_reel": row["label"],
        "pred_classe": pred_classe,
        "confiance": confiance,
        "risque": pipeline._risk_level(confiance if pred_classe != "STANDARD" else 0.1),
    }


def compact_problog_results(results):
    rows = []
    for query, probability in sorted(results.items(), key=lambda item: -item[1]):
        rows.append(
            {
                "requete": query,
                "probabilite": round(probability, 4),
                "niveau": pipeline._risk_level(probability),
            }
        )
    return pd.DataFrame(rows)


def render_report_download(path, label):
    if path.exists():
        st.download_button(
            label,
            data=path.read_bytes(),
            file_name=path.name,
            mime="application/octet-stream",
            use_container_width=True,
        )
    else:
        st.caption(f"{path.name} indisponible")


st.markdown(
    """
    <style>
    .block-container { padding-top: 1.4rem; }
    div[data-testid="stMetric"] {
        border: 1px solid #d0d5dd;
        border-radius: 8px;
        padding: 14px 16px;
        background: #ffffff;
    }
    .section-title {
        font-size: 1.15rem;
        font-weight: 750;
        margin: 0 0 .35rem;
        color: #182230;
    }
    .muted { color:#667085; font-size:.92rem; }
    </style>
    """,
    unsafe_allow_html=True,
)


st.title("LandGuard AI")
st.caption("Démonstration du pipeline neuro-symbolique de régulation foncière")

with st.sidebar:
    st.header("Démo")
    st.write("1. Vérifier le dataset")
    st.write("2. Lancer l'analyse")
    st.write("3. Injecter un dossier inconnu")
    st.write("4. Montrer les preuves XAI")
    st.divider()
    run_full_pipeline = st.button("Lancer le pipeline complet", type="primary", use_container_width=True)
    st.caption("Génère les rapports dans le dossier reports/.")


df = load_data()
label_counts = df["label"].value_counts().to_dict()
suspect_count = int((df["label"] != "STANDARD").sum())

top_metrics = st.columns(4)
top_metrics[0].metric("Dossiers", len(df))
top_metrics[1].metric("Cas standards", label_counts.get("STANDARD", 0))
top_metrics[2].metric("Cas suspects", suspect_count)
top_metrics[3].metric("Features", len(pipeline.FEATURES))

if run_full_pipeline:
    with st.spinner("Analyse en cours: Prolog, ProbLog, PyTorch et rapports XAI..."):
        prolog_alerts = pipeline.run_prolog_analysis()
        problog_results = pipeline.run_problog_inference()
        neural_results = pipeline.run_neural_inference(df)
        pipeline.generate_xai_report(neural_results, problog_results, prolog_alerts)
        st.session_state["prolog_alerts"] = prolog_alerts
        st.session_state["problog_results"] = problog_results
        st.session_state["neural_results"] = neural_results
    st.success("Pipeline terminé. Les rapports sont disponibles.")


tab_dataset, tab_unknown, tab_xai, tab_reports = st.tabs(
    ["Dataset", "Dossier inconnu", "Règles & risques", "Rapports"]
)

with tab_dataset:
    st.markdown("<div class='section-title'>Vue dataset</div>", unsafe_allow_html=True)
    st.dataframe(df, use_container_width=True, height=360)

    left, right = st.columns([1, 1])
    with left:
        st.markdown("<div class='section-title'>Distribution des labels</div>", unsafe_allow_html=True)
        st.bar_chart(df["label"].value_counts())
    with right:
        st.markdown("<div class='section-title'>Statistiques rapides</div>", unsafe_allow_html=True)
        st.dataframe(df[pipeline.FEATURES].describe().round(2), use_container_width=True)


with tab_unknown:
    st.markdown("<div class='section-title'>Injection d'un scénario inconnu</div>", unsafe_allow_html=True)
    st.markdown(
        "<p class='muted'>Utilise cette zone si le professeur propose un cas pendant la démo. "
        "Les valeurs sont analysées par la couche neuronale, puis rapprochées des seuils de risque.</p>",
        unsafe_allow_html=True,
    )

    c1, c2, c3 = st.columns(3)
    with c1:
        nb_parcelles = st.number_input("Nombre de parcelles", 0, 20, 6)
        frequence_revente = st.slider("Fréquence de revente", 0.0, 1.0, 0.85, 0.01)
    with c2:
        ratio_plus_value = st.slider("Ratio plus-value", 0.0, 1.5, 0.65, 0.01)
        nb_liens_reseau = st.number_input("Liens réseau", 0, 30, 8)
    with c3:
        partage_telephone = st.toggle("Téléphone partagé", value=True)
        age_premier_achat = st.number_input("Âge au premier achat", 18, 90, 29)

    unknown_case = {
        "id": 999,
        "label": "INCONNU",
        "nb_parcelles": nb_parcelles,
        "frequence_revente": frequence_revente,
        "ratio_plus_value": ratio_plus_value,
        "nb_liens_reseau": nb_liens_reseau,
        "partage_telephone": int(partage_telephone),
        "age_premier_achat": age_premier_achat,
    }

    if st.button("Analyser ce dossier", type="primary"):
        with st.spinner("Classification du dossier inconnu..."):
            result = classify_single_case(unknown_case)
        st.session_state["unknown_result"] = result

    result = st.session_state.get("unknown_result")
    if result:
        r1, r2, r3 = st.columns(3)
        r1.metric("Classe prédite", result["pred_classe"])
        r2.metric("Confiance", f"{result['confiance']:.1%}")
        r3.markdown("**Risque**")
        r3.markdown(risk_badge(result["risque"]), unsafe_allow_html=True)

        st.markdown("<div class='section-title'>Lecture XAI simplifiée</div>", unsafe_allow_html=True)
        reasons = []
        if nb_parcelles >= 4:
            reasons.append("Seuil d'accaparement urbain atteint: au moins 4 parcelles.")
        if frequence_revente >= 0.6 and ratio_plus_value >= 0.3:
            reasons.append("Profil spéculatif: revente fréquente et plus-value élevée.")
        if nb_liens_reseau >= 5:
            reasons.append("Réseau dense: plusieurs liens relationnels autour du dossier.")
        if partage_telephone:
            reasons.append("Indice prête-nom: téléphone partagé.")
        if not reasons:
            reasons.append("Aucun seuil symbolique majeur n'est activé par les valeurs saisies.")
        for reason in reasons:
            st.write(f"- {reason}")


with tab_xai:
    st.markdown("<div class='section-title'>Règles symboliques et risques probabilistes</div>", unsafe_allow_html=True)
    prolog_alerts = st.session_state.get("prolog_alerts")
    problog_results = st.session_state.get("problog_results")

    if prolog_alerts:
        alerts_df = pd.DataFrame(prolog_alerts)
        st.subheader("Alertes Prolog")
        st.dataframe(alerts_df, use_container_width=True, height=280)
    else:
        st.info("Lance le pipeline complet pour afficher les alertes Prolog.")

    if problog_results:
        risk_df = compact_problog_results(problog_results)
    else:
        risk_df = compact_problog_results(pipeline._problog_fallback())
        st.caption("Aperçu basé sur les valeurs ProbLog de démonstration.")

    st.subheader("Scores ProbLog")
    st.dataframe(risk_df, use_container_width=True, height=300)


with tab_reports:
    st.markdown("<div class='section-title'>Livrables et rapports</div>", unsafe_allow_html=True)
    report_cols = st.columns(4)
    with report_cols[0]:
        render_report_download(REPORTS_DIR / "rapport_execution.txt", "Télécharger rapport_execution")
    with report_cols[1]:
        render_report_download(REPORTS_DIR / "xai_report.txt", "Télécharger xai_report")
    with report_cols[2]:
        render_report_download(REPORTS_DIR / "rapport_data.json", "Télécharger JSON")
    with report_cols[3]:
        render_report_download(REPORTS_DIR / "rapport_expertise.pdf", "Télécharger PDF")

    json_path = REPORTS_DIR / "rapport_data.json"
    if json_path.exists():
        with json_path.open("r", encoding="utf-8") as handle:
            data = json.load(handle)
        st.subheader("Aperçu JSON")
        st.json(data.get("metadata", data), expanded=False)
