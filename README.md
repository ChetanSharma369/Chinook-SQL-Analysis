# Chinook Music Store – SQL Data Analysis

## Project Overview

This project focuses on analyzing the **Chinook Music Store database** using SQL to uncover meaningful business insights related to sales performance, customer purchasing behavior, product preferences, customer retention, and regional market performance.

The objective is to transform raw relational database records into actionable insights that can support business decisions involving marketing strategies, customer retention, revenue growth, and product recommendations.

## Business Objectives

- Analyze overall sales performance and revenue contribution.
- Identify top-selling tracks, artists, albums, and music genres.
- Understand customer purchasing patterns and spending behavior.
- Evaluate customer churn and identify customers at risk.
- Segment customers based on purchasing history and lifetime value.
- Analyze regional sales performance and customer behavior.
- Discover product affinity and cross-selling opportunities.
- Develop data-driven marketing and customer retention strategies.

## Tools & Technologies

- **Database:** MySQL
- **Language:** SQL
- **Techniques:** Data Cleaning, Data Aggregation, Joins, Subqueries, CTEs, Window Functions, Conditional Logic, Ranking, and Date Functions.

## SQL Concepts Implemented

| Concept | Application |
|---|---|
| Data Cleaning | Identifying NULL values and duplicate records |
| Joins | Combining customer, invoice, track, album, artist, and genre tables |
| Aggregate Functions | Calculating revenue, sales, and customer metrics |
| GROUP BY & HAVING | Analyzing sales and customer behavior |
| Subqueries | Solving multi-level analytical problems |
| CTEs | Structuring complex analytical queries |
| Window Functions | Customer ranking, genre ranking, and purchase analysis |
| CASE Statements | Customer segmentation and risk classification |
| Date Functions | Customer tenure, purchase recency, and churn analysis |
| Self Joins | Identifying frequently purchased products together |

## Project Analysis

### 1. Data Quality & Cleaning
- Identified missing values across customer and track tables.
- Checked primary-key duplication.
- Explored NULL-handling strategies using `COALESCE()` and `UPDATE`.
- Evaluated database consistency before analysis.

### 2. Sales & Product Performance
- Identified the top five selling tracks in the USA.
- Ranked artists based on revenue and units sold.
- Calculated genre-wise revenue contribution.
- Ranked music genres using window functions.
- Identified high-performing albums for promotional opportunities.

### 3. Customer Purchasing Behavior
- Calculated average order value and average invoices per customer.
- Analyzed customer purchase frequency and total spending.
- Identified the most frequently purchased tracks for each customer.
- Compared long-term and new customers based on spending and purchasing frequency.

### 4. Customer Segmentation & Retention
- Analyzed customer churn using purchase recency.
- Identified customers who had not purchased within the last three months.
- Segmented customers based on customer lifespan and spending.
- Classified customers into different risk categories.
- Explored customer lifetime value (CLV) and retention opportunities.

### 5. Regional Market Analysis
- Compared purchasing behavior across different countries.
- Analyzed country-wise revenue and customer distribution.
- Evaluated regional churn rates.
- Compared genre preferences between USA and international markets.

### 6. Product Affinity Analysis
- Identified frequently purchased genres, artists, and albums together.
- Explored cross-selling opportunities.
- Developed product recommendation and bundling strategies based on co-purchasing behavior.

### 7. Marketing & Campaign Analysis
Developed a framework to evaluate marketing effectiveness using:
- Customer acquisition.
- Customer retention.
- Repeat purchase rate.
- Revenue growth.
- Average order value.
- Customer segment performance.

## Key Business Insights

- **Genre Performance:** Rock emerged as the leading music genre across both USA and international markets.
- **Regional Differences:** International markets generated substantially higher Rock revenue, while the USA demonstrated a more diversified genre distribution.
- **Customer Segmentation:** Out of 59 customers, 15 belonged to the Longer History–High Value segment, while 17 belonged to the Shorter History–Low Value segment.
- **Customer Risk:** The analysis identified 16 high-risk, 7 medium-risk, and 36 low-risk customers.
- **Customer Churn:** The overall churn analysis highlighted the importance of monitoring purchase inactivity and developing targeted retention campaigns.
- **Product Affinity:** Rock, Metal, and Alternative & Punk presented cross-selling opportunities, while frequently co-purchased albums offered potential bundling opportunities.

## Business Recommendations

1. **Targeted Marketing:** Prioritize high-performing genres and albums when planning promotional campaigns.
2. **Customer Retention:** Develop personalized re-engagement campaigns for inactive and high-risk customers.
3. **Customer Loyalty:** Introduce loyalty incentives for high-value customers to encourage repeat purchases.
4. **Cross-Selling:** Recommend related genres, artists, and albums based on historical purchasing patterns.
5. **Regional Strategy:** Customize marketing campaigns according to country-level purchasing preferences.
6. **Customer Acquisition:** Focus on converting shorter-history, low-value customers into repeat and high-value customers.

## Repository Structure

```text
Chinook-SQL-Analysis/
│
├── SQL/
│   └── Chinook_Analysis.sql
│
├── Documentation/
│   └── Chinook_Task_Sheet.pdf
│
└── README.md
```

*Note: Adjust the folder and file names according to the actual files uploaded to the repository.*

## Conclusion

This project demonstrates how SQL can be used beyond basic data retrieval to solve practical business problems.

By combining relational database analysis, advanced SQL techniques, customer segmentation, sales analysis, and business interpretation, the project translates raw transactional data into actionable insights that can support revenue growth, customer retention, and strategic marketing decisions.

**Skills Demonstrated:** MySQL | Data Cleaning | Exploratory Data Analysis | Business Analysis | Customer Segmentation | Churn Analysis | Revenue Analysis | Advanced SQL
