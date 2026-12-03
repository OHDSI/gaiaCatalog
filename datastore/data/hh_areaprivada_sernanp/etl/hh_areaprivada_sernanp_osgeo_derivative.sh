#!/bin/bash

# hh_areaprivada_sernanp_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://geoservicios.sernanp.gob.pe/arcgis/rest/services/base_fisica/peru_sernanp_0102/MapServer/3/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_areaprivada_sernanp
#
# Created by etl() on 2026-12-02 18:19:08
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_areaprivada_sernanp/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_areaprivada_sernanp.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_areaprivada_sernanp

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_areaprivada_sernanp.shp.tar.gz
tar -czf derived/hh_areaprivada_sernanp.shp.tar.gz meta_dcat_hh_areaprivada_sernanp.json -C derived hh_areaprivada_sernanp.shp hh_areaprivada_sernanp.prj hh_areaprivada_sernanp.shx hh_areaprivada_sernanp.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_areaprivada_sernanp.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_areaprivada_sernanp.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,acp_codi,acp_nomb,acp_suleg,acp_balec,acp_felec,acp_balem,acp_felem,acp_fecad,acp_ubpo,acp_titu,acp_tipro,acp_tirec,acp_pareg,shape,met_link,acp_id,geom" hh_areaprivada_sernanp

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_areaprivada_sernanp.gpkg.tar.gz
tar -czf derived/hh_areaprivada_sernanp.gpkg.tar.gz meta_dcat_hh_areaprivada_sernanp.json -C derived hh_areaprivada_sernanp.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_areaprivada_sernanp.json
ogr2ogr -f GeoJSON -overwrite derived/hh_areaprivada_sernanp.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,acp_codi,acp_nomb,acp_suleg,acp_balec,acp_felec,acp_balem,acp_felem,acp_fecad,acp_ubpo,acp_titu,acp_tipro,acp_tirec,acp_pareg,shape,met_link,acp_id,geom" hh_areaprivada_sernanp

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_areaprivada_sernanp.geojson.tar.gz
tar -czf derived/hh_areaprivada_sernanp.geojson.tar.gz meta_dcat_hh_areaprivada_sernanp.json -C derived hh_areaprivada_sernanp.json


