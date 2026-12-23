import sys
from pathlib import Path

project_root = Path(__file__).resolve().parent.parent
dags_path = project_root / "dags"
if dags_path.exists():
    sys.path.insert(0, str(dags_path))
