"""Execute the training notebook with this Python environment; save after every cell."""

import argparse
import os
from pathlib import Path

import nbformat
from nbclient import NotebookClient
from nbclient.exceptions import CellExecutionError

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--notebook", type=Path, default=ROOT / "notebooks/model_comparison.ipynb"
    )
    parser.add_argument(
        "--start-cell",
        type=int,
        default=0,
        help="Zero-based first cell to execute; earlier cells and outputs are preserved",
    )
    args = parser.parse_args()
    notebook = nbformat.read(args.notebook, as_version=4)
    if not 0 <= args.start_cell < len(notebook.cells):
        parser.error("--start-cell must identify a cell in the notebook")
    working = nbformat.v4.new_notebook(
        cells=notebook.cells[args.start_cell :], metadata=notebook.metadata.copy()
    )

    def save(**_):
        notebook.cells[args.start_cell :] = working.cells
        nbformat.write(notebook, args.notebook)

    def started(cell_index, **_):
        print(
            f"Executing cell {args.start_cell + cell_index + 1}/{len(notebook.cells)}",
            flush=True,
        )

    # PYTHONPATH makes the repository importable without changing the active API installation.
    os.environ["PYTHONPATH"] = str(ROOT / "apps/api")
    client = NotebookClient(
        working,
        timeout=None,
        kernel_name="python3",
        resources={"metadata": {"path": str(ROOT)}},
        on_cell_executed=save,
        on_cell_start=started,
    )
    # Override the kernel specification, so a global Jupyter install cannot select another Python.
    import sys

    client.create_kernel_manager()
    client.km.kernel_spec.argv = [
        sys.executable,
        "-m",
        "ipykernel_launcher",
        "-f",
        "{connection_file}",
    ]
    try:
        client.execute()
    except CellExecutionError:
        save()
        raise
    finally:
        save()
    print(f"Saved executed notebook: {args.notebook}", flush=True)


if __name__ == "__main__":
    main()
