import torch
from torch import nn
from pathlib import Path

class DeepNetwork(nn.Module):
    """Wrapper to load a PyTorch model for DeepProbLog.

    DeepProbLog expects a callable object; this class exposes `forward`
    and `predict` compatible with typical DeepProbLog wrappers.
    """
    def __init__(self, model_path=None, input_dim=6, hidden_dim=32, output_dim=4):
        super(DeepNetwork, self).__init__()
        self.model = nn.Sequential(
            nn.Linear(input_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, output_dim),
            nn.Softmax(dim=-1)
        )
        if model_path:
            p = Path(model_path)
            if p.exists():
                self.model.load_state_dict(torch.load(str(p)))
                self.eval()

    def forward(self, x):
        return self.model(x)

    def predict(self, batch):
        # batch: torch.Tensor
        with torch.no_grad():
            out = self.forward(batch)
            return out
