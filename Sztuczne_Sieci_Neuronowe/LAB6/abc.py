# zaimportowano potrzebne biblioteki
import os
import numpy as np
import pandas as pd
import torch
import torch.nn as nn
import torch.optim as optim
from torch.utils.data import DataLoader, Dataset, Subset
import torchvision
from torchvision import transforms
from PIL import Image

from helpers import calc_accuracy


# ustawiono ziarno losowości dla powtarzalności wyników oraz urządzenie obliczeniowe
SEED = 42
torch.manual_seed(SEED)
np.random.seed(SEED)
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
print(f"Urządzenie: {device}")


# zdefiniowano hiperparametry oraz ścieżki do danych
IMG_SIZE = 96
BATCH_SIZE = 128
NUM_EPOCHS = 60
LR = 1e-3
WEIGHT_DECAY = 1e-4
NUM_CLASSES = 50
VAL_FRACTION = 0.1
TRAIN_DIR = "train"
TEST_DIR = "test"
BEST_MODEL_PATH = "best_model.pt"


# zdefiniowano transformacje treningowe z augmentacjami oraz transformacje testowe/walidacyjne (bez augmentacji)
MEAN = [0.485, 0.456, 0.406]
STD = [0.229, 0.224, 0.225]

train_transform = transforms.Compose([
    transforms.Resize((IMG_SIZE + 16, IMG_SIZE + 16)),
    transforms.RandomCrop(IMG_SIZE),
    transforms.RandomHorizontalFlip(),
    transforms.RandomRotation(15),
    transforms.ColorJitter(brightness=0.2, contrast=0.2, saturation=0.2),
    transforms.ToTensor(),
    transforms.Normalize(mean=MEAN, std=STD),
    transforms.RandomErasing(p=0.25),
])

