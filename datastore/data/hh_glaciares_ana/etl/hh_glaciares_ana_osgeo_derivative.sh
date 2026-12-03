#!/bin/bash

# hh_glaciares_ana_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://geosnirh.ana.gob.pe/server/rest/services/P%C3%BAblico/Glaciares/MapServer/39/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&returnGeometry=true&outSR=4326&f=geojson
# Destination postGIS table: hh_glaciares_ana
#
# Created by etl() on 2026-12-02 18:20:26
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_glaciares_ana/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_glaciares_ana.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_glaciares_ana

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_glaciares_ana.shp.tar.gz
tar -czf derived/hh_glaciares_ana.shp.tar.gz meta_dcat_hh_glaciares_ana.json -C derived hh_glaciares_ana.shp hh_glaciares_ana.prj hh_glaciares_ana.shx hh_glaciares_ana.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_glaciares_ana.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_glaciares_ana.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "id,nombre,area_km2,cordillera,fecha_ims,cod_uh1,cod_uh2,ident,cod_uh3,a_gla_uh1,a_gla_uh2,a_gla_uh3,nombre_uh1,cod_glac,geom" hh_glaciares_ana

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_glaciares_ana.gpkg.tar.gz
tar -czf derived/hh_glaciares_ana.gpkg.tar.gz meta_dcat_hh_glaciares_ana.json -C derived hh_glaciares_ana.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_glaciares_ana.json
ogr2ogr -f GeoJSON -overwrite derived/hh_glaciares_ana.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "id,nombre,area_km2,cordillera,fecha_ims,cod_uh1,cod_uh2,ident,cod_uh3,a_gla_uh1,a_gla_uh2,a_gla_uh3,nombre_uh1,cod_glac,geom" hh_glaciares_ana

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_glaciares_ana.geojson.tar.gz
tar -czf derived/hh_glaciares_ana.geojson.tar.gz meta_dcat_hh_glaciares_ana.json -C derived hh_glaciares_ana.json


