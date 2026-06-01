# olist-ecommerce-sales-analytics
End-to-end Business Intelligence project built with MySQL and Power BI using the Olist E-commerce dataset.

# End-to-End E-Commerce Sales & Logistics Analytics

## Project Overview

This project is an end-to-end Business Intelligence solution built using **MySQL** and **Power BI**.

The objective was to transform raw e-commerce data into meaningful business insights through data engineering, data modeling, DAX calculations, and dashboard development.

The project uses the **Olist Brazilian E-Commerce Dataset**, which contains approximately **100,000 orders** placed between **2016 and 2018** across Brazil.

Rather than importing clean data directly into Power BI, I followed a complete analytics workflow, including database design, SQL transformations, data quality validation, star schema modeling, and business storytelling.

---

## Tools & Technologies

- MySQL Server
- MySQL Workbench
- SQL
- Power BI Desktop
- Power Query
- DAX
- Data Modeling

---

## Project Workflow

```text
Raw CSV Files
    ↓
MySQL Database
    ↓
Data Cleaning & Transformation
    ↓
SQL Views
    ↓
Power BI Star Schema
    ↓
DAX Measures
    ↓
Interactive Dashboard
    ↓
Business Insights
```

---

## Data Engineering

The original dataset consisted of multiple relational tables containing customer, order, payment, product, seller, review, and geolocation information.

To improve performance and simplify reporting:

- Imported raw CSV files into MySQL
- Performed data validation and cleaning
- Created SQL Views for reporting
- Optimized geolocation data
- Built a Star Schema model for Power BI

---

## Technical Challenges

### Large Data Imports

The geolocation table contained more than one million records.

Instead of using MySQL Workbench's import wizard, I used `LOAD DATA LOCAL INFILE` to dramatically improve loading performance and reduce import time to under two minutes.

### Data Type Issues

Some delivery-related fields contained text values such as `NULL` and `\N`, preventing Power BI from performing calculations.

Using Power Query, I cleaned the values and converted the columns into numeric data types.

### Incorrect Geographic Mapping

When using state abbreviations, Bing Maps incorrectly placed customer locations outside Brazil.

To solve this issue, I built a custom geolocation layer and used latitude and longitude coordinates directly inside Power BI.

---

## Data Model

The reporting layer was designed using a Star Schema architecture to ensure efficient filtering, scalability, and clean analytical logic.

### Fact Table

- Sales Fact

### Dimensions

- Customers
- Products
- Sellers
- Payments
- Dates
- Geolocation

---

## Key KPIs

- Total Revenue
- Total Orders
- Average Order Value (AOV)
- Average Delivery Days
- Delayed Orders %
- Year-over-Year Growth

---

## Dashboard Pages

### 1. Executive Sales Overview

Designed to answer:

- How is the business growing?
- What drives revenue?
- Which product categories perform best?

Key visuals:

- Revenue KPI
- Orders KPI
- AOV KPI
- Revenue Trend
- Top Product Categories

### 2. Logistics & Customer Analysis

Designed to answer:

- Where are customers located?
- How efficient are deliveries?
- What payment methods do customers prefer?

Key visuals:

- Customer Distribution Map
- Delivery Performance
- Delayed Orders Analysis
- Payment Method Distribution
- Freight Cost Analysis

---

## Key Business Insights

### Revenue Growth

The platform experienced strong revenue growth between 2017 and 2018, demonstrating rapid business expansion.

### Product Concentration

A small number of product categories generate a significant share of total revenue, indicating a clear Pareto distribution.

### Customer Geography

Most customers are concentrated in the Southeast region of Brazil, particularly around São Paulo.

### Logistics Performance

Delivery times vary significantly between regions, with northern states experiencing the longest delivery delays.

### Payment Preferences

Credit cards dominate customer transactions, although alternative payment methods remain relevant and contribute to checkout flexibility.

---

## Dashboard Preview

### Executive Sales Overview

![Sales Overview](screenshots/sales_overview.png)

### Logistics & Customer Analysis

![Logistics & Customers](screenshots/logistics_customers.png)

### Data Model

![Data Model](screenshots/data_model.png)

---

## What I Learned

This project helped me strengthen my skills in:

- SQL
- Data Cleaning
- Data Modeling
- Star Schema Design
- DAX
- Power BI
- Dashboard Development
- Business Storytelling
- Data Quality Troubleshooting

Most importantly, it taught me how to approach analytics projects as complete business solutions rather than simply creating visualizations.

---

## Future Improvements

Potential future enhancements include:

- Advanced customer segmentation (RFM Analysis)
- Customer Lifetime Value (CLV) modeling
- Predictive sales forecasting
- Delivery performance benchmarking
- Seller performance analytics
- Customer review sentiment analysis

---

## Author

**DELIU Iulia**

Data Analyst | SQL | Power BI | Business Intelligence

- LinkedIn: https://www.linkedin.com/in/iuliadeliu/

