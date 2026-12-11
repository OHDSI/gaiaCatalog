#!/bin/bash

# us_2014_2019_monthly_pm25_by_county_cdc_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://data.cdc.gov/resource/53mz-4zqd.csv?$select=year,date,statefips,countyfips,pm25_max_pred,pm25_med_pred,pm25_mean_pred,pm25_pop_pred&$where=year%20in(%272014%27,%272015%27,%272016%27,%272017%27,%272018%27,%272019%27)&$limit=10000000
# Destination postGIS table: us_2014_2019_monthly_pm25_by_county_cdc
#
# Created by etl() on 2026-10-09 22:53:43
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/us_2014_2019_monthly_pm25_by_county_cdc/
mkdir -p derived

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/us_2014_2019_monthly_pm25_by_county_cdc.gpkg
ogr2ogr -f GPKG -overwrite derived/us_2014_2019_monthly_pm25_by_county_cdc.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "state_fips,countyfips,geoid,pm25_max_pred,pm25_med_pred,pm25_mean_pred,pm25_pop_pred,geom" us_2014_2019_monthly_pm25_by_county_cdc

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/us_2014_2019_monthly_pm25_by_county_cdc.gpkg.tar.gz
tar -czf derived/us_2014_2019_monthly_pm25_by_county_cdc.gpkg.tar.gz meta_dcat_us_2014_2019_monthly_pm25_by_county_cdc.json -C derived us_2014_2019_monthly_pm25_by_county_cdc.gpkg


