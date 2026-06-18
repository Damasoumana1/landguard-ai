"""
LandGuard Neuro-Symbolic AI — Entraînement du modèle PyTorch (train_model.py)
Classifie les dossiers fonciers en 4 catégories comportementales :
  0 = STANDARD | 1 = SPECULATEUR | 2 = ACCAPAREMENT/COMPLEXE | 3 = FRAUDE
"""
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset
from pathlib import Path
import pandas as pd

from .neural_model import FraudClassifier, save_model

ROOT = Path(__file__).resolve().parent
DATA_DIR = ROOT.parent / "data"

# Mapping explicite des 4 classes (4 classes distinctes)
LABEL_MAP = {
    "STANDARD":    0,
    "SPECULATEUR": 1,
    "ACCAPAREMENT": 2,
    "COMPLEXE":    2,   # Cas limites → classe ACCAPAREMENT (comportement proche)
    "FRAUDE":      3,
}
CLASS_NAMES = ["STANDARD", "SPECULATEUR", "ACCAPAREMENT/COMPLEXE", "FRAUDE"]
FEATURES = [
    "nb_parcelles", "frequence_revente", "ratio_plus_value",
    "nb_liens_reseau", "partage_telephone", "age_premier_achat"
]


def build_dataset(csv_path=None):
    """Charge et prépare le dataset d'entraînement."""
    csv_path = csv_path or DATA_DIR / "train.csv"
    df = pd.read_csv(csv_path)
    X = df[FEATURES].astype(float).values
    y = df["label"].map(LABEL_MAP).fillna(0).astype(int).values
    return (
        torch.tensor(X, dtype=torch.float32),
        torch.tensor(y, dtype=torch.long)
    )


def compute_accuracy(model, loader):
    """Calcule l'accuracy sur un DataLoader."""
    model.eval()
    correct = total = 0
    with torch.no_grad():
        for xb, yb in loader:
            preds = model(xb).argmax(dim=1)
            correct += (preds == yb).sum().item()
            total += len(yb)
    model.train()
    return correct / total if total > 0 else 0.0


def train_dummy_model(output_path="model_weights.pth"):
    """
    Entraîne un modèle factice sur des données aléatoires.
    Utilisé pour générer model_weights.pth quand le dataset est absent.
    """
    model = FraudClassifier()
    X = torch.randn(32, 6)
    y = torch.randint(0, 4, (32,))
    dataset = TensorDataset(X, y)
    loader = DataLoader(dataset, batch_size=16, shuffle=True)
    optimizer = torch.optim.Adam(model.parameters(), lr=1e-3)
    criterion = nn.CrossEntropyLoss()
    for _ in range(5):
        for xb, yb in loader:
            optimizer.zero_grad()
            loss = criterion(model(xb), yb)
            loss.backward()
            optimizer.step()
    save_model(model, output_path)
    print(f"[train_model] Modèle factice sauvegardé : {output_path}")
    return model


def train_model(output_path="model_weights.pth", epochs=30,
                batch_size=16, lr=1e-3):
    """Entraîne le modèle FraudClassifier sur train.csv."""
    X, y = build_dataset()
    dataset = TensorDataset(X, y)
    loader = DataLoader(dataset, batch_size=batch_size, shuffle=True)

    model = FraudClassifier()
    criterion = nn.CrossEntropyLoss()
    optimizer = torch.optim.Adam(model.parameters(), lr=lr)

    print(f"\n[train_model] Démarrage entraînement : {epochs} epochs")
    print(f"  Dataset : {len(X)} exemples | Classes : {CLASS_NAMES}")
    print(f"  Distribution labels : {dict(zip(*torch.unique(y, return_counts=True)))}\n")

    for epoch in range(epochs):
        total_loss = 0.0
        for xb, yb in loader:
            optimizer.zero_grad()
            preds = model(xb)
            loss = criterion(preds, yb)
            loss.backward()
            optimizer.step()
            total_loss += loss.item()

        if (epoch + 1) % 5 == 0 or epoch == 0:
            acc = compute_accuracy(model, loader)
            print(f"  Epoch {epoch+1:3d}/{epochs} — "
                  f"Loss: {total_loss / len(loader):.4f} — "
                  f"Accuracy: {acc:.2%}")

    save_model(model, output_path)
    final_acc = compute_accuracy(model, loader)
    print(f"\n[train_model] ✓ Modèle entraîné — Accuracy finale : {final_acc:.2%}")
    print(f"[train_model] ✓ Sauvegardé : {output_path}")
    return model


if __name__ == "__main__":
    train_model(output_path=str(ROOT / "model_weights.pth"))
