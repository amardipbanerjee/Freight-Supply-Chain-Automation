# 🚢 Forecast–Optimization–Blockchain Framework for Container Allocation

A complete end-to-end system integrating **Quantile LSTM (QLSTM)** forecasting, **Mixed Integer Linear Programming (MILP)** optimization, and **Ethereum-based smart contracts** for verifiable container allocation in maritime logistics.

> Built for IIT Kharagpur Major Technical Project (MTP)  
> Developer: **Amardip Banerjee**

---

## 📖 Overview

This system converts exporter production data into predictive container-demand forecasts, optimizes allocation across depots and ports, and records every dataset, forecast, and allocation plan on-chain for transparent verification.

**Core layers:**

1. **Forecasting Layer** – Quantile LSTM predicts weekly container demand (TEU).
2. **Optimization Layer** – MILP minimizes repositioning and idle costs.
3. **Blockchain Layer** – Solidity smart contracts ensure auditability.

---

## 🧩 System Architecture

```

Exporter → ExporterData.sol
↓
Freight Forwarder → ForecastRegistry.sol → BookingRegistry.sol
↓
NVOCC → AllocationRegistry.sol → ContainerRegistry.sol
↓
VOCC → PortRegistry.sol → Allocation Confirmation

```

**Database tables (PostgreSQL):**
`exporter_weekly_data`, `forecast_metadata`, `booking_proposals`,  
`depots`, `ports`, `distance_matrix`, `cost_parameters`,  
`nvocc_results`, `nvocc_allocation_plan`, `blockchain_txns`

---

## ⚙️ Technologies Used

| Layer            | Tools / Libraries                                           |
| ---------------- | ----------------------------------------------------------- |
| **Forecasting**  | Python, TensorFlow/Keras, NumPy, Pandas, Matplotlib         |
| **Optimization** | PuLP (MILP solver), Pandas, PostgreSQL                      |
| **Blockchain**   | Solidity, Hardhat, Web3.py, Ganache / Private Ethereum Node |
| **Database**     | PostgreSQL                                                  |
| **Integration**  | Python (FastAPI/CLI modules), SQLAlchemy                    |

---

## 📊 Results Summary

| Metric                               |       Value |
| :----------------------------------- | ----------: |
| MAPE (%)                             |        1.81 |
| RMSE                                 |        1.02 |
| Coverage (p10–p90)                   |       100 % |
| Cost Savings (Optimized vs Baseline) | **10.74 %** |

---

### Forecast Visualization

![Actual vs Predicted TEU](/output_2.png)  
_Figure 1 – Forecast comparison showing prediction interval [p10–p90]_

![Adaptive Alpha Trend](/output_3.png)  
_Figure 2 – Adaptive α coefficient adjusting booking safety buffer_

---

### Optimization Visualization

![Cost Breakdown](/output_4.png)  
_Figure 3 – Baseline vs optimized cost components (repositioning + idle)_

---

## 🔗 Blockchain Contracts

| Contract                 | Function                              |
| ------------------------ | ------------------------------------- |
| `ExporterData.sol`       | Anchors exporter dataset hashes       |
| `ForecastRegistry.sol`   | Registers forecast hashes             |
| `BookingRegistry.sol`    | Records booking proposals             |
| `AllocationRegistry.sol` | Anchors optimization plan hashes      |
| `ContainerRegistry.sol`  | Tracks container movements (optional) |
| `DepotRegistry.sol`      | Registers depot capacities            |
| `PortRegistry.sol`       | Registers ports and slot capacities   |
| `Registry.sol`           | Manages roles & access control        |

---

## 🧠 Workflow

1. **Exporter uploads data** → stored in `exporter_weekly_data`, hash anchored via `ExporterData.sol`.
2. **Freight Forwarder** runs QLSTM forecast → publishes forecast hash on `ForecastRegistry.sol`.
3. **Booking proposal** derived → anchored on `BookingRegistry.sol`.
4. **NVOCC** runs MILP optimization → posts plan hash via `AllocationRegistry.sol`.
5. **VOCC** confirms slots → `PortRegistry.sol` updates capacity record.
6. **Blockchain TXNs** table logs all on-chain events with transaction hash and timestamp.

---

## 🧮 Example Outputs

### Booking Proposal (Freight Forwarder)

