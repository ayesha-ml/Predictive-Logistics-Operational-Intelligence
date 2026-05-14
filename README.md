# Predictive Logistics & Operational Intelligence

A comprehensive data pipeline designed to transform raw logistical records into high-impact business decisions. This project demonstrates the integration of relational database engineering, advanced statistical modeling, and executive-level business intelligence.

![Logistics Control Tower](dashboard/D1.png)

## Project Objective
The goal of this system is to bridge the gap between historical logistical data and future operational readiness. By analyzing order patterns and shipping variances, the system provides two distinct layers of insight:
1. **Delay Risk Identification:** Determining delivery risk profiles before shipment execution.
2. **Revenue Forecasting:** Projecting monthly financial performance to assist in resource allocation.

## Technical Methodology
* **Database Engineering:** SQL (MySQL) for relational schema design and ETL processing.
* **Predictive Analytics:** Python (XGBoost) for high-performance classification and regression.
* **Business Intelligence:** Power BI for interactive KPI monitoring and trend analysis.

## Phase 1: Data Engineering (SQL)
To move from flat data to a scalable analytical structure, a relational star schema was implemented.
* **Schema Normalization:** Developed dimension tables for Products and Customers to eliminate redundancy.
* **Temporal Standardization:** Applied string-to-date transformations to legacy timestamps for accurate time-series analysis.
* **Analytical Views:** Designed high-performance SQL views to serve as a clean interface for the modeling environment.

## Phase 2: Statistical Modeling (Python)
The analysis utilized the XGBoost framework to handle the high dimensionality of global logistical data.
* **Exploratory Data Analysis:** Quantified the relationship between shipping modes, global markets, and fulfillment success.
* **Feature Engineering:** Optimized categorical encoding for market regions and product classifications.
* **Model Strategy:** Implemented a dual-track approach to simultaneously predict categorical risk and continuous revenue variables.
* **Validation:** Achieved high model stability, ensuring predictions align closely with historical seasonality.

## Phase 3: Control Tower Dashboard (Power BI)
The final interface acts as a central control tower for logistical oversight.
* **Revenue at Risk:** A financial metric quantifying the total dollar value currently tied to high-risk delivery profiles.
* **Performance Variance:** A comparative visual tracking actual revenue against projected forecasts to validate operational stability.
* **Geographical Audit:** A granular breakdown of market performance, identifying specific logistical bottlenecks in global regions.

## Repository Structure
```text
├── sql/                # Relational schema setup and ETL scripts
├── notebooks/          # Analysis, feature engineering, and model training
├── data/               # Processed analytical datasets
├── dashboard/          # Power BI source files and visual exports
└── README.md           # Technical documentation
