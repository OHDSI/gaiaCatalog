#!/bin/bash

# hh_catastrominero_ingemmet_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://geocatmin.ingemmet.gob.pe/arcgis/rest/services/SERV_CATASTRO_MINERO_WGS84/MapServer/0/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_catastrominero_ingemmet
#
# Created by etl() on 2026-12-02 18:19:16
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_catastrominero_ingemmet/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_catastrominero_ingemmet.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_catastrominero_ingemmet

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_catastrominero_ingemmet.shp.tar.gz
tar -czf derived/hh_catastrominero_ingemmet.shp.tar.gz meta_dcat_hh_catastrominero_ingemmet.json -C derived hh_catastrominero_ingemmet.shp hh_catastrominero_ingemmet.prj hh_catastrominero_ingemmet.shx hh_catastrominero_ingemmet.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_catastrominero_ingemmet.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_catastrominero_ingemmet.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,codigou,fec_denu,concesion,tit_conces,hectagis,estado,d_estado,hor_denu,carta,zona,demagis,observ,leyenda,estado_minem,resol_exti,fecha_resol_exti,desic_resol_ext,ubica_exp,califica,sustancia,depa,provi,distri,direccion,hasdatum,fecha_actualizacion,geom" hh_catastrominero_ingemmet

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_catastrominero_ingemmet.gpkg.tar.gz
tar -czf derived/hh_catastrominero_ingemmet.gpkg.tar.gz meta_dcat_hh_catastrominero_ingemmet.json -C derived hh_catastrominero_ingemmet.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_catastrominero_ingemmet.json
ogr2ogr -f GeoJSON -overwrite derived/hh_catastrominero_ingemmet.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "objectid,codigou,fec_denu,concesion,tit_conces,hectagis,estado,d_estado,hor_denu,carta,zona,demagis,observ,leyenda,estado_minem,resol_exti,fecha_resol_exti,desic_resol_ext,ubica_exp,califica,sustancia,depa,provi,distri,direccion,hasdatum,fecha_actualizacion,geom" hh_catastrominero_ingemmet

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_catastrominero_ingemmet.geojson.tar.gz
tar -czf derived/hh_catastrominero_ingemmet.geojson.tar.gz meta_dcat_hh_catastrominero_ingemmet.json -C derived hh_catastrominero_ingemmet.json


