#!/bin/bash

# us_2022_daily_aqi_by_county_postgis.sh
# Finish ETL into postGIS from postgis_postgis container
#
# Data source: https://aqs.epa.gov/aqsweb/airdata/daily_aqi_by_county_2022.zip
# Destination postGIS table: us_2022_daily_aqi_by_county
#
# Created by etl() on 2026-12-02 18:18:34
# Do not edit directly

# set credentials from postgres defaults and secret files
export POSTGRES_PASSWORD=$(cat $PG_PASSWORD_FILE)
export CDC_APP_TOKEN=$(cat $CDC_APP_TOKEN_FILE)
export AIRNOW_API_KEY=$(cat $AIRNOW_API_KEY_FILE)
export USGS_USER=$(cat $USGS_USER_FILE)
export USGS_PASSWORD=$(cat $USGS_PASSWORD_FILE)
export CENSUS_API_KEY=$(cat $CENSUS_API_KEY_FILE)


