import pandas as pd

def load_city_performance():
    from pathlib import Path
    return pd.read_csv(Path(__file__).parent / "city_performance.csv")


def get_business_summary():
    df = load_city_performance()

    total_orders = df["total_orders"].sum()
    delivered = df["delivered_orders"].sum()
    cancelled = df["cancelled_orders"].sum()
    total_gmv = df["total_gmv"].sum()

    summary = {
        "Total Orders": int(total_orders),
        "Delivered Orders": int(delivered),
        "Cancelled Orders": int(cancelled),
        "Total GMV": round(float(total_gmv), 2),
        "Cancellation Rate": (
            cancelled / total_orders * 100
        ) if total_orders else 0
    }

    return df, summary