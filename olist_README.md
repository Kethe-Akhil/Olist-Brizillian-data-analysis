
# Brazilian E-Commerce Business Analysis | Olist

## Project Overview

This project presents an end-to-end business analysis of the Brazilian E-Commerce Public Dataset by Olist. The objective is to explore e-commerce operations, understand customer purchasing behaviour, evaluate sales performance, and identify business trends using SQL Server, Microsoft Excel, and Power BI.

The project combines data extraction, data cleaning, exploratory analysis, business-focused SQL queries, spreadsheet analysis, and interactive dashboard development to transform raw e-commerce data into meaningful business insights.

## Business Objectives

- Analyse overall sales performance and order trends.
- Understand customer purchasing patterns and repeat purchase behaviour.
- Identify valuable customer segments using RFM analysis.
- Evaluate customer retention through cohort analysis.
- Compare product categories based on sales and demand.
- Measure seller performance and sales contribution.
- Analyse payment methods, payment values, and instalment patterns.
- Evaluate delivery timelines and order fulfilment performance.
- Present key business metrics through interactive Power BI dashboards.
- Apply statistical analysis to investigate relationships between business variables.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| Microsoft SQL Server | Data storage, querying, and analysis |
| SQL Server Management Studio (SSMS) | SQL development and execution |
| Microsoft Excel | Data cleaning, formulas, PivotTables, charts, and exploratory analysis |
| Power BI | Interactive dashboards and business reporting |
| DAX | Measures, calculated metrics, and analytical calculations |
| Power Query | Data transformation and preparation |

## Dataset

**Brazilian E-Commerce Public Dataset by Olist**

The dataset contains information about orders, customers, order items, payments, products, sellers, reviews, and geographical locations.

It provides a foundation for analysing different aspects of an e-commerce business, from customer purchasing activity to order fulfilment and delivery performance.

## Project Analysis

### 1. Order & Sales Analysis
- Monthly and yearly order trends.
- Order status and fulfilment analysis.
- Average Order Value (AOV).
- Order value distribution.
- Revenue trends and growth analysis.

### 2. Customer Analysis
- Customer purchase frequency.
- Repeat purchase behaviour.
- Customer segmentation using RFM analysis.
- Customer cohort analysis and retention patterns.
- Identification of valuable customer segments.

### 3. Product & Category Analysis
- Product demand and sales performance.
- Category-wise revenue contribution.
- Best-performing product categories.
- Product-level sales analysis.

### 4. Seller Analysis
- Seller-wise sales performance.
- Seller order volume and contribution.
- Seller ranking and performance comparison.
- Geographical distribution of sellers.

### 5. Payment Analysis
- Payment method distribution.
- Payment value analysis.
- Instalment behaviour.
- Monthly payment trends.
- Comparison of payment patterns.

### 6. Delivery Performance Analysis
- Average delivery time.
- Estimated versus actual delivery dates.
- Delivery status analysis.
- Late delivery and fulfilment performance.
- Delivery trends across orders.

### 7. Hypothesis Testing.
- Statistical investigation of payment type and instalment behaviour.
- Hypothesis formulation and testing.
- Interpretation of statistical results.

## Power BI Dashboard

The Power BI report presents the analytical findings through interactive report pages, KPI cards, charts, slicers, and DAX measures.

The dashboard covers:
- Order and sales performance.
- Customer behaviour and segmentation.
- Product and category performance.
- Seller performance.
- Payment analysis.
- Delivery performance.
- Hypothesis testing.

## Excel Analysis

Microsoft Excel is used for spreadsheet-based data analysis, including:

- Data cleaning and preparation.
- Sorting and filtering.
- Conditional formatting.
- Excel formulas and lookup functions.
- PivotTables and PivotCharts.
- Summary reports and dashboard visualisation.

## SQL Concepts Applied

- SELECT, WHERE, GROUP BY, and ORDER BY.
- Aggregate functions.
- INNER JOIN and LEFT JOIN.
- Subqueries and Common Table Expressions (CTEs).
- CASE statements.
- Window functions and ranking.
- Date and time functions.
- Stored procedures.
- Customer segmentation and cohort-based queries.
- Business KPI calculations.

## Key Business Metrics

The project examines important e-commerce performance indicators, including:

- Total Orders
- Total Revenue
- Average Order Value (AOV)
- Repeat Purchase Rate
- Customer Retention
- Customer Segment Distribution
- Product Category Contribution
- Seller Sales Contribution
- Payment Method Distribution
- Average Delivery Time
- Delivery Performance

## How to Run the Project

1. Download the Brazilian E-Commerce Public Dataset by Olist.
2. Import the required CSV files into Microsoft SQL Server.
3. Open the SQL scripts in SQL Server Management Studio.
4. Execute the queries to explore and analyse the dataset.
5. Open the Excel workbook to review spreadsheet-based analysis.
6. Open the Power BI report and configure the SQL Server data connection.
7. Explore the dashboards, KPIs, filters, and analytical findings.

## Important Data Considerations

- An order can contain multiple order-item records. Distinct order counts should be used where appropriate.
- An order may have multiple payment records.
- Order item price represents sales value, not business profit.
- Missing delivery timestamps must be considered when calculating delivery metrics.
- The analysis is based on historical dataset records and does not represent live e-commerce activity.

## Project Outcomes

This project demonstrates how SQL, Excel, and Power BI can be combined to analyse real-world e-commerce data, calculate business KPIs, investigate customer behaviour, evaluate operational performance, and communicate findings through interactive visual reports.

It provides practical experience in data preparation, SQL querying, business analysis, spreadsheet analytics, data modelling, DAX, dashboard development, and analytical problem-solving.

## Dataset Source

Brazilian E-Commerce Public Dataset by Olist  
Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Author

**Kethe Akhil Varma**

- GitHub: https://github.com/Kethe-Akhil
- LinkedIn: https://www.linkedin.com/in/kethe-akhil-varma-7795a631b
