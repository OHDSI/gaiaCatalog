#!/bin/bash

# us_2014_2019_monthly_pm25_by_county_cdc_postgis_derivative.sh
# Finish ETL into postGIS from postgis_derivative_postgis container
#
# Data source: https://data.cdc.gov/resource/53mz-4zqd.csv?$select=year,date,statefips,countyfips,pm25_max_pred,pm25_med_pred,pm25_mean_pred,pm25_pop_pred&$where=year%20in(%272014%27,%272015%27,%272016%27,%272017%27,%272018%27,%272019%27)&$limit=10000000
# Destination postGIS table: us_2014_2019_monthly_pm25_by_county_cdc
#
# Created by etl() on 2026-10-09 22:53:43
# Do not edit directly

# Move into correct directory
cd /data/us_2014_2019_monthly_pm25_by_county_cdc/

# Create pg_dump of table SQL in derivate directory on postgis.
pg_dump -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -t us_2014_2019_monthly_pm25_by_county_cdc > derived/us_2014_2019_monthly_pm25_by_county_cdc.sql

# Create downloadable tarfile of SQL in derivative directory on postgis
rm -f derived/us_2014_2019_monthly_pm25_by_county_cdc.sql.tar.gz
tar -czf derived/us_2014_2019_monthly_pm25_by_county_cdc.sql.tar.gz meta_dcat_us_2014_2019_monthly_pm25_by_county_cdc.json -C derived us_2014_2019_monthly_pm25_by_county_cdc.sql


