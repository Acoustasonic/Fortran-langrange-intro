"""Fit the coordinate remapper coefficients used by v3.

This intentionally stays small: it fits a linear coordinate-feature model to a
synthetic SST field. A research version could replace this with a PyTorch PINN
that adds PDE residual, smoothness, and conservation losses.
"""

from __future__ import annotations

import numpy as np
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def features(lon: np.ndarray, lat: np.ndarray) -> np.ndarray:
    lon_norm = lon / (2.0 * np.pi)
    lat_norm = (lat + 0.5 * np.pi) / np.pi
    return np.column_stack(
        [
            np.ones_like(lon),
            np.sin(lat),
            np.cos(lon),
            np.sin(lat) * np.cos(lon),
            np.cos(2.0 * lat),
            np.sin(lon) * np.cos(lat),
            lon_norm * lat_norm,
        ]
    )


def synthetic_sst(lon: np.ndarray, lat: np.ndarray) -> np.ndarray:
    return 300.0 + 2.5 * np.sin(lat) * np.cos(lon) + 0.8 * np.cos(2.0 * lat)


def main() -> None:
    nlon, nlat = 64, 32
    lon = (np.arange(nlon) + 0.5) * 2.0 * np.pi / nlon
    lat = -0.5 * np.pi + (np.arange(nlat) + 0.5) * np.pi / nlat
    lon2, lat2 = np.meshgrid(lon, lat, indexing="ij")

    x = features(lon2.ravel(), lat2.ravel())
    y = synthetic_sst(lon2.ravel(), lat2.ravel())
    coeff, *_ = np.linalg.lstsq(x, y, rcond=None)

    out = ROOT / "data" / "neural_weights.txt"
    lines = [
        "# n_features followed by coefficients.",
        "# Features: 1, sin(lat), cos(lon), sin(lat)*cos(lon), cos(2*lat), sin(lon)*cos(lat), lon_norm*lat_norm",
        str(len(coeff)),
    ]
    lines.extend(f"{c:.16g}" for c in coeff)
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"wrote {out}")


if __name__ == "__main__":
    main()

