#!/bin/bash

# hh_centrospoblados_inei_postgis.sh
# Finish ETL into postGIS from postgis_postgis container
#
# Data source: https://maps.inei.gob.pe/T10Limites/ows?service=WFS&version=2.0.0&request=GetFeature&typeName=T10Limites:ig_cpoblado&OUTPUTFORMAT=application/json&bbox=-77.33,-10.7,-76.55,-9.8,EPSG:4326
# Destination postGIS table: hh_centrospoblados_inei
#
# Created by etl() on 2026-12-02 18:18:51
# Do not edit directly

# set credentials from postgres defaults and secret files
export POSTGRES_PASSWORD=$(cat $PG_PASSWORD_FILE)
export CDC_APP_TOKEN=$(cat $CDC_APP_TOKEN_FILE)
export AIRNOW_API_KEY=$(cat $AIRNOW_API_KEY_FILE)
export USGS_USER=$(cat $USGS_USER_FILE)
export USGS_PASSWORD=$(cat $USGS_PASSWORD_FILE)
export CENSUS_API_KEY=$(cat $CENSUS_API_KEY_FILE)

# remove duplicate points and make geometries valid:
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
UPDATE hh_centrospoblados_inei
  SET geom=ST_MakeValid(ST_RemoveRepeatedPoints(geom));" 2>&1

# add local geometry column and reproject existing geometries into local EPSG:
psql -d $POSTGRES_DB -U $POSTGRES_USER -p $POSTGRES_PORT -h gaia-db -c "
ALTER TABLE hh_centrospoblados_inei DROP COLUMN IF EXISTS geom_local CASCADE;
SELECT AddGeometryColumn (
  'hh_centrospoblados_inei',
  'geom_local', 5387, 'point', 2
);
UPDATE hh_centrospoblados_inei
  SET geom_local=ST_MakeValid(ST_RemoveRepeatedPoints(ST_Transform(geom,5387)));
CREATE INDEX hh_centrospoblados_inei_geom_local_idx
  ON hh_centrospoblados_inei
  USING GIST (geom_local);
NOTIFY pgrst, 'reload schema';
"
