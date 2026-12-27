
import streamlit as st
from analytics import get_business_summary

st.set_page_config(
    page_title="Zippto Night Owl",
    page_icon="🌙",
    layout="wide"
)

st.title("🌙 ZIPPTO NIGHT OWL")
st.subheader("Python-Powered Business Intelligence Dashboard")

try:
    df, summary = get_business_summary()

    # KPI CARDS
    st.markdown("## Business Overview")

    c1, c2, c3, c4 = st.columns(4)

    c1.metric("Total Orders", f"{summary['Total Orders']:,}")
    c2.metric("Delivered Orders", f"{summary['Delivered Orders']:,}")
    c3.metric("Total GMV", f"₹{summary['Total GMV']/1000000:.2f}M")
    c4.metric("Cancellation Rate", f"{summary['Cancellation Rate']:.2f}%")

    st.divider()

    # CITY ANALYSIS
    st.markdown("## City Performance")

    col1, col2 = st.columns(2)

    with col1:
        st.markdown("### GMV by City")
        st.bar_chart(df.set_index("city")["total_gmv"])

    with col2:
        st.markdown("### Orders by City")
        st.bar_chart(
            df.set_index("city")[
                ["delivered_orders", "cancelled_orders"]
            ]
        )

    st.markdown("### Detailed Performance")
    st.dataframe(df, use_container_width=True)

    st.divider()

    # RULE-BASED BUSINESS ASSISTANT
    st.markdown("## 🤖 Zippto Business Assistant")

    question = st.selectbox(
        "Choose a business question",
        [
            "Which city generates the highest GMV?",
            "Which city has the highest order volume?",
            "What is the overall cancellation rate?",
            "Which city has the lowest average delivery time?",
            "Give me a business performance summary."
        ]
    )

    if st.button("Generate Business Insight"):
        highest_gmv = df.loc[df["total_gmv"].idxmax()]
        highest_orders = df.loc[df["total_orders"].idxmax()]
        fastest_city = df.loc[df["avg_delivery_minutes"].idxmin()]

        if question == "Which city generates the highest GMV?":
            st.success(
                f"{highest_gmv['city']} generates the highest GMV "
                f"at ₹{highest_gmv['total_gmv']:,.2f}."
            )

        elif question == "Which city has the highest order volume?":
            st.success(
                f"{highest_orders['city']} has the highest order volume "
                f"with {highest_orders['total_orders']:,} orders."
            )

        elif question == "What is the overall cancellation rate?":
            st.info(
                f"The overall cancellation rate is "
                f"{summary['Cancellation Rate']:.2f}%."
            )

        elif question == "Which city has the lowest average delivery time?":
            st.success(
                f"{fastest_city['city']} has the lowest average delivery "
                f"time at {fastest_city['avg_delivery_minutes']:.2f} minutes."
            )

        else:
            st.write(
                f"""
                - Total orders: {summary['Total Orders']:,}
                - Delivered orders: {summary['Delivered Orders']:,}
                - Cancelled orders: {summary['Cancelled Orders']:,}
                - Total GMV: ₹{summary['Total GMV']:,.2f}
                - Cancellation rate: {summary['Cancellation Rate']:.2f}%

                **Business insight:** {highest_gmv['city']} is the
                highest-GMV city. Focus on maintaining its performance
                while improving operations in other cities.
                """
            )

except Exception as error:
    st.error(f"Unable to load dashboard: {error}")
