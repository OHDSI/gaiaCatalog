#!/bin/bash

# hh_catastrorural_midagri_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://georural.midagri.gob.pe/geoservicios/rest/services/public/Catastro_Rural/MapServer/0/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_catastrorural_midagri
#
# Created by etl() on 2026-12-02 18:19:12
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_catastrorural_midagri/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_catastrorural_midagri.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_catastrorural_midagri

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_catastrorural_midagri.shp.tar.gz
tar -czf derived/hh_catastrorural_midagri.shp.tar.gz meta_dcat_hh_catastrorural_midagri.json -C derived hh_catastrorural_midagri.shp hh_catastrorural_midagri.prj hh_catastrorural_midagri.shx hh_catastrorural_midagri.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_catastrorural_midagri.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_catastrorural_midagri.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,id_dist,cod_predio_sset,observacion,num_predio,cod_predio,hoja,area_ha,perimetro,centroid_e,centroid_n,origen,datum,calculo,id_plano,shape,st_area(shape),st_length(shape),cod_proy,geom" hh_catastrorural_midagri

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_catastrorural_midagri.gpkg.tar.gz
tar -czf derived/hh_catastrorural_midagri.gpkg.tar.gz meta_dcat_hh_catastrorural_midagri.json -C derived hh_catastrorural_midagri.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_catastrorural_midagri.json
ogr2ogr -f GeoJSON -overwrite derived/hh_catastrorural_midagri.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,id_dist,cod_predio_sset,observacion,num_predio,cod_predio,hoja,area_ha,perimetro,centroid_e,centroid_n,origen,datum,calculo,id_plano,shape,st_area(shape),st_length(shape),cod_proy,geom" hh_catastrorural_midagri

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_catastrorural_midagri.geojson.tar.gz
tar -czf derived/hh_catastrorural_midagri.geojson.tar.gz meta_dcat_hh_catastrorural_midagri.json -C derived hh_catastrorural_midagri.json


