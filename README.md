<h1 align="center">📊 Sales Performance & Customer Insights Analysis Using SQL</h1>

<p align="center">
<img src="https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL">
<img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python">
<img src="https://img.shields.io/badge/pandas-150458?style=for-the-badge&logo=pandas&logoColor=white" alt="pandas">
<img src="https://img.shields.io/badge/Jupyter-F37626?style=for-the-badge&logo=jupyter&logoColor=white" alt="Jupyter">
</p>

<p align="center">End-to-end analysis of retail sales data using <b>Python</b> (data loading) and <b>MySQL</b> (analysis and reporting).</p>

| 💰 Total Sales | 👥 Buying Customers | 📦 Products Sold | 📈 Gross Margin |
|:---:|:---:|:---:|:---:|
| **29.35M** | **18,482** | **130** | **39.8%** |

## 🧭 Executive Summary

> **Growth came from volume, concentrated in one category.** Sales rose 179.8% in 2013 while average order value fell, and Bikes delivered about 91% of that increase.

| Signal | Finding | So what |
|:---:|---|---|
| 🟢 | 2013 orders grew from 3,269 to 21,287 | Demand expanded sharply |
| 🟡 | Average order value fell from 1,787 to 768 | Cross-selling could lift basket value |
| 🔴 | Bikes are 96.46% of sales | High dependence on one category |
| 🔵 | United States and Australia give 62.1% of sales | Two core markets to protect |
| 🟣 | VIPs are 8.7% of buyers and 35.9% of sales | Retention matters |

## 🎯 Business Questions
- How have sales changed year over year?
- Which categories and products drive revenue?
- Who are the most valuable customers?
- How can customers and products be segmented for decision-making?

## 🗂️ Dataset
| Table | Rows | Description |
|---|---|---|
| `sales` | 60,398 | Order lines: dates, quantity, price, sales amount |
| `customers` | 18,484 | Customer demographics |
| `products` | 295 | Category, subcategory, cost |

Period: December 2010 to January 2014. `sales` joins to `customers` on `customer_key` and to `products` on `product_key`.

## 🔗 Data Model and Workflow

```mermaid
erDiagram
    CUSTOMERS ||--o{ SALES : places
    PRODUCTS ||--o{ SALES : "appears in"
    CUSTOMERS { int customer_key PK }
    PRODUCTS { int product_key PK }
    SALES { string order_number
            int customer_key FK
            int product_key FK }
```

```mermaid
flowchart LR
    A[📄 CSV files]:::a --> B[🐍 Python loader]:::b --> C[(🛢️ MySQL)]:::c --> D[🔍 SQL analysis]:::d --> E[📊 Report views]:::e
    classDef a fill:#FDE68A,stroke:#F59E0B,color:#000
    classDef b fill:#BFDBFE,stroke:#3B82F6,color:#000
    classDef c fill:#A7F3D0,stroke:#10B981,color:#000
    classDef d fill:#DDD6FE,stroke:#7C3AED,color:#000
    classDef e fill:#FECACA,stroke:#EF4444,color:#000
```

## 🛠️ Tech Stack
Python (pandas, SQLAlchemy, PyMySQL), Jupyter Notebook, MySQL

**SQL concepts:** CTEs, window functions (`LAG`, running totals), joins, `CASE` segmentation, date functions, views

## 📁 Project Structure
| File | Purpose |
|---|---|
| `01_load_data_to_mysql.ipynb` | Loads the CSV files into MySQL |
| `eda_analysis.sql` | Trends, product performance, category share, segmentation |
| `customer_report.sql` | Customer-level KPI view |
| `product_report.sql` | Product-level KPI view |
| `extra_insights.sql` | Growth drivers, country share, top products |
| `Datasets/` | Source CSV files |
| `assets/` | Charts used in this README |

## 🔑 Key Results

### 📅 Yearly Sales

<p align="center"><img src="assets/yearly_sales.png" alt="Yearly sales" width="820"></p>
<p align="center"><img src="assets/monthly_trend.png" alt="Monthly sales trend" width="820"></p>

| Year | Sales | Note |
|---|---|---|
| 2010 | 43,419 | Partial year (December only) |
| 2011 | 7,075,088 | |
| 2012 | 5,842,231 | 17.4% lower than 2011 |
| 2013 | 16,344,878 | 179.8% higher than 2012 |
| 2014 | 45,642 | Partial year (January only) |

### 🔍 What Drove 2013 Growth?

| Metric | 2012 | 2013 | Change |
|---|---:|---:|---:|
| Orders | 3,269 | 21,287 | 🔼 551% |
| Buying customers | 3,255 | 17,427 | 🔼 435% |
| Average order value | 1,787 | 768 | 🔽 57% |
| Bikes sales | 5.84M | 15.35M | 🔼 163% |
| Accessories and Clothing sales | 2,788 | 0.99M | 🔼 from a very small base |

**Insight:** growth came from many more orders and customers, not from bigger orders. The wider mix of low-value items in 2013 likely contributes to the lower average, though this analysis does not isolate that effect.

### 🌍 Sales by Country

<p align="center"><img src="assets/country_sales.png" alt="Sales by country" width="820"></p>

**Insight:** the United States (31.2%) and Australia (30.9%) lead. 0.8% of sales have no country recorded.

### 👥 Customer Segments

<p align="center"><img src="assets/customer_segments.png" alt="Customer segments" width="820"></p>

| Segment | Definition | Customers | Share of sales |
|---|---|---|---|
| VIP | 12+ months, spend above 5,000 | 1,617 | 35.9% |
| Regular | 12+ months, spend up to 5,000 | 2,039 | 23.9% |
| New | Under 12 months | 14,826 | 40.2% |

### 🚲 Products and Categories

<p align="center"><img src="assets/category_share.png" alt="Category share" width="820"></p>
<p align="center"><img src="assets/top_products.png" alt="Top 10 products" width="820"></p>

- Bikes generate **96.46%** of sales; Accessories 2.38% and Clothing 1.16%.
- **66 High-Performer products** (sales above 50,000) account for **94.2%** of sales.
- Gross profit margin, based on product cost, is **39.8%**.

## 💡 Recommendations
- **Protect VIP customers:** under 9% of buyers bring about 36% of sales, so prioritise retention offers.
- **Develop newer customers:** track how many move into Regular and VIP over time.
- **Reduce category risk:** test bundling Accessories and Clothing with Bike purchases.
- **Lift order value:** test add-on offers at checkout and track average order value.
- **Focus inventory:** prioritise availability of High-Performer products.

## 🚀 How to Run
1. Install the libraries: `pip install pandas sqlalchemy pymysql notebook`
2. Start MySQL Server.
3. In the notebook, set `FOLDER` to your `Datasets` path and run all cells. Enter your MySQL password when asked.
4. In MySQL Workbench, select the `sales_analytics` database, then run the four SQL files.

## ⚠️ Assumptions and Limitations
- Rows without an order date (19) are excluded.
- Age and recency are measured as of the last order date in the data.
- Partial years (2010, 2014) should not be compared with full years.
- Recommendations are hypotheses from descriptive analysis and have not been tested.

## 👤 Author
**Ranjan Sah**
[LinkedIn](www.linkedin.com/in/ranjan-sah) | [Email](Ranjansah8379@gmail.com)
