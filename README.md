# E-Commerce Performance Analysis

### Revenue, Customer Satisfaction & Delivery Insights - Brazilian Marketplace

> An end-to-end data analysis project exploring 100,000+ real e-commerce orders to uncover actionable business insights about revenue drivers, customer satisfaction patterns, delivery bottlenecks, and customer segmentation.

---

## Project Overview

This project simulates a real-world business analysis engagement for a Brazilian e-commerce marketplace. Using a dataset of 100K+ orders across 9 relational tables, the analysis answers critical business questions:

- **Which product categories and regions drive the most revenue?**
- **What causes customer dissatisfaction, and how much does late delivery cost us?**
- **Where are the logistics bottlenecks, and which states need investment?**
- **How can we segment customers for targeted marketing?**

The analysis pipeline covers **data cleaning > exploratory analysis > statistical testing > customer segmentation > SQL business queries > interactive dashboard design**.

---

## Dataset

**Source**: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)

| Table | Records | Description |
|---|---|---|
| Orders | 99,441 | Core order data with timestamps and status |
| Order Items | 112,650 | Items per order with prices and freight |
| Payments | 103,886 | Payment methods, installments, values |
| Reviews | 99,224 | Customer review scores and comments |
| Products | 32,951 | Product categories and attributes |
| Customers | 99,441 | Customer demographics and location |
| Sellers | 3,095 | Seller info and location |
| Geolocation | 1M+ | Zip code to lat/lng mapping |

**Time period**: September 2016 - September 2018

---

## Key Findings

### Revenue Insights
- Monthly revenue grew consistently throughout 2017-2018, with **seasonal peaks around November (Black Friday)**.
- The **top 5 product categories** (health & beauty, watches, bed/bath/table, sports, computers) drive the majority of revenue.
- **Sao Paulo alone accounts for ~40% of total orders**, followed by Rio de Janeiro and Minas Gerais.

### Customer Satisfaction
- Overall satisfaction is high: **~57% of reviews are 5 stars** (avg: 4.09/5).
- **Late deliveries are the #1 driver of dissatisfaction**: on-time orders avg ~4.3/5 vs ~2.5/5 for late orders.
- Statistically confirmed via **Mann-Whitney U test** (p < 0.001, medium effect size).

### Delivery Performance
- **~93% of orders are delivered on time**, but regional disparities are stark.
- Northern states (AC, AP, AM) experience **>15% late delivery rates** vs <5% for Sao Paulo.
- Most orders arrive **8 days before the estimated date**, suggesting overly conservative estimates.

### Payment Behavior
- **74% of payments are via credit card**, with an average of 3-4 installments.
- Higher-value orders use more installments (up to 10-12x), highlighting price sensitivity.

### Customer Segmentation (RFM)
- **Extremely low repeat purchase rate** (~3%) - critical retention opportunity.
- RFM analysis identified actionable segments: Champions, At Risk, Lost customers.

### Strategic Recommendations

| Priority | Action | Expected Impact |
|---|---|---|
| HIGH | Launch post-purchase loyalty program | Increase repeat rate from 3% to 10% |
| HIGH | Improve delivery estimates for remote regions | Reduce 1-star reviews by ~20% |
| MEDIUM | Re-engagement campaign for "At Risk" customers | Recover ~5% of churning customers |
| MEDIUM | Invest in Northern logistics partnerships | Reduce late rate from 15% to 8% |
| LOW | Expand installment options to 12x | Increase AOV by ~10% |

---

## Dashboard Preview

> Power BI dashboard covering Executive Overview with KPIs, revenue trends, and category breakdown.

![Executive Overview](dashboards/page1_executive_overview.png)

---

## Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Data Processing** | Python (pandas, numpy) | Cleaning, transformation, feature engineering |
| **Analysis** | Jupyter Notebook | EDA, statistical tests, RFM segmentation |
| **Visualization** | matplotlib, seaborn | 15+ analytical charts |
| **Database** | SQLite | Relational data storage with star schema |
| **SQL** | 10 business queries | Revenue, delivery, satisfaction, segmentation |
| **Dashboard** | Power BI | Interactive executive dashboard |
| **Statistics** | scipy (Mann-Whitney U) | Hypothesis testing on delivery impact |

---

## How to Reproduce

### Prerequisites
- Python 3.9+
- Kaggle account (to download the dataset)

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/ecommerce-analysis.git
cd ecommerce-analysis

# 2. Create virtual environment
python -m venv venv
source venv/bin/activate   # Linux/Mac
venv\Scripts\activate      # Windows

# 3. Install dependencies
pip install -r requirements.txt

# 4. Download the dataset from Kaggle
#    https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
#    Extract all CSV files into data/raw/

# 5. Load data into SQLite
python scripts/load_to_sqlite.py

# 6. Run SQL queries
python scripts/run_queries.py

# 7. Open the Jupyter notebook
jupyter notebook notebooks/01_eda_and_analysis.ipynb
```

### Project Structure
```
├── data/
│   ├── raw/                    # Original CSVs (not tracked in git)
│   └── processed/              # Cleaned CSVs (not tracked in git)
├── notebooks/
│   └── 01_eda_and_analysis.ipynb
├── sql/
│   ├── schema.sql              # Database schema (star schema)
│   ├── 01_revenue_by_category.sql
│   ├── 02_monthly_revenue_trend.sql
│   ├── 03_delivery_performance.sql
│   ├── 04_top_sellers.sql
│   ├── 05_payment_analysis.sql
│   ├── 06_customer_satisfaction.sql
│   ├── 07_repeat_customers.sql
│   ├── 08_regional_analysis.sql
│   ├── 09_order_cancellation.sql
│   └── 10_rfm_segmentation.sql
├── scripts/
│   ├── load_to_sqlite.py       # ETL: CSV to SQLite
│   └── run_queries.py          # Execute all SQL queries
├── dashboards/
│   └── powerbi_blueprint.md    # Dashboard specifications
├── outputs/
│   ├── figures/                # EDA charts (PNG)
│   └── query_results/          # SQL outputs (CSV)
├── .gitignore
├── requirements.txt
├── LICENSE
└── README.md
```

---

## Future Improvements

- [ ] Add NLP sentiment analysis on review comments (Portuguese)
- [ ] Build a delivery delay prediction model (Random Forest / XGBoost)
- [ ] Create a Streamlit web app for interactive exploration
- [ ] Integrate the Marketing Funnel dataset for acquisition analysis
- [ ] Add geographic visualizations with Folium maps

---

## License

This project is licensed under the MIT License - see [LICENSE](LICENSE) for details.

Dataset: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (Olist)
