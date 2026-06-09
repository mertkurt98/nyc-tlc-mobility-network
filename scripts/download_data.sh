#!/bin/bash

echo "Downloading NYC TLC High Volume FHV data..."

mkdir -p data/raw

wget -c -P data/raw https://d37ci6vzurychx.cloudfront.net/trip-data/fhvhv_tripdata_2026-01.parquet
wget -c -P data/raw https://d37ci6vzurychx.cloudfront.net/trip-data/fhvhv_tripdata_2026-02.parquet
wget -c -P data/raw https://d37ci6vzurychx.cloudfront.net/trip-data/fhvhv_tripdata_2026-03.parquet
wget -c -P data/raw https://d37ci6vzurychx.cloudfront.net/trip-data/fhvhv_tripdata_2026-04.parquet

echo "Downloading taxi zone lookup table..."

wget -c -P data/raw https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv

echo "Download completed."
