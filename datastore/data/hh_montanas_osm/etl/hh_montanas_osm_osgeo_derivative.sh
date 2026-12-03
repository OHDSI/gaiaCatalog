#!/bin/bash

# hh_montanas_osm_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://overpass-api.de/api/interpreter?data=%28node%5B%22natural%22=%22peak%22%5D%28-10.7,-77.33,-9.8,-76.55%29;%29;%28._;%3E;%29;out;
# Destination postGIS table: hh_montanas_osm
#
# Created by etl() on 2026-12-02 18:20:13
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_montanas_osm/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_montanas_osm.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_montanas_osm

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_montanas_osm.shp.tar.gz
tar -czf derived/hh_montanas_osm.shp.tar.gz meta_dcat_hh_montanas_osm.json -C derived hh_montanas_osm.shp hh_montanas_osm.prj hh_montanas_osm.shx hh_montanas_osm.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_montanas_osm.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_montanas_osm.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "osm_id,name,highway,other_tags,geom" hh_montanas_osm

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_montanas_osm.gpkg.tar.gz
tar -czf derived/hh_montanas_osm.gpkg.tar.gz meta_dcat_hh_montanas_osm.json -C derived hh_montanas_osm.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_montanas_osm.json
ogr2ogr -f GeoJSON -overwrite derived/hh_montanas_osm.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "osm_id,name,highway,other_tags,geom" hh_montanas_osm

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_montanas_osm.geojson.tar.gz
tar -czf derived/hh_montanas_osm.geojson.tar.gz meta_dcat_hh_montanas_osm.json -C derived hh_montanas_osm.json


