"""
LandGuard Neuro-Symbolic AI — Export du modèle entraîné (train_and_export.py)
Entraîne le FraudClassifier et exporte model_weights.pth + rapport d'entraînement
"""
import torch
from torch.utils.data import DataLoader, TensorDataset
from pathlib import Path
import pandas as pd

from deepproblog.neural_model import FraudClassifier, save_model

ROOT = Path(__file__).resolve().parent
DATA_DIR = ROOT.parent / "data"

LABEL_MAP = {
    "STANDARD":     0,
    "SPECULATEUR":  1,
    "ACCAPAREMENT": 2,
    "COMPLEXE":     2,
    "FRAUDE":       3,
}
FEATURES = [
    "nb_parcelles", "frequence_revente", "ratio_plus_value",
    "nb_liens_reseau", "partage_telephone", "age_premier_achat"
]


def build_dataset(csv_path=None):
    csv_path = csv_path or DATA_DIR / "train.csv"
    df = pd.read_csv(csv_path)
    X = df[FEATURES].astype(float).values
    y = df["label"].map(LABEL_MAP).fillna(0).astype(int).values
    return (
        torch.tensor(X, dtype=torch.float32),
        torch.tensor(y, dtype=torch.long)
    )


def compute_accuracy(model, loader):
    model.eval()
    correct, total = 0, 0
    with torch.no_grad():
        for xb, yb in loader:
            preds = model(xb).argmax(dim=1)
            correct += (preds == yb).sum().item()
            total += yb.size(0)
    model.train()
    return correct / total if total > 0 else 0


def train_and_export(output_path="model_weights.pth", epochs=50,
                     batch_size=16, lr=1e-3):
    """Entraîne et exporte le modèle avec rapport détaillé."""
    X, y = build_dataset()
    dataset = TensorDataset(X, y)
    loader = DataLoader(dataset, batch_size=batch_size, shuffle=True)

    model = FraudClassifier()
    criterion = torch.nn.CrossEntropyLoss()
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)

    print(f"\n{'='*55}")
    print("  LandGuard AI — Entraînement FraudClassifier")
    print(f"{'='*55}")
    print(f"  Exemples : {len(X)} | Epochs : {epochs} | LR : {lr}")
    print(f"  Architecture : 6 → 32 → 32 → 4 classes")
    print(f"{'='*55}\n")

    history = []
    for epoch in range(epochs):
        total_loss = 0.0
        for xb, yb in loader:
            optimizer.zero_grad()
            loss = criterion(model(xb), yb)
            loss.backward()
            optimizer.step()
            total_loss += loss.item()

        avg_loss = total_loss / len(loader)
        acc = compute_accuracy(model, loader)
        history.append((epoch + 1, avg_loss, acc))

        if (epoch + 1) % 10 == 0 or epoch == 0:
            print(f"  Epoch {epoch+1:3d}/{epochs} — "
                  f"Loss: {avg_loss:.4f} — Accuracy: {acc:.2%}")

    # Sauvegarde du modèle
    out_path = ROOT / output_path
    save_model(model, out_path)

    # Rapport d'entraînement
    final_acc = history[-1][2]
    print(f"\n{'='*55}")
    print(f"  ✓ Entraînement terminé")
    print(f"  Accuracy finale  : {final_acc:.2%}")
    print(f"  Loss finale      : {history[-1][1]:.4f}")
    print(f"  Modèle exporté   : {out_path}")
    print(f"{'='*55}\n")

    # Prédiction sur quelques exemples pour démonstration
    model.eval()
    examples = {
        "abdou (accapareur)": [4, 0.20, 0.12, 3, 1, 52],
        "sara (standard)":    [1, 0.00, 0.00, 1, 0, 45],
        "marie (spéculatrice)": [0, 0.80, 0.45, 2, 0, 35],
        "cas fraude":         [7, 0.90, 0.70, 9, 1, 29],
    }
    labels = ["STANDARD", "SPECULATEUR", "ACCAPAREMENT", "FRAUDE"]
    print("  Prédictions sur exemples test :")
    with torch.no_grad():
        for nom, feats in examples.items():
            x = torch.tensor([feats], dtype=torch.float32)
            probs = model(x)[0]
            pred_idx = probs.argmax().item()
            print(f"    {nom:<30} → {labels[pred_idx]} "
                  f"(P={probs[pred_idx]:.2%})")

    return out_path


if __name__ == "__main__":
    train_and_export()