```json
{
  "proposal_id": "FFBK-2025-W02",
  "period": "2025-W02",
  "p10": 51.79,
  "p50": 53.56,
  "p90": 55.42,
  "alpha": 0.3,
  "booking_teu": 54.12,
  "confidence_score": 0.932,
  "earliest_ready": "2025-01-07",
  "latest_ship": "2025-01-15"
}
```

### Optimization Plan (NVOCC)

| Depot |    Port | Allocated TEU |
| :---- | ------: | ------------: |
| D3    | CHENNAI |         22.12 |
| D4    | CHENNAI |         32.00 |

**Total Cost:** USD 21,449.55
_(10.74% lower than baseline)_

### Blockchain Record

```json
{
  "tx_hash": "0x43fA...7c1B",
  "contract": "AllocationRegistry",
  "plan_id": "PLAN_2025W02",
  "timestamp": "2025-10-31T15:43:20Z",
  "status": "confirmed"
}
```

---

## 📁 Repository Structure

```

├── forecasting/
│ ├── model_qlstm.py
│ ├── run_forecast.py
│ └── forecast_metadata.json
├── optimization/
│ ├── milp_model.py
│ ├── run_milp.py
│ └── nvocc_results.csv
├── blockchain/
│ ├── contracts/
│ │ ├── Registry.sol
│ │ ├── ExporterData.sol
│ │ ├── ForecastRegistry.sol
│ │ ├── BookingRegistry.sol
│ │ ├── AllocationRegistry.sol
│ │ ├── ContainerRegistry.sol
│ │ ├── DepotRegistry.sol
│ │ └── PortRegistry.sol
│ └── anchor_results.py
├── data/
│ ├── exporter_weekly_data.csv
│ ├── depots.csv
│ ├── ports.csv
│ ├── distance_matrix.csv
│ └── cost_parameters.json
├── db/
│ ├── schema.sql
│ └── blockchain_txns.csv
├── figures/
│ ├── output_2.png
│ ├── output_3.png
│ └── output_4.png
└── README.md

```

---

## 📊 Database Summary

| Stakeholder           | Off-Chain Tables                                                                                  | Smart Contract(s)                                 | Key Proof                     |
| --------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------- | ----------------------------- |
| **Exporter**          | `exporter_weekly_data`                                                                            | `ExporterData.sol`                                | Dataset authenticity          |
| **Freight Forwarder** | `forecast_metadata`, `booking_proposals`                                                          | `ForecastRegistry.sol`, `BookingRegistry.sol`     | Forecast & booking integrity  |
| **NVOCC**             | `depots`, `ports`, `distance_matrix`, `cost_parameters`, `nvocc_results`, `nvocc_allocation_plan` | `AllocationRegistry.sol`, `ContainerRegistry.sol` | Optimized allocation proof    |
| **VOCC**              | `ports`, `confirmations`                                                                          | `PortRegistry.sol`, `AllocationRegistry.sol`      | Capacity & confirmation proof |
| **System Ledger**     | `blockchain_txns`                                                                                 | `Registry.sol` (access control)                   | Unified traceability          |

---

## 📚 Results Overview

| Metric                    | Description                                 |       Value |
| :------------------------ | :------------------------------------------ | ----------: |
| **Forecast MAPE (%)**     | Mean Absolute Percentage Error              |        1.81 |
| **Forecast Coverage (%)** | Percentage of actual TEUs within [p10, p90] |         100 |
| **RMSE**                  | Root Mean Squared Error                     |        1.02 |
| **Baseline Cost (USD)**   | Before optimization                         |   24,030.66 |
| **Optimized Cost (USD)**  | After MILP optimization                     |   21,449.55 |
| **Savings (%)**           | Cost reduction achieved                     | **10.74 %** |

---

## 🧾 License

This project is released under the **MIT License**.
Feel free to use, cite, or extend with attribution.

---

## 🧑‍💻 Citation

If you reference this project in academic or research work:

> A. Banerjee, _“Forecast–Optimization–Blockchain Framework for Vendor-Managed Freight Allocation,”_ IIT Kharagpur Major Technical Project, 2025.

---

## 🌐 Contact

**Author:** Amardip Banerjee
**Email:** [amardipbanerjee@kgpian.iitkgp.ac.in](mailto:amardipbanerjee@kgpian.iitkgp.ac.in)
**LinkedIn:** [https://www.linkedin.com/in/amardip-banerjee-2680b4236/](https://www.linkedin.com/in/amardip-banerjee-2680b4236/)
