# 🛒 OLIST E-Commerce SQL Analytics Project

---

## 📌 Project Overview
This project performs **end-to-end SQL analytics** on a real-world Brazilian e-commerce dataset (OLIST) to answer **core business questions** related to **revenue performance, customer behavior, ranking, trends, retention, and cohort analysis**.

The project is designed to demonstrate:

- **Strong SQL fundamentals**
- **Correct analytical data modeling (Star Schema)**
- **Advanced window function usage**
- **Clear, business-driven analytical thinking**

All analysis is implemented using **MySQL**.

---

## 🗂 Dataset
**Source:** Brazilian E-Commerce Public Dataset by OLIST (Kaggle)

The dataset contains real transactional data from an online marketplace, including:

- Customers  
- Orders  
- Order items  
- Products  

Only **analytically relevant columns** were intentionally selected to keep the project **focused, clean, and interview-safe**.

---

## 🧱 Data Model (Star Schema)
The project follows an **industry-standard star schema**, commonly used in analytics and BI systems.

### Dimension Tables
- **`dim_customers`**  
  Stores customer identity and geographic information.

- **`dim_products`**  
  Stores product and category details.

### Fact Tables
- **`fact_orders`**  
  Stores order-level data including purchase timestamp and customer linkage.

- **`fact_order_items`**  
  Stores line-level transactional data where revenue is captured.

> **Design Choice:**  
> Revenue is **derived from transactional data** rather than stored redundantly, following analytics best practices.

---

## 📊 Business Questions Answered

### Section A — Revenue & Core KPIs
- Total revenue generated  
- Revenue contribution by product category  
- Average Order Value (AOV)  

**Purpose:**  
Evaluate overall business performance and category-level revenue distribution.

---

### Section B — Customer Ranking (Window Functions)
- Top customers by total revenue (global)  
- Top customers by revenue per state  
- Top 3 customers per state (Top-N analysis)  

**Purpose:**  
Identify high-value customers and regional leaders using **`RANK()`** and **`PARTITION BY`**.

---

### Section C — Customer Spend Trends
- Order-level revenue over time  
- Purchase-to-purchase revenue change (**`LAG`**)  
- Customer Lifetime Value (running total)  

**Purpose:**  
Analyze how customer value evolves over time and highlight spending behavior patterns.

---

### Section D — Retention & Repeat Buyers
- Identification of repeat customers  
- Time between purchases  
- Average repeat purchase interval per customer  

**Important Modeling Note:**  
Retention analysis is correctly performed using **`customer_unique_id`**, as `customer_id` in the OLIST dataset is **order-level** and changes per purchase.

---

### Section E — Cohort Analysis (Extension)
- Customers grouped by **first purchase month**  
- Retention tracked by **months since first purchase**  

**Purpose:**  
Cohort analysis helps understand **customer retention patterns over time**, revealing how quickly customers churn after their first purchase.

This section is included as a **controlled analytical extension** to deepen retention insights without overcomplicating the core project.

---

## 🛠 Tools & Technologies
- **MySQL**
- **MySQL Workbench**
- **SQL** (CTEs, Window Functions, Aggregations)
- Dataset sourced from **Kaggle**

---

## 📁 Repository Structure

- **analysis.sql**  
  Contains all analytical SQL queries, including KPIs, window functions, retention, and cohort analysis.

- **README.md**  
  Provides the project overview, data model explanation, and analytical scope.

- **insights.md**  
  Summarizes key business insights derived from the SQL analysis.


---

## 🎯 Key Skills Demonstrated
- SQL joins and aggregations  
- Window functions (**RANK, LAG, running totals**)  
- KPI formulation  
- Customer ranking and retention analysis  
- Cohort analysis (first-purchase based)  
- Star schema data modeling  
- Translating business problems into SQL solutions  

---

## 🧠 Why This Project Stands Out
- Uses a **real production-grade dataset**
- Applies **industry-standard analytical modeling**
- Focuses on **business questions**, not just SQL syntax
- Handles **real-world data nuances** correctly
- Balanced depth without overengineering

---

## 🚀 Next Steps
The project can be further extended with:
- Funnel metrics  
- Visualization (Tableau / Power BI)  

The current scope intentionally prioritizes **clarity and correctness** over excessive complexity.

---

## 📬 Author
**Shivansh Mishra**  
Aspiring Data Analyst | SQL | Analytics
