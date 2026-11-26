"""
Extract & Load: Neon (PostgreSQL) -> BigQuery

Ten skrypt jest uruchamiany przez GitHub Actions (patrz .github/workflows/load.yml).
Zmienne środowiskowe (NEON_CONNECTION_STRING, BQ_PROJECT_ID, BQ_DATASET)
są ustawiane w kroku workflow, na podstawie GitHub Secrets.
"""

import os
import psycopg2
import pandas as pd
from google.cloud import bigquery

# ============================================================
# KONFIGURACJA -- lista tabel do załadowania
# ============================================================

NEON_CONNECTION_STRING = os.environ["NEON_CONNECTION_STRING"]
BQ_PROJECT_ID = os.environ["BQ_PROJECT_ID"]
BQ_DATASET = os.environ["BQ_DATASET"]

TABLES_CONFIG = [
    {
        "source_table": "shipments",
        "bq_table": "shipments",
        "load_mode": "incremental",
        "incremental_column": "updated_at",
    },
    {
        "source_table": "shipment_events",
        "bq_table": "shipment_events",
        "load_mode": "incremental",
        "incremental_column": "created_at",  # zweryfikuj nazwę kolumny w Neon
    },
    {
        "source_table": "branches",
        "bq_table": "branches",
        "load_mode": "full_refresh",
        "incremental_column": None,
    },
    {
        "source_table": "couriers",
        "bq_table": "couriers",
        "load_mode": "full_refresh",
        "incremental_column": None,
    },
    {
        "source_table": "customers",
        "bq_table": "customers",
        "load_mode": "full_refresh",
        "incremental_column": None,
    },
    {
        "source_table": "shipment_statuses",
        "bq_table": "shipment_statuses",
        "load_mode": "full_refresh",
        "incremental_column": None,
    },
]

# ============================================================
# LOGIKA
# ============================================================


def get_last_loaded_timestamp(
    bq_client: bigquery.Client, table_ref: str, incremental_column: str
):
    """Odczytuje maksymalny timestamp już obecny w tabeli docelowej BigQuery.

    Używane tylko w trybie incremental -- pozwala wyciągnąć z Neon
    wyłącznie wiersze nowsze niż to, co już wcześniej załadowano.
    Jeśli tabela w BigQuery jeszcze nie istnieje, zwraca None.
    """
    query = f"SELECT MAX({incremental_column}) AS max_ts FROM `{table_ref}`"
    try:
        result = bq_client.query(query).result()
        row = next(iter(result))
        return row.max_ts
    except Exception:
        return None


def extract_from_neon(
    source_table: str,
    mode: str,
    incremental_column: str | None = None,
    last_ts=None,
) -> pd.DataFrame:
    """Łączy się z bazą Neon i wyciąga dane z podanej tabeli źródłowej."""
    conn = psycopg2.connect(NEON_CONNECTION_STRING)
    try:
        if mode == "incremental" and last_ts is not None and incremental_column:
            query = f"SELECT * FROM {source_table} WHERE {incremental_column} > %s"
            df = pd.read_sql(query, conn, params=(last_ts,))
        else:
            query = f"SELECT * FROM {source_table}"
            df = pd.read_sql(query, conn)
    finally:
        conn.close()
    return df


def load_to_bigquery(
    bq_client: bigquery.Client, df: pd.DataFrame, table_ref: str, mode: str
):
    """Ładuje DataFrame do BigQuery.

    full_refresh -> WRITE_TRUNCATE (nadpisuje całą tabelę)
    incremental  -> WRITE_APPEND   (dopisuje nowe wiersze)
    """
    write_disposition = (
        bigquery.WriteDisposition.WRITE_TRUNCATE
        if mode == "full_refresh"
        else bigquery.WriteDisposition.WRITE_APPEND
    )
    job_config = bigquery.LoadJobConfig(write_disposition=write_disposition)
    job = bq_client.load_table_from_dataframe(df, table_ref, job_config=job_config)
    job.result()  # czeka na zakończenie load jobu
    return job


def main():
    bq_client = bigquery.Client()

    for cfg in TABLES_CONFIG:
        src = cfg["source_table"]
        bq_tbl = cfg["bq_table"]
        mode = cfg["load_mode"]
        inc_col = cfg["incremental_column"]
        table_ref = f"{BQ_PROJECT_ID}.{BQ_DATASET}.{bq_tbl}"

        print(f"\n--- Przetwarzanie tabeli: {src} -> {table_ref} ({mode}) ---")

        last_ts = None
        if mode == "incremental":
            last_ts = get_last_loaded_timestamp(bq_client, table_ref, inc_col)
            print(f"Ostatni załadowany timestamp w BigQuery: {last_ts}")

        df = extract_from_neon(src, mode, inc_col, last_ts)
        print(f"Wyciągnięto {len(df)} wierszy z Neon")

        if df.empty:
            print("Brak nowych danych do załadowania -- pomijam.")
            continue

        job = load_to_bigquery(bq_client, df, table_ref, mode)
        print(f"Załadowano {job.output_rows} wierszy do {table_ref}")


if __name__ == "__main__":
    main()