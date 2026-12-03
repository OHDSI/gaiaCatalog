#!/bin/bash

# hh_redhidrica_idep_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://www.idep.gob.pe/geoportal/rest/services/SERVICIOS_IGN/HIDROGRAFIA_100K/MapServer/0/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_redhidrica_idep
#
# Created by etl() on 2026-12-02 18:19:47
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_redhidrica_idep/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_redhidrica_idep.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_redhidrica_idep

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_redhidrica_idep.shp.tar.gz
tar -czf derived/hh_redhidrica_idep.shp.tar.gz meta_dcat_hh_redhidrica_idep.json -C derived hh_redhidrica_idep.shp hh_redhidrica_idep.prj hh_redhidrica_idep.shx hh_redhidrica_idep.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_redhidrica_idep.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_redhidrica_idep.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "longitud,objectid,rasgo_prin,rasgo_secu,nombre,cuenca,caract,obs,provincia,dpto,distrito,cod_facc,cod_ign,geom" hh_redhidrica_idep

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_redhidrica_idep.gpkg.tar.gz
tar -czf derived/hh_redhidrica_idep.gpkg.tar.gz meta_dcat_hh_redhidrica_idep.json -C derived hh_redhidrica_idep.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_redhidrica_idep.json
ogr2ogr -f GeoJSON -overwrite derived/hh_redhidrica_idep.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "longitud,objectid,rasgo_prin,rasgo_secu,nombre,cuenca,caract,obs,provincia,dpto,distrito,cod_facc,cod_ign,geom" hh_redhidrica_idep

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_redhidrica_idep.geojson.tar.gz
tar -czf derived/hh_redhidrica_idep.geojson.tar.gz meta_dcat_hh_redhidrica_idep.json -C derived hh_redhidrica_idep.json


