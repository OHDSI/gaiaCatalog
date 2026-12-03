#!/bin/bash

# hh_centrospoblados_inei_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://maps.inei.gob.pe/T10Limites/ows?service=WFS&version=2.0.0&request=GetFeature&typeName=T10Limites:ig_cpoblado&OUTPUTFORMAT=application/json&bbox=-77.33,-10.7,-76.55,-9.8,EPSG:4326
# Destination postGIS table: hh_centrospoblados_inei
#
# Created by etl() on 2026-12-02 18:18:51
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_centrospoblados_inei/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_centrospoblados_inei.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_centrospoblados_inei

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_centrospoblados_inei.shp.tar.gz
tar -czf derived/hh_centrospoblados_inei.shp.tar.gz meta_dcat_hh_centrospoblados_inei.json -C derived hh_centrospoblados_inei.shp hh_centrospoblados_inei.prj hh_centrospoblados_inei.shx hh_centrospoblados_inei.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_centrospoblados_inei.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_centrospoblados_inei.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,shape,ubigeo,codccpp,latitud,longitud,altitud,poblacion,idccpp,nombccpp,area,nombdep,nombprov,nombdist,totalviv,codvraem,nomdist,nomprov,nomdep,ceco_1001,ceco_1002,ceco_1301,viv_1002,viv_1004,viv_1012,viv_1018,viv_1302,viv_1304,geom" hh_centrospoblados_inei

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_centrospoblados_inei.gpkg.tar.gz
tar -czf derived/hh_centrospoblados_inei.gpkg.tar.gz meta_dcat_hh_centrospoblados_inei.json -C derived hh_centrospoblados_inei.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_centrospoblados_inei.json
ogr2ogr -f GeoJSON -overwrite derived/hh_centrospoblados_inei.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,shape,ubigeo,codccpp,latitud,longitud,altitud,poblacion,idccpp,nombccpp,area,nombdep,nombprov,nombdist,totalviv,codvraem,nomdist,nomprov,nomdep,ceco_1001,ceco_1002,ceco_1301,viv_1002,viv_1004,viv_1012,viv_1018,viv_1302,viv_1304,geom" hh_centrospoblados_inei

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_centrospoblados_inei.geojson.tar.gz
tar -czf derived/hh_centrospoblados_inei.geojson.tar.gz meta_dcat_hh_centrospoblados_inei.json -C derived hh_centrospoblados_inei.json


