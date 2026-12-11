#!/bin/bash

# us_2014_2019_monthly_pm25_by_county_cdc_postgis.sh
# Finish ETL into postGIS from postgis_postgis container
#
# Data source: https://data.cdc.gov/resource/53mz-4zqd.csv?$select=year,date,statefips,countyfips,pm25_max_pred,pm25_med_pred,pm25_mean_pred,pm25_pop_pred&$where=year%20in(%272014%27,%272015%27,%272016%27,%272017%27,%272018%27,%272019%27)&$limit=10000000
# Destination postGIS table: us_2014_2019_monthly_pm25_by_county_cdc
#
# Created by etl() on 2026-10-09 22:53:43
# Do not edit directly

# give the data table and its relations a temporary name
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
ALTER SEQUENCE IF EXISTS us_2014_2019_monthly_pm25_by_county_cdc_ogc_fid_seq RENAME TO temp_ogc_fid_seq;
ALTER INDEX IF EXISTS us_2014_2019_monthly_pm25_by_county_cdc_geom_geom_idx RENAME TO temp_geom_idx;
ALTER TABLE IF EXISTS us_2014_2019_monthly_pm25_by_county_cdc RENAME CONSTRAINT us_2014_2019_monthly_pm25_by_county_cdc_pkey TO temp_pkey;
ALTER TABLE IF EXISTS us_2014_2019_monthly_pm25_by_county_cdc RENAME TO temp;
"

# Create copy of geom dependency
pg_dump -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -t us_2019_county_tl | sed 's/us_2019_county_tl/us_2014_2019_monthly_pm25_by_county_cdc/g' | psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db 

# join as per custom parameters 
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
-- join temp to us_2014_2019_monthly_pm25_by_county_cdc (column)
ALTER TABLE us_2014_2019_monthly_pm25_by_county_cdc
  ADD COLUMN IF NOT EXISTS pm25_max_pred jsonb,
  ADD COLUMN IF NOT EXISTS pm25_med_pred jsonb,
  ADD COLUMN IF NOT EXISTS pm25_mean_pred jsonb,
  ADD COLUMN IF NOT EXISTS pm25_pop_pred jsonb;
UPDATE us_2014_2019_monthly_pm25_by_county_cdc 
SET
  pm25_max_pred = temp.pm25_max_pred::jsonb,
  pm25_med_pred = temp.pm25_med_pred::jsonb,
  pm25_mean_pred = temp.pm25_mean_pred::jsonb,
  pm25_pop_pred = temp.pm25_pop_pred::jsonb
FROM temp
WHERE us_2014_2019_monthly_pm25_by_county_cdc.geoid = temp.geoid;


-- remove temporary table
DROP TABLE temp CASCADE;
"


