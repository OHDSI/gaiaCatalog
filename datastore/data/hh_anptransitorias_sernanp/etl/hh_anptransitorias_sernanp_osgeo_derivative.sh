#!/bin/bash

# hh_anptransitorias_sernanp_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://geoservicios.sernanp.gob.pe/arcgis/rest/services/base_fisica/peru_sernanp_0102/MapServer/1/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_anptransitorias_sernanp
#
# Created by etl() on 2026-12-02 18:18:59
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_anptransitorias_sernanp/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_anptransitorias_sernanp.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_anptransitorias_sernanp

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_anptransitorias_sernanp.shp.tar.gz
tar -czf derived/hh_anptransitorias_sernanp.shp.tar.gz meta_dcat_hh_anptransitorias_sernanp.json -C derived hh_anptransitorias_sernanp.shp hh_anptransitorias_sernanp.prj hh_anptransitorias_sernanp.shx hh_anptransitorias_sernanp.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_anptransitorias_sernanp.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_anptransitorias_sernanp.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,zr_codi,zr_nomb,anp_sect,zr_ubpo,anp_suleg,zr_balec,zr_felec,zr_balem,zr_felem,shape,met_link,geom" hh_anptransitorias_sernanp

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_anptransitorias_sernanp.gpkg.tar.gz
tar -czf derived/hh_anptransitorias_sernanp.gpkg.tar.gz meta_dcat_hh_anptransitorias_sernanp.json -C derived hh_anptransitorias_sernanp.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_anptransitorias_sernanp.json
ogr2ogr -f GeoJSON -overwrite derived/hh_anptransitorias_sernanp.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,zr_codi,zr_nomb,anp_sect,zr_ubpo,anp_suleg,zr_balec,zr_felec,zr_balem,zr_felem,shape,met_link,geom" hh_anptransitorias_sernanp

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_anptransitorias_sernanp.geojson.tar.gz
tar -czf derived/hh_anptransitorias_sernanp.geojson.tar.gz meta_dcat_hh_anptransitorias_sernanp.json -C derived hh_anptransitorias_sernanp.json


