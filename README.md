# NYC TLC High Volume FHV Demand Forecasting

This project analyzes NYC TLC High Volume For-Hire Vehicle (HVFHV) trip records and builds a forecasting pipeline for hourly demand prediction. The goal is to predict April 2026 hourly HVFHV trip demand using January, February, and March 2026 data.

The project focuses on data understanding, data engineering, exploratory analysis, baseline forecasting, and leakage-free machine learning model comparison.

## Project Objective

The main objective is to forecast hourly HVFHV trip demand in New York City.

The forecasting target is:

```text
trip_count = number of HVFHV trips per hour
```

January, February, and March 2026 are used as the training period, while April 2026 is used as the test period.

## Dataset

The project uses NYC TLC High Volume For-Hire Vehicle trip records in Parquet format.

Raw trip-level records include fields such as:

- pickup datetime
- dropoff datetime
- pickup location ID
- dropoff location ID
- trip distance
- trip duration
- fare-related variables
- provider/base information

Raw data can be downloaded using the provided script:

```bash
bash scripts/download_data.sh
```
## Project Structure

```text
nyc-tlc-mobility-network/
│
├── notebooks/
│   ├── 01_data_dictionary.ipynb
│   ├── 02_hourly_demand_aggregation.ipynb
│   ├── 03_exploratory_demand_analysis.ipynb
│   ├── 04_baseline_forecasting_model.ipynb
│   └── 05_machine_learning_forecasting.ipynb
│
├── data/
│   ├── raw/
│   └── processed/
│
├── outputs/
│   ├── data_dictionary_hvfhv.csv
│   ├── key_columns_forecasting_hvfhv.csv
│   ├── baseline_model_results.csv
│   ├── baseline_predictions_april.csv
│   └── ml_model_results.csv
│
├── sql/
├── src/
├── dashboard/
├── README.md
├── environment.yml
└── .gitignore
```

## Methodology

### 1. Data Dictionary and Schema Inspection

The first notebook inspects the raw HVFHV Parquet files for January, February, March, and April 2026.

Main tasks:

- check raw data files
- inspect column names and data types
- compare schemas across months
- create a data dictionary
- identify columns relevant for forecasting
- flag potential data leakage variables

Trip outcome variables such as fare, distance, duration, tips, and driver pay are not used as direct predictors in the initial forecasting setup because they are only known after a trip occurs.

### 2. Hourly Demand Aggregation

The raw trip-level data is aggregated into hourly demand counts.

The main transformation is:

```sql
DATE_TRUNC('hour', pickup_datetime) AS pickup_hour,
COUNT(*) AS trip_count
```

This converts the dataset from:

```text
one row = one trip
```

to:

```text
one row = one hour
```

The final processed dataset contains:

```text
2880 hourly observations
2160 training hours
720 test hours
```

### 3. Exploratory Demand Analysis

Exploratory analysis shows that HVFHV demand has strong temporal structure.

Key findings:

- demand is lowest during early morning hours
- demand increases sharply after 06:00
- weekday demand has a strong morning peak around commute hours
- weekend demand is higher during late-night and evening hours
- Saturday has the highest average hourly demand
- Monday has the lowest average hourly demand
- April demand has a similar overall distribution to January–March demand

These findings support the use of time-based features such as hour of day, day of week, and weekend status.

### 4. Baseline Forecasting Models

Several baseline forecasting models are tested before applying machine learning models.

The baseline models are:

1. Train Mean Forecast
2. Hour-of-Day Average Forecast
3. Day-of-Week + Hour Average Forecast

The strongest baseline is the Day-of-Week + Hour Average Forecast.

This model predicts April demand using the historical average demand from the training period for the same day-of-week and hour combination.

Example:

```text
April Saturday 18:00 prediction =
average demand for Saturday 18:00 during January–March
```

### 5. Leakage-Free Machine Learning Forecasting

Machine learning models are trained using only features that would be known before the April test period.

The main leakage-free features are:

```text
hour
day_of_week_num
day_of_month
month
is_weekend
weekday_hour_avg_trip_count
```

The `weekday_hour_avg_trip_count` feature is calculated only from the training period and then merged into both train and test sets.

Lag-based features are not used in the main full-month-ahead forecasting setup because observed April demand values would not be available before April starts.

Tested machine learning models:

- Linear Regression
- Ridge Regression
- Random Forest Regressor
- Gradient Boosting Regressor

## Results

| Model | MAE | RMSE | MAPE | R² |
|---|---:|---:|---:|---:|
| Day-of-Week + Hour Baseline | 1864.100 | 2609.147 | 6.886 | 0.949 |
| Random Forest Regressor | 2123.748 | 3650.959 | 8.998 | 0.901 |
| Gradient Boosting Regressor | 2508.506 | 4218.267 | 11.164 | 0.867 |
| Ridge Regression | 2692.371 | 3387.866 | 11.670 | 0.915 |
| Linear Regression | 2693.414 | 3388.806 | 11.675 | 0.914 |

## Key Finding

The strongest model in this leakage-free full-month-ahead forecasting setup is not a machine learning model, but the simple Day-of-Week + Hour historical average baseline.

This shows that the dominant predictable signal in NYC HVFHV hourly demand is the recurring temporal structure of mobility demand.

The machine learning models did not outperform the strongest temporal baseline. This highlights the importance of building and evaluating strong baseline models before relying on more complex machine learning approaches.

## Tools and Libraries

- Python
- pandas
- NumPy
- matplotlib
- DuckDB
- scikit-learn
- Jupyter Notebook

## How to Run

Create and activate the environment:

```bash
conda activate tlc_mobility
```

Install required packages if needed:

```bash
conda install -c conda-forge pandas numpy matplotlib duckdb scikit-learn jupyterlab
```

Run the notebooks in order:

```text
01_data_dictionary.ipynb
02_hourly_demand_aggregation.ipynb
03_exploratory_demand_analysis.ipynb
04_baseline_forecasting_model.ipynb
05_machine_learning_forecasting.ipynb
```

## Main Outputs

```text
outputs/data_dictionary_hvfhv.csv
outputs/key_columns_forecasting_hvfhv.csv
data/processed/hvfhv_hourly_demand_2026_01_04.csv
outputs/baseline_model_results.csv
outputs/baseline_predictions_april.csv
outputs/ml_model_results.csv
```

## Future Improvements

Future versions of this project could include:

- more historical months for training
- weather features
- holiday and event data
- zone-level demand forecasting
- pickup-location-based models
- operational one-step-ahead forecasting with lag features
- recursive forecasting for full-month-ahead lag-based models
- dashboard visualization with Streamlit
