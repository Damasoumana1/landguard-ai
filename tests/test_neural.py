import os
import torch
from deepproblog.neural_model import FraudClassifier, save_model, load_model


def test_model_forward():
    model = FraudClassifier()
    x = torch.randn(1, 6)
    out = model(x)
    assert out.shape == (1, 4)
    assert torch.allclose(out.sum(dim=1), torch.tensor([1.0]), atol=1e-5)


def test_save_load(tmp_path):
    model = FraudClassifier()
    path = tmp_path / "temp_weights.pth"
    save_model(model, path)
    loaded = load_model(path)
    assert isinstance(loaded, FraudClassifier)
