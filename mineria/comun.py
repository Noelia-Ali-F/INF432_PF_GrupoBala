"""Lectura de Oro y persistencia atómica por ejecución."""
import json
import sys
from pathlib import Path
from uuid import uuid4

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "etl"))
from cargar import connect

EVIDENCE = ROOT / "docs" / "evidencias"
SEED = 432
HORIZON = 13


def read(query, params=()):
    with connect() as db:
        result = db.cursor().execute(query, params)
        return pd.DataFrame.from_records(
            [tuple(row) for row in result], columns=[col[0] for col in result.description]
        )


def series():
    data = read("SELECT ds,y FROM gold.vw_serie_semanal ORDER BY ds")
    data["ds"] = pd.to_datetime(data["ds"])
    data["y"] = data["y"].astype(float)
    if len(data) < 120 or not data["ds"].diff().dropna().eq(pd.Timedelta(weeks=1)).all():
        raise ValueError("La serie semanal carece de continuidad o historia para validar.")
    return data, data.iloc[:-HORIZON].copy(), data.iloc[-HORIZON:].copy()


def errors(y, forecast):
    y, forecast = np.asarray(y), np.asarray(forecast)
    nonzero = y != 0
    return {
        "rmse": float(np.sqrt(np.mean((y - forecast) ** 2))),
        "mape_pct": float(100 * np.mean(np.abs((y[nonzero] - forecast[nonzero]) / y[nonzero]))),
        "mape_ceros_excluidos": float((~nonzero).sum()),
    }


def save(model, configuration, metrics, insert, rows):
    run_id = str(uuid4())
    with connect() as db:
        cursor = db.cursor()
        cursor.execute("INSERT gold.modelo_run(run_id,modelo,configuracion) VALUES(?,?,?)",
                       run_id, model, json.dumps(configuration, default=str))
        numeric = [(run_id, key, float(value)) for key, value in metrics.items() if np.isfinite(value)]
        cursor.fast_executemany = True
        if numeric:
            cursor.executemany("INSERT gold.modelo_metrica VALUES(?,?,?)", numeric)
        cursor.executemany(insert, [(run_id, *row) for row in rows])
    print(f"{model}: {run_id}")
    return run_id


def forecast_rows(stage, dates, estimated, bounds, actual=None):
    observed = [None] * len(estimated) if actual is None else actual
    return [
        (stage, pd.Timestamp(date).date(), None if y is None else float(y), float(mean),
         None if low is None else float(low), None if high is None else float(high))
        for date, mean, (low, high), y in zip(dates, estimated, bounds, observed, strict=True)
    ]


FORECAST_INSERT = "INSERT gold.pronostico VALUES(?,?,?,?,?,?,?)"
