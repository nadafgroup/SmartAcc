# AccSmart — Power BI Desktop Integration Guide

All **AccSmart** accounting & inventory reports are exposed as **Power BI–ready PostgreSQL views** and **HTTP CSV/JSON feeds**.

---

## Option 1: Direct PostgreSQL Connection (Recommended — Live Refresh)

1. Open **Microsoft Power BI Desktop**.
2. Click **Get Data** → **More...** → **Database** → **PostgreSQL database** → **Connect**.
3. Enter:
   - **Server:** `localhost:5432`
   - **Database:** `AccSmartDB`
   - **Data Connectivity mode:** `Import` (or `DirectQuery`)
4. Enter database credentials (**Database** tab):
   - **User name:** `postgres`
   - **Password:** `hpserver` *(from your `.env` file)*
5. Select all **7 Power BI views**:
   - `vw_bi_daybook` *(Fact: All voucher Debit/Credit lines with dates & groups)*
   - `vw_bi_trial_balance` *(Opening, Period, Closing Dr/Cr per account)*
   - `vw_bi_profit_loss` *(Income vs Expense)*
   - `vw_bi_balance_sheet` *(Assets vs Liabilities & Equity)*
   - `vw_bi_stock_summary` *(Products, Stock Qty & Valuation)*
   - `vw_bi_purchases` *(Purchase Register with GST & Supplier info)*
   - `vw_bi_dim_accounts` *(Account Dimension table)*
6. Click **Load**.
7. Copy the ready-made measures from **`powerbi/AccSmart-PowerBI-Measures.dax`**.

*(If Power BI asks for the Npgsql driver, install the official Npgsql connector from the prompt or use Option 2 below with zero drivers required!)*

---

## Option 2: Instant Web Feed (No Driver Needed — CSV / JSON)

Make sure AccSmart backend (`npm run server` or `npm run dev`) is running, then in Power BI Desktop:
Click **Get Data** → **Web** → paste any URL below:

| Report | CSV URL (Best for Power BI Web Connector) | JSON URL |
|---|---|---|
| **Daybook** | `http://localhost:3000/api/reports/export/daybook?format=csv` | `...?format=json` |
| **Trial Balance** | `http://localhost:3000/api/reports/export/trial-balance?format=csv` | `...?format=json` |
| **Profit & Loss** | `http://localhost:3000/api/reports/export/profit-loss?format=csv` | `...?format=json` |
| **Balance Sheet** | `http://localhost:3000/api/reports/export/balance-sheet?format=csv` | `...?format=json` |
| **Stock Summary** | `http://localhost:3000/api/reports/export/stock-summary?format=csv` | `...?format=json` |
| **Purchases** | `http://localhost:3000/api/reports/export/purchases?format=csv` | `...?format=json` |
| **Accounts Dim** | `http://localhost:3000/api/reports/export/accounts?format=csv` | `...?format=json` |

---

## Option 3: Embed Power BI Inside AccSmart

Once you publish your `.pbix` report to **Power BI Service**:
1. Open the report in Power BI Service → **File** → **Embed report** → **Publish to web (public)** or **Website or portal**.
2. Copy the embed URL.
3. Open **Finance → Power BI Hub** (`/reports/powerbi`) in AccSmart, paste the URL, and click **Load Embed** — your live Power BI dashboard saves in your browser and opens right inside AccSmart!