eval_transform = transforms.Compose([
    transforms.Resize((IMG_SIZE, IMG_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=MEAN, std=STD),
])


# załadowano zbiór treningowy na dwa sposoby: raz z augmentacjami (do uczenia),
# raz bez (do walidacji) - obie instancje wskazują na ten sam katalog
full_train = torchvision.datasets.ImageFolder(TRAIN_DIR, transform=train_transform)
full_val = torchvision.datasets.ImageFolder(TRAIN_DIR, transform=eval_transform)
class_to_idx = full_train.class_to_idx
print(f"Liczba obrazów w całym zbiorze: {len(full_train)}, liczba klas: {len(class_to_idx)}")


# wykonano stratyfikowany podział na zbiór treningowy i walidacyjny
# z każdej klasy pobrano ten sam odsetek próbek do walidacji, aby wszystkie klasy były reprezentowane
targets = np.array(full_train.targets)
all_indices = np.arange(len(targets))
rng = np.random.default_rng(SEED)

train_indices = []
val_indices = []
for c in range(NUM_CLASSES):
    class_indices = all_indices[targets == c]
    rng.shuffle(class_indices)
    n_val = max(1, int(round(VAL_FRACTION * len(class_indices))))
    val_indices.extend(class_indices[:n_val].tolist())
    train_indices.extend(class_indices[n_val:].tolist())

train_subset = Subset(full_train, train_indices)
val_subset = Subset(full_val, val_indices)

train_loader = DataLoader(
    train_subset, batch_size=BATCH_SIZE, shuffle=True,
    num_workers=4, pin_memory=True, drop_last=True
)
val_loader = DataLoader(
    val_subset, batch_size=BATCH_SIZE, shuffle=False,
    num_workers=4, pin_memory=True
)
print(f"Rozmiar treningu: {len(train_subset)}, rozmiar walidacji: {len(val_subset)}")


# zdefiniowano niestandardowy zbiór danych dla obrazów testowych zapisanych luzem, bez podfolderów
class TestDataset(Dataset):
    def __init__(self, test_dir, transform=None):
        self.test_dir = test_dir
        self.filenames = sorted(os.listdir(test_dir))
        self.transform = transform

    def __len__(self):
        return len(self.filenames)

    def __getitem__(self, idx):
        filename = self.filenames[idx]
        img_path = os.path.join(self.test_dir, filename)
        image = Image.open(img_path).convert("RGB")
        if self.transform:
            image = self.transform(image)
        return image, filename


# utworzono zbiór testowy oraz odpowiadający mu loader
testset = TestDataset(TEST_DIR, transform=eval_transform)
test_loader = DataLoader(
    testset, batch_size=BATCH_SIZE, shuffle=False,
    num_workers=4, pin_memory=True
)
print(f"Liczba obrazów testowych: {len(testset)}")


# zdefiniowano pojedynczy blok konwolucyjny złożony z dwóch warstw Conv2d,
# każdej z BatchNorm2d i ReLU - struktura inspirowana VGG, zbudowana od zera
class ConvBlock(nn.Module):
    def __init__(self, in_channels, out_channels):
        super().__init__()
        self.block = nn.Sequential(
            nn.Conv2d(in_channels, out_channels, kernel_size=3, padding=1, bias=False),
            nn.BatchNorm2d(out_channels),
            nn.ReLU(inplace=True),
            nn.Conv2d(out_channels, out_channels, kernel_size=3, padding=1, bias=False),
            nn.BatchNorm2d(out_channels),
            nn.ReLU(inplace=True),
        )

    def forward(self, x):
        return self.block(x)


# zdefiniowano autorską architekturę sieci konwolucyjnej - bez użycia gotowych modeli
# na końcu zastosowano GlobalAveragePooling zamiast spłaszczenia, co redukuje liczbę parametrów
class CustomCNN(nn.Module):
    def __init__(self, num_classes=50):
        super().__init__()
        self.features = nn.Sequential(
            ConvBlock(3, 64),            # 96x96
            nn.MaxPool2d(2),             # 48x48
            ConvBlock(64, 128),
            nn.MaxPool2d(2),             # 24x24
            ConvBlock(128, 256),
            nn.MaxPool2d(2),             # 12x12
            ConvBlock(256, 512),
            nn.MaxPool2d(2),             # 6x6
            ConvBlock(512, 512),
            nn.AdaptiveAvgPool2d(1),     # 1x1
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Dropout(0.5),
            nn.Linear(512, 256),
            nn.ReLU(inplace=True),
            nn.Dropout(0.3),
            nn.Linear(256, num_classes),
        )

    def forward(self, x):
        x = self.features(x)
        x = self.classifier(x)
        return x


# utworzono instancję modelu, funkcję straty, optymalizator oraz scheduler uczenia
model = CustomCNN(num_classes=NUM_CLASSES).to(device)
num_params = sum(p.numel() for p in model.parameters())
print(f"Liczba parametrów modelu: {num_params:,}")

criterion = nn.CrossEntropyLoss(label_smoothing=0.1)
optimizer = optim.AdamW(model.parameters(), lr=LR, weight_decay=WEIGHT_DECAY)
scheduler = optim.lr_scheduler.CosineAnnealingLR(optimizer, T_max=NUM_EPOCHS)


# zdefiniowano funkcję przeprowadzającą jedną epokę uczenia
def train_one_epoch(model, loader, criterion, optimizer, device):
    model.train()
    total_loss = 0.0
    correct = 0
    total = 0
    for images, labels in loader:
        images = images.to(device, non_blocking=True)
        labels = labels.to(device, non_blocking=True)

        optimizer.zero_grad()
        outputs = model(images)
        loss = criterion(outputs, labels)
        loss.backward()
        optimizer.step()

        total_loss += loss.item() * images.size(0)
        _, preds = outputs.max(1)
        correct += preds.eq(labels).sum().item()
        total += images.size(0)
    return total_loss / total, correct / total


# zdefiniowano funkcję ewaluującą model na zbiorze walidacyjnym
# metryka jest identyczna jak w helpers.calc_accuracy (średnie accuracy po klasach)
@torch.no_grad()
def evaluate(model, loader, device):
    model.eval()
    all_preds = []
    all_targets = []
    for images, labels in loader:
        images = images.to(device, non_blocking=True)
        outputs = model(images)
        _, preds = outputs.max(1)
        all_preds.append(preds.cpu().numpy())
        all_targets.append(labels.numpy())
    all_preds = np.concatenate(all_preds)
    all_targets = np.concatenate(all_targets)
    return calc_accuracy(all_preds, all_targets, n_classes=NUM_CLASSES)


# przeprowadzono trenowanie modelu, w każdej epoce ewaluując go na zbiorze walidacyjnym
# zapisano wagi modelu, który osiągnął najlepszą metrykę walidacyjną
best_val_acc = 0.0
for epoch in range(NUM_EPOCHS):
    train_loss, train_acc = train_one_epoch(model, train_loader, criterion, optimizer, device)
    val_acc = evaluate(model, val_loader, device)
    scheduler.step()
    current_lr = scheduler.get_last_lr()[0]

    improved = val_acc > best_val_acc
    if improved:
        best_val_acc = val_acc
        torch.save(model.state_dict(), BEST_MODEL_PATH)

    print(
        f"Epoka {epoch+1:3d}/{NUM_EPOCHS} | "
        f"TrainLoss: {train_loss:.4f} | TrainAcc: {train_acc:.4f} | "
        f"ValAcc: {val_acc:.4f} | BestVal: {best_val_acc:.4f} | "
        f"LR: {current_lr:.6f}" + ("  <-- zapisano" if improved else "")
    )


# wczytano wagi najlepszego modelu z punktu widzenia metryki walidacyjnej
model.load_state_dict(torch.load(BEST_MODEL_PATH, map_location=device))
print(f"Wczytano najlepszy model z val_acc = {best_val_acc:.4f}")


# wykonano predykcje na zbiorze testowym z wykorzystaniem uśrednienia logitów
# dla obrazu oryginalnego oraz odbitego poziomo (Test-Time Augmentation)
model.eval()
all_predictions = []
all_filenames = []
with torch.no_grad():
    for images, fnames in test_loader:
        images = images.to(device, non_blocking=True)
        outputs = model(images)
        outputs_flip = model(torch.flip(images, dims=[3]))
        avg_outputs = (outputs + outputs_flip) / 2.0
        _, preds = avg_outputs.max(1)
        all_predictions.extend(preds.cpu().numpy().tolist())
        all_filenames.extend(list(fnames))


# zapisano predykcje do pliku pred.csv w wymaganym formacie:
# dwie kolumny, bez nagłówka, nazwy plików identyczne jak w zbiorze testowym
df = pd.DataFrame({"filename": all_filenames, "class": all_predictions})
df.to_csv("pred.csv", index=False, header=False)
print(f"Zapisano {len(df)} predykcji do pliku pred.csv")