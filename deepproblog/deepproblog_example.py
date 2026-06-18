from pathlib import Path


def run_example():
    """Run a small demo: prefer DeepProbLog if available, otherwise fallback to PyTorch model."""
    try:
        # Try to import DeepProbLog (optional environment)
        from deepproblog import DeepProbLog
        print('DeepProbLog detected: running a DeepProbLog example is environment-specific.')
        print('Please run a DeepProbLog experiment manually if the package is installed.')
        return
    except Exception:
        pass

    print('DeepProbLog not available; running PyTorch fallback example.')
    try:
        import torch
        from deepproblog import load_model, FraudClassifier
    except Exception as e:
        print('Erreur importation PyTorch ou modèle local :', e)
        return

    model_path = Path(__file__).parent / 'model_weights.pth'
    if model_path.exists():
        model = load_model(str(model_path))
        print(f'Chargé modèle depuis {model_path}')
    else:
        model = FraudClassifier()
        print('Modèle non trouvé — usage d\'un modèle non entraîné pour la démo')

    x = torch.tensor([[3.0, 0.5, 0.2, 2.0, 1.0, 40.0]], dtype=torch.float32)
    with torch.no_grad():
        probs = model(x)
    label = int(probs.argmax(dim=1).item())
    mapping = {0: 'STANDARD', 1: 'SPECULATEUR', 2: 'ACCAPAREMENT', 3: 'FRAUDE'}

    print('Input features:', x.tolist())
    print('Predicted label:', mapping.get(label, label))
    print('Probabilities:', probs.detach().cpu().tolist())


if __name__ == '__main__':
    run_example()
