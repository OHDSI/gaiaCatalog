#!/bin/bash

# hh_rvdepartamental_ign_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://geoservidorperu.minam.gob.pe/arcgis/rest/services/Servicio_Degradacion_tematicas/MapServer/2/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_rvdepartamental_ign
#
# Created by etl() on 2026-12-02 18:19:38
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_rvdepartamental_ign/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_rvdepartamental_ign.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_rvdepartamental_ign

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_rvdepartamental_ign.shp.tar.gz
tar -czf derived/hh_rvdepartamental_ign.shp.tar.gz meta_dcat_hh_rvdepartamental_ign.json -C derived hh_rvdepartamental_ign.shp hh_rvdepartamental_ign.prj hh_rvdepartamental_ign.shx hh_rvdepartamental_ign.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_rvdepartamental_ign.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_rvdepartamental_ign.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,longitud,dpto,ruta_d044,red_044,supercicie,geom" hh_rvdepartamental_ign

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_rvdepartamental_ign.gpkg.tar.gz
tar -czf derived/hh_rvdepartamental_ign.gpkg.tar.gz meta_dcat_hh_rvdepartamental_ign.json -C derived hh_rvdepartamental_ign.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_rvdepartamental_ign.json
ogr2ogr -f GeoJSON -overwrite derived/hh_rvdepartamental_ign.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,longitud,dpto,ruta_d044,red_044,supercicie,geom" hh_rvdepartamental_ign

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_rvdepartamental_ign.geojson.tar.gz
tar -czf derived/hh_rvdepartamental_ign.geojson.tar.gz meta_dcat_hh_rvdepartamental_ign.json -C derived hh_rvdepartamental_ign.json


