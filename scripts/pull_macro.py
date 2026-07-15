"""Pull macro deflators: UK CPI (ONS) and Euro-area/DE HICP + FX rates (ECB).

Enables real-terms pricing analysis. Outputs CSVs into data/raw/macro/.
"""
import sys
from pathlib import Path

import requests

OUT = Path(__file__).resolve().parent.parent / "data" / "raw" / "macro"
OUT.mkdir(parents=True, exist_ok=True)

PULLS = {
    # UK CPI all items index (D7BT), monthly, from ONS
    "uk_cpi.csv": ("https://www.ons.gov.uk/generator?format=csv"
                   "&uri=/economy/inflationandpriceindices/timeseries/d7bt/mm23"),
    # Germany HICP overall index, monthly, from ECB data portal
    "de_hicp.csv": ("https://data-api.ecb.europa.eu/service/data/ICP/"
                    "M.DE.N.000000.4.INX?format=csvdata&startPeriod=2015-01"),
    # FX: GBP and PLN per EUR, monthly averages
    "fx_gbp_eur.csv": ("https://data-api.ecb.europa.eu/service/data/EXR/"
                       "M.GBP.EUR.SP00.A?format=csvdata&startPeriod=2015-01"),
    "fx_pln_eur.csv": ("https://data-api.ecb.europa.eu/service/data/EXR/"
                       "M.PLN.EUR.SP00.A?format=csvdata&startPeriod=2015-01"),
    "fx_usd_eur.csv": ("https://data-api.ecb.europa.eu/service/data/EXR/"
                       "M.USD.EUR.SP00.A?format=csvdata&startPeriod=2015-01"),
}


def main() -> int:
    failures = 0
    for name, url in PULLS.items():
        path = OUT / name
        try:
            r = requests.get(url, timeout=60, headers={"User-Agent": "Mozilla/5.0"})
            r.raise_for_status()
            path.write_bytes(r.content)
            print(f"OK {name}: {path.stat().st_size} bytes")
        except Exception as e:  # noqa: BLE001
            failures += 1
            print(f"FAIL {name}: {e}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
