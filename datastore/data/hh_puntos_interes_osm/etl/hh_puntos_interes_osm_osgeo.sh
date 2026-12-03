#!/bin/bash

# hh_puntos_interes_osm_osgeo.sh
# Download and ETL into postGIS from osgeo_postgis container
#
# Data source: https://overpass-api.de/api/interpreter?data=%28node%5B%22historic%22=%22archaeological_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22natural%22=%22spring%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22tourism%22~%22viewpoint|camp_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;%29;%28._;%3E;%29;out;
# Destination postGIS table: hh_puntos_interes_osm
#
# Created by etl() on 2026-12-02 18:20:22
# Do not edit directly

# set credentials from postgres defaults and secret files
export POSTGRES_PASSWORD=$(cat $PG_PASSWORD_FILE)
export CDC_APP_TOKEN=$(cat $CDC_APP_TOKEN_FILE)
export AIRNOW_API_KEY=$(cat $AIRNOW_API_KEY_FILE)
export USGS_USER=$(cat $USGS_USER_FILE)
export USGS_PASSWORD=$(cat $USGS_PASSWORD_FILE)
export CENSUS_API_KEY=$(cat $CENSUS_API_KEY_FILE)

# create directory structure and move into it
mkdir -p /data/hh_puntos_interes_osm/download -p /data/hh_puntos_interes_osm/etl
chmod -R 777 /data/hh_puntos_interes_osm
cd /data/hh_puntos_interes_osm

# check for existence
export TZ=EST5EDT
do_update=0
list=$(ls)
file=datestamp
exists=$(test "${list#*$file}" != "$list" && echo 1)
if [[ $exists ]]; then

  # check need for update based on update frequency
  update_frequency='As Needed'
  no_update='-- As Needed Never'
  no_update=$(test "${no_update#*$update_frequency}" != "$no_update" && echo 1)
  if [[ ! $no_update ]]; then
    last_update=$(date -d "$(cat datestamp)" '+%s')
    check_date="$(date -d '-'"$update_frequency" '+%s')"
    if [[ "$check_date" -ge "$last_update" ]]; then do_update=1; fi
  fi

# does not exist
else do_update=1; fi

# download if needed
if [[ $do_update = 1 ]]; then
  # fail after 3 attempts
  attempts=0
  until (
    curl -o download/hh_puntos_interes_osm.osm 'https://overpass-api.de/api/interpreter?data=%28node%5B%22historic%22=%22archaeological_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22natural%22=%22spring%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22tourism%22~%22viewpoint|camp_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;%29;%28._;%3E;%29;out;' 2>&1
  ); do
    ((attempts++))
    if (( attempts > 3 )); then echo $?; break; fi
  done
  # record download datestamp
  echo $(date '+%F %T') > datestamp
fi

# load into postGIS
ogr2ogr -lco GEOMETRY_NAME=geom -f PostgreSQL PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" download/hh_puntos_interes_osm.osm
echo success: hh_puntos_interes_osm.osm loaded with ogr2ogr


