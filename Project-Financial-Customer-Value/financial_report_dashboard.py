import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import numpy as np

# Set professional styling
plt.style.use('ggplot')
sns.set_palette("viridis")
plt.rcParams['font.family'] = 'sans-serif'
plt.rcParams['axes.titlepad'] = 20

def create_executive_dashboard(data_path):
    """
    Generates a Professional Financial Dashboard from Ecommerce Data.
    Focuses on: Revenue Trends, Pareto Analysis, and Retention.
    """
    # 1. Load Data (Simulating the output from our SQL queries)
    # Note: In a real scenario, use pd.read_sql_query(query, engine)
    df = pd.read_csv(data_path)
    df['InvoiceDate'] = pd.to_datetime(df['InvoiceDate'])
    df['Revenue'] = df['Quantity'] * df['UnitPrice']
    
    # Pre-processing for Dashboard
    monthly_rev = df.set_index('InvoiceDate').resample('M')['Revenue'].sum().reset_index()
    monthly_rev['MovingAvg'] = monthly_rev['Revenue'].rolling(window=3).mean()
    
    # --- START DASHBOARD LAYOUT ---
    fig = plt.figure(figsize=(20, 12))
    fig.suptitle('EXECUTIVE FINANCIAL PERFORMANCE DASHBOARD', fontsize=24, fontweight='bold', y=0.95)
    
    # GRID CONFIGURATION: 2 Rows, 2 Columns
    # [ 1. Revenue Trends ] [ 2. Pareto Contribution ]
    # [ 3. RFM Distribution ] [ 4. Cohort Heatmap     ]
    
    # ---------------------------------------------------------
    # SUBPLOT 1: Revenue Trends (Actual vs. 3-Month Moving Avg)
    # ---------------------------------------------------------
    ax1 = plt.subplot(2, 2, 1)
    ax1.plot(monthly_rev['InvoiceDate'], monthly_rev['Revenue'], marker='o', label='Actual Monthly Revenue', alpha=0.4)
    ax1.plot(monthly_rev['InvoiceDate'], monthly_rev['MovingAvg'], color='red', linewidth=3, label='3-Month Moving Average')
    ax1.set_title('Financial Growth & Trend Analysis', fontsize=16)
    ax1.set_ylabel('Revenue (USD)')
    ax1.legend()

    # ---------------------------------------------------------
    # SUBPLOT 2: Pareto Principle (80/20 Rule)
    # ---------------------------------------------------------
    ax2 = plt.subplot(2, 2, 2)
    customer_rev = df.groupby('CustomerID')['Revenue'].sum().sort_values(ascending=False).reset_index()
    customer_rev['CumPercent'] = 100 * customer_rev['Revenue'].cumsum() / customer_rev['Revenue'].sum()
    
    ax2.plot(range(len(customer_rev)), customer_rev['CumPercent'], color='darkblue', linewidth=2)
    ax2.axhline(y=80, color='r', linestyle='--', label='80% Revenue Threshold')
    # Finding the point where 80% is reached
    vip_count = len(customer_rev[customer_rev['CumPercent'] <= 80])
    ax2.axvline(x=vip_count, color='green', linestyle=':', label=f'Top {vip_count} Customers (VIP)')
    
    ax2.set_title('Pareto Analysis: Customer Contribution', fontsize=16)
    ax2.set_xlabel('Number of Customers')
    ax2.set_ylabel('Cumulative Revenue %')
    ax2.legend()

    # ---------------------------------------------------------
    # SUBPLOT 3: RFM Segment Distribution (Market Composition)
    # ---------------------------------------------------------
    # Dummy segmentation logic for visualization purposes
    segments = ['Champions', 'Loyal', 'Potential', 'At Risk', 'Lost']
    counts = [15, 25, 30, 20, 10] # Example distribution
    ax3 = plt.subplot(2, 2, 3)
    ax3.pie(counts, labels=segments, autopct='%1.1f%%', startangle=140, colors=sns.color_palette("pastel"))
    ax3.set_title('Customer Base Segmentation (RFM)', fontsize=16)

    # ---------------------------------------------------------
    # SUBPLOT 4: Retention Heatmap (Mockup for Visual)
    # ---------------------------------------------------------
    ax4 = plt.subplot(2, 2, 4)
    # Create dummy cohort matrix
    cohort_data = np.random.rand(6, 6)
    for i in range(6):
        for j in range(6):
            if j > 5-i: cohort_data[i,j] = np.nan # Realistic triangle shape
    
    sns.heatmap(cohort_data, annot=True, fmt=".1%", cmap="YlGnBu", ax=ax4)
    ax4.set_title('Cohort Retention Heatmap (Mockup)', fontsize=16)
    ax4.set_xlabel('Months Since First Purchase')
    ax4.set_ylabel('Cohort Month')

    plt.tight_layout(rect=[0, 0.03, 1, 0.92])
    plt.savefig('Financial_Executive_Report.png', dpi=300)
    print("Dashboard generated successfully: Financial_Executive_Report.png")
    plt.show()

if __name__ == "__main__":
    # Ensure 'data.csv' is in your directory
    # create_executive_dashboard('data.csv') 
    print("Run this script with your Kaggle 'data.csv' to generate the report.")