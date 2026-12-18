# Introduction
London Gift Shop (LGS) is a UK-based online giftware retailer looking to increase revenue through a better understanding of customer purchasing behaviour. This project provides a proof of concept for analyzing historical transaction data to help the marketing team develop targeted promotions, improve customer retention, and identify sales opportunities.

The project uses PostgreSQL as a data warehouse, Docker for containerized environments, and Jupyter Notebook with Python, Pandas, and NumPy for data exploration, wrangling, and analysis.

# Implementaion
## Project Architecture
LGS records customer transactions in a Microsoft SQL Server database optimized for OLTP operations. Historical transaction data is exported and loaded into a Docker-hosted PostgreSQL data warehouse for analytical processing (OLAP). Jupyter Notebook is used to explore and analyze the data without affecting the production environment.

## Data Analytics and Wrangling
Initial data profiling was performed using SQL to explore transaction records, customer counts, invoice values, and monthly revenue. Further data exploration and analysis using Python and Pandas will be added in a later stage.

# Improvements
- Coming Soon