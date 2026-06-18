import torch
import torch.nn as nn

class FraudClassifier(nn.Module):
    def __init__(self, input_dim=6, hidden_dim=32, output_dim=4):
        super(FraudClassifier, self).__init__()
        self.network = nn.Sequential(
            nn.Linear(input_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, hidden_dim),
            nn.ReLU(),
            nn.Linear(hidden_dim, output_dim),
            nn.Softmax(dim=-1)
        )

    def forward(self, x):
        return self.network(x)


def save_model(model, path):
    torch.save(model.state_dict(), path)


def load_model(path, input_dim=6, hidden_dim=32, output_dim=4):
    model = FraudClassifier(input_dim=input_dim, hidden_dim=hidden_dim, output_dim=output_dim)
    model.load_state_dict(torch.load(path))
    model.eval()
    return model
