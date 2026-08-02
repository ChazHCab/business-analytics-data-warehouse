# Business Analytics Data Warehouse – Tior Games

## Overview

This project was completed as part of the **M26507 Business Analytics** module at the **University of Portsmouth**.

The coursework focuses on analysing a **League of Legends-inspired esports data warehouse** using advanced **T-SQL**, **OLAP operations**, **window functions**, and **data warehouse concepts** to generate business insights that support executive decision making.

The analysis was performed on the provided **Tior Games** data warehouse, which stores historical data from World Championships held since 2016.

---

## Objectives

The aim of the project was to:

- Develop complex analytical SQL queries using data warehouse techniques
- Produce meaningful business insights for management
- Design executive reports for commercial decision making
- Demonstrate the use of OLAP and analytical SQL functions
- Extend the existing warehouse schema with new business entities

---

## Technologies Used

- SQL Server
- T-SQL
- Microsoft VS Code
- Data Warehouse (Constellation Schema)

---

## Data Warehouse Concepts Used

This project makes use of several advanced SQL and OLAP features including:

- CUBE
- ROLLUP
- Common Table Expressions (CTEs)
- Window Functions
  - RANK()
  - DENSE_RANK()
  - LAG()
  - FIRST_VALUE()
  - CUME_DIST()
- Aggregate Functions
- CASE Statements
- IIF()
- COALESCE()
- NULLIF()

---

## Analytical Queries

### Query 1 – Event Venue Profitability

Analyses event profitability across different venues grouped by month and year.

**Business Value**

- Identify the most profitable venues
- Support future venue selection
- Compare promotional costs and revenue

**Concepts Used**

- CUBE
- Aggregations
- Multi-dimensional analysis

---

### Query 2 – Merchandise Provider Performance

Compares yearly merchandise sales across providers.

**Business Value**

- Identify top performing providers
- Compare current and previous year sales
- Support inventory and partnership decisions

**Concepts Used**

- ROLLUP
- LAG()
- Window Functions

---

### Query 3 – Ticket Profitability Analysis

Evaluates yearly ticket performance.

**Business Value**

- Identify the most profitable ticket types
- Compare ticket revenue against yearly averages
- Rank ticket categories

**Concepts Used**

- DENSE_RANK()
- Window Aggregates
- IIF()

---

### Query 4 – Refund Trend Analysis

Analyses refund behaviour over time.

**Business Value**

- Monitor refund trends
- Compare yearly refund performance
- Identify operational issues

**Concepts Used**

- LAG()
- FIRST_VALUE()

---

### Query 5 – Champion Popularity

Measures champion usage throughout championship events.

**Business Value**

- Identify popular champions
- Support game balancing decisions
- Guide merchandising opportunities

**Concepts Used**

- ROLLUP
- CUME_DIST()

---

### Query 6 – Player Performance (KDA)

Evaluates player performance across seasons.

**Business Value**

- Assist clubs in player recruitment
- Measure KDA ratios
- Rank player performance

**Concepts Used**

- DENSE_RANK()
- Window Functions
- Conditional Logic

---

## Executive Reports

### Report A – Commercial Performance Dashboard

Analyses commercial performance for championship events held in **January** and **September**.

### Metrics Included

- Gross Onsite Value
- Refund Value
- Net Commercial Value
- Sell-Through Percentage
- Refund Rate
- Revenue Ranking

**Purpose**

Identify the most commercially successful events and determine which ticket strategies maximise profitability.

---

### Report B – Ticket Segment Performance

Identifies ticket segments that underperform despite receiving significant promotional investment.

### Metrics Included

- Average Spectators
- Average Tickets Sold
- Conversion Rate
- Promotion ROI
- VIP Share
- Event Count

**Purpose**

Highlight inefficient marketing spend and support future pricing and promotional strategies.

---

## Repository Structure

```
BA-courseWork1
  
  /SQL
    /Queries.sql
    /ReportA.sql
    /ReportB.sql
  
  /courseWorkReport.pdf
  /README.md
  /TiorGames data dictionary.xlsx
```

---

## Learning Outcomes

This project strengthened my understanding of:

- Data Warehousing
- Business Intelligence
- OLAP Analysis
- T-SQL
- Window Functions
- Analytical Reporting
- Executive Decision Support
- Commercial Data Analysis

---

## Disclaimer

This project was developed for academic purposes using a dataset supplied by the University of Portsmouth. It is intended solely to demonstrate data warehouse analysis and advanced SQL techniques.

## Author

Charles Henry Cabello

Software Engineering Graduate