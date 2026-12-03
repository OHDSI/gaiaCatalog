#!/bin/bash

# hh_capitaldistrital_minam_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://www.idep.gob.pe/geoportal/rest/services/DATOS_GEOESPACIALES/CENTROS_POBLADOS/FeatureServer/2/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_capitaldistrital_minam
#
# Created by etl() on 2026-12-02 18:19:25
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_capitaldistrital_minam/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_capitaldistrital_minam.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_capitaldistrital_minam

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_capitaldistrital_minam.shp.tar.gz
tar -czf derived/hh_capitaldistrital_minam.shp.tar.gz meta_dcat_hh_capitaldistrital_minam.json -C derived hh_capitaldistrital_minam.shp hh_capitaldistrital_minam.prj hh_capitaldistrital_minam.shx hh_capitaldistrital_minam.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_capitaldistrital_minam.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_capitaldistrital_minam.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,nom_poblad,fuente,f_code,código,cat_poblad,dist,prov,dep,cód_hoja,cód_int,categoría,x_coord,y_coord,geom" hh_capitaldistrital_minam

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_capitaldistrital_minam.gpkg.tar.gz
tar -czf derived/hh_capitaldistrital_minam.gpkg.tar.gz meta_dcat_hh_capitaldistrital_minam.json -C derived hh_capitaldistrital_minam.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_capitaldistrital_minam.json
ogr2ogr -f GeoJSON -overwrite derived/hh_capitaldistrital_minam.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,nom_poblad,fuente,f_code,código,cat_poblad,dist,prov,dep,cód_hoja,cód_int,categoría,x_coord,y_coord,geom" hh_capitaldistrital_minam

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_capitaldistrital_minam.geojson.tar.gz
tar -czf derived/hh_capitaldistrital_minam.geojson.tar.gz meta_dcat_hh_capitaldistrital_minam.json -C derived hh_capitaldistrital_minam.json


