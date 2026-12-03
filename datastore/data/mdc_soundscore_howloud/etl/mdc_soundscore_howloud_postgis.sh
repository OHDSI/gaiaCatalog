#!/bin/bash

# mdc_soundscore_howloud_postgis.sh
# Finish ETL into postGIS from postgis_postgis container
#
# Data source: https://api.howloud.com/tiles/score/{z}/{x}/{y}.png?x-api-key=<HOWLOUD_API_KEY>
# Destination postGIS table: mdc_soundscore_howloud
#
# Created by etl() on 2026-12-02 16:39:58
# Do not edit directly

# set credentials from postgres defaults and secret files
export POSTGRES_PASSWORD=$(cat $PG_PASSWORD_FILE)
export CDC_APP_TOKEN=$(cat $CDC_APP_TOKEN_FILE)
export AIRNOW_API_KEY=$(cat $AIRNOW_API_KEY_FILE)
export USGS_USER=$(cat $USGS_USER_FILE)
export USGS_PASSWORD=$(cat $USGS_PASSWORD_FILE)
export CENSUS_API_KEY=$(cat $CENSUS_API_KEY_FILE)


