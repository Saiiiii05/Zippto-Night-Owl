
import pandas as pd
from database import get_engine

def load_city_performance():
    engine = get_engine()

    query = """
        SELECT
            city,
            COUNT(*) AS total_orders,
            COUNT(*) FILTER (
                WHERE status = 'DELIVERED'
            ) AS delivered_orders,
            COUNT(*) FILTER (
                WHERE status = 'CANCELLED'
            ) AS cancelled_orders,
            ROUND(
                SUM(gmv) FILTER (
                    WHERE status = 'DELIVERED'
                )::numeric, 2
            ) AS total_gmv,
            ROUND(
                AVG(delivered_minutes) FILTER (
                    WHERE status = 'DELIVERED'
                )::numeric, 2
            ) AS avg_delivery_minutes
        FROM zippto_clean.orders_final
        GROUP BY city
        ORDER BY total_gmv DESC;
    """

    return pd.read_sql(query, engine)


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
        "Cancellation Rate": round(
            cancelled / total_orders * 100, 2
        ) if total_orders else 0
    }

    return df, summary
