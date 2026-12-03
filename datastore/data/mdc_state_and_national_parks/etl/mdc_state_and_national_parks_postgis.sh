#!/bin/bash

# mdc_state_and_national_parks_postgis.sh
# Finish ETL into postGIS from postgis_postgis container
#
# Data source: fl_2026_flma
# Destination postGIS table: mdc_state_and_national_parks
#
# Created by etl() on 2026-12-02 17:49:29
# Do not edit directly

# set credentials from postgres defaults and secret files
export POSTGRES_PASSWORD=$(cat $PG_PASSWORD_FILE)
export CDC_APP_TOKEN=$(cat $CDC_APP_TOKEN_FILE)
export AIRNOW_API_KEY=$(cat $AIRNOW_API_KEY_FILE)
export USGS_USER=$(cat $USGS_USER_FILE)
export USGS_PASSWORD=$(cat $USGS_PASSWORD_FILE)
export CENSUS_API_KEY=$(cat $CENSUS_API_KEY_FILE)

# Create copy of geom dependency
pg_dump -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -t fl_2026_flma | sed 's/fl_2026_flma/mdc_state_and_national_parks/g' | psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db 

# drop geom_local and subset as per custom parameters
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
ALTER TABLE mdc_state_and_national_parks DROP COLUMN IF EXISTS geom_local;
DELETE FROM mdc_state_and_national_parks
  WHERE NOT ((matype = 'FNPNP' OR matype = 'SRPRA') AND county = 'Miami-Dade'
);
COMMIT;"
# add local geometry column and reproject existing geometries into local EPSG:
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
ALTER TABLE mdc_state_and_national_parks DROP COLUMN IF EXISTS geom_local CASCADE;
SELECT AddGeometryColumn (
  'mdc_state_and_national_parks',
  'geom_local', 2236, 'multipolygon', 2
);
UPDATE mdc_state_and_national_parks
  SET geom_local=ST_MakeValid(ST_RemoveRepeatedPoints(ST_Transform(ST_Multi(geom),2236)));
CREATE INDEX mdc_state_and_national_parks_geom_local_idx
  ON mdc_state_and_national_parks
  USING GIST (geom_local);
NOTIFY pgrst, 'reload schema';
"# add local geometry column and reproject existing geometries into local EPSG:
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
ALTER TABLE mdc_state_and_national_parks DROP COLUMN IF EXISTS geom_local CASCADE;
SELECT AddGeometryColumn (
  'mdc_state_and_national_parks',
  'geom_local', 2236, 'multipolygon', 2
);
UPDATE mdc_state_and_national_parks
  SET geom_local=ST_MakeValid(ST_RemoveRepeatedPoints(ST_Transform(ST_Multi(geom),2236)));
CREATE INDEX mdc_state_and_national_parks_geom_local_idx
  ON mdc_state_and_national_parks
  USING GIST (geom_local);
NOTIFY pgrst, 'reload schema';
"
