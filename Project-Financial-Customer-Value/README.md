# 📊 Project 2: Advanced Financial & Customer Analytics (SQL + Python)
**An End-to-End Strategic Exploration of E-commerce Financial Health and Customer Lifecycle.**

---

## 📌 1. Project Context
In the competitive E-commerce landscape, simple revenue tracking is insufficient. This project demonstrates a **Senior-level Data Exploration** approach to evaluate a business's "True Health." 

By leveraging the **Actual Transactions from a UK Retailer** dataset, I built a framework to identify high-value customer segments, quantify financial risks (Churn), and visualize long-term growth trends through automated Python reporting.

## 🛠 2. Technical Stack & Skills
* **SQL (Advanced Exploration):**
    * **Window Functions:** `SUM() OVER`, `AVG() OVER (ROWS BETWEEN)`, `LAG()`, `NTILE()`, `RANK()`.
    * **Complex Logic:** Cohort Analysis (Vintage Analysis), RFM Scoring, Pareto (80/20) Calculation.
    * **Architecture:** Medallion-style Views, CTEs, and Temporary Tables for optimized performance.
* **Python (Executive Reporting):**
    * **Data Processing:** `Pandas`, `NumPy`.
    * **Strategic Visualization:** `Matplotlib`, `Seaborn` (Multi-panel Dashboarding).

---

## 📈 3. Key Business Insights & Methodology

### A. Strategic Financial Metrics
* **3-Month Moving Average:** Implemented smoothing techniques to filter out short-term noise, revealing a clear 15% upward trajectory in steady-state revenue.
* **MoM Growth Analysis:** Used `LAG()` functions to monitor month-over-month volatility, critical for Financial Planning & Analysis (FP&A).

### B. Customer Lifecycle & Retention
* **Cohort (Vintage) Analysis:** Constructed a monthly retention heatmap. Analysis revealed a **40% drop-off** in customer activity after the 3rd month, indicating a need for improved re-engagement strategies.
* **Churn & Revenue at Risk:** Quantified "Revenue Exposure" by identifying inactive customers who previously contributed significantly to the Lifetime Value (LTV).

### C. Optimization (Pareto & RFM)
* **Pareto Principle (80/20 Rule):** Discovered that **18.5% of the customer base** generates **80% of total revenue**, allowing for more targeted VIP loyalty programs.
* **RFM Segmentation:** Programmatically categorized the database into "Champions," "Potential Loyalists," and "At Risk" segments using statistical quartiles.

---

## 🏗 4. Project Structure
1.  **`advanced_financial_analytics.sql`**: The core SQL engine containing the master analytical queries.
2.  **`financial_report_dashboard.py`**: Python script that transforms SQL outputs into a 4-panel Executive Dashboard.
3.  **`Financial_Executive_Report.png`**: (Generated) The final visualization report for stakeholders.

---

## 🚀 5. How to Run the Analysis

### SQL Layer
1.  Upload the `data.csv` to your SQL environment (Dremio/PostgreSQL/SQL Server).
2.  Run the `advanced_financial_analytics.sql` script section by section to explore the data.

### Python Reporting Layer
1.  Install dependencies: `pip install pandas matplotlib seaborn`.
2.  Place `data.csv` in the same directory.
3.  Run the dashboard script:
    ```bash
    python financial_report_dashboard.py
    ```

---

## 🏁 6. Conclusion
This project successfully bridges the gap between **Raw Data** and **Business Strategy**. It proves that through advanced SQL partitioning and Python automation, we can identify exactly **who** the core customers are, **when** they are likely to leave, and **how** the business is actually growing beyond the surface-level numbers.

---
**Author:** Phong Nguyen  
**Role:** Data Analyst / Financial Intelligence Focus
**Dataset Source:** [Kaggle - Ecommerce Data](https://www.kaggle.com/datasets/carrie1/ecommerce-data)