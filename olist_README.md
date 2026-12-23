# Brazilian E-Commerce Sales Analysis (Olist)

## About this project
This project looks at the Brazilian E-Commerce Public Dataset by Olist. It uses SQL Server and Power BI to study orders, customers, products, sellers, payments and delivery performance.

## Goals
- Understand order and sales trends.
- Study customer purchase behaviour.
- Compare product categories and sellers.
- Review payment methods and instalments.
- Check delivery time and delivery performance.
- Present useful business measures in Power BI.

## Tools
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Power BI
- DAX
- Excel *(planned; add to completed tools after finishing the Excel work)*

## Analysis areas
1. Order analysis — order trends, order value, order frequency and delivery stages.
2. Customer analysis — repeat purchase, customer groups, RFM and cohort activity.
3. Product and category analysis — product demand, sales value and category contribution.
4. Seller analysis — seller orders, sales contribution and location.
5. Payment analysis — payment type, payment value, instalments and monthly trends.
6. Power BI report — KPI cards, charts, filters and DAX measures.
7. Hypothesis-testing page — a question about payment type and instalment behaviour. Add the final test result only after checking the calculation and assumptions.

## Repository structure
```text
olist-ecommerce-analysis/
├── data/
│   └── README.md
├── sql/
│   ├── order_analysis.sql
│   ├── customer_analysis.sql
│   ├── product_category_analysis.sql
│   ├── seller_analysis.sql
│   └── payment_analysis.sql
├── powerbi/
│   ├── olist_dashboard.pbix
│   └── screenshots/
├── excel/
│   └── README.md
├── reports/
│   └── olist_project_report.pdf
└── README.md
```

Change the file names above to match the names you actually upload. Do not upload the dataset if its licence or size makes that unsuitable. Add a `data/README.md` with the official dataset source and download steps instead.

## How to use
1. Download the dataset from its source and note the source link.
2. Load the required tables into SQL Server.
3. Update database or schema names in the SQL files if needed.
4. Run the SQL files in SSMS.
5. Open the Power BI file and connect it to your local data source.
6. Review the measures and visuals. Check key totals against SQL outputs.

## Notes
- One order can have multiple rows in `order_items`. Use distinct order counts when counting orders after joining item rows.
- An order can have more than one payment record.
- Item price is not profit. The dataset does not provide all business costs.
- Some delivery dates may be missing.
- The project uses historical data, not live store data.

## Project status
SQL and Power BI work are largely complete. Excel analysis and final report checks are still pending. Findings and numbers should be added only after validation.

## Dataset source
Brazilian E-Commerce Public Dataset by Olist. Add the exact source page URL and any licence details here before publishing.

## Author
Akhil
