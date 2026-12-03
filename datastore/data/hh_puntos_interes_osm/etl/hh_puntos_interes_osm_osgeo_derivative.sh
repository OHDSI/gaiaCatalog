#!/bin/bash

# hh_puntos_interes_osm_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://overpass-api.de/api/interpreter?data=%28node%5B%22historic%22=%22archaeological_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22natural%22=%22spring%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22tourism%22~%22viewpoint|camp_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;%29;%28._;%3E;%29;out;
# Destination postGIS table: hh_puntos_interes_osm
#
# Created by etl() on 2026-12-02 18:20:22
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_puntos_interes_osm/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_puntos_interes_osm.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_puntos_interes_osm

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_puntos_interes_osm.shp.tar.gz
tar -czf derived/hh_puntos_interes_osm.shp.tar.gz meta_dcat_hh_puntos_interes_osm.json -C derived hh_puntos_interes_osm.shp hh_puntos_interes_osm.prj hh_puntos_interes_osm.shx hh_puntos_interes_osm.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_puntos_interes_osm.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_puntos_interes_osm.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "osm_id,name,highway,other_tags,geom" hh_puntos_interes_osm

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_puntos_interes_osm.gpkg.tar.gz
tar -czf derived/hh_puntos_interes_osm.gpkg.tar.gz meta_dcat_hh_puntos_interes_osm.json -C derived hh_puntos_interes_osm.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_puntos_interes_osm.json
ogr2ogr -f GeoJSON -overwrite derived/hh_puntos_interes_osm.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "osm_id,name,highway,other_tags,geom" hh_puntos_interes_osm

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_puntos_interes_osm.geojson.tar.gz
tar -czf derived/hh_puntos_interes_osm.geojson.tar.gz meta_dcat_hh_puntos_interes_osm.json -C derived hh_puntos_interes_osm.json


