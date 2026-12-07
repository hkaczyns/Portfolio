from __future__ import annotations

# Importy moduli do obslugi zmiennych srodowiskowych, losowosci i obliczen numerycznych
import os
import random
import numpy as np


# Ustawia ziarno losowosci dla wszystkich dostepnych bibliotek
def set_seed(seed: int) -> None:
    # Ziarno dla mechanizmu haszowania w Pythonie
    os.environ["PYTHONHASHSEED"] = str(seed)
    # Ziarno dla standardowego modulu random
    random.seed(seed)
    # Ziarno dla biblioteki NumPy
    np.random.seed(seed)

    try:
        import torch

        # Ziarno dla operacji na CPU
        torch.manual_seed(seed)
        # Ziarno dla wszystkich dostepnych urzadzen GPU
        torch.cuda.manual_seed_all(seed)
    except ImportError:
        pass

    # Ziarno dla biblioteki Transformers
    try:
        from transformers import set_seed as set_transformers_seed

        set_transformers_seed(seed)
    except ImportError:
        pass
