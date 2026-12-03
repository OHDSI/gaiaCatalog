#!/bin/bash

# hh_provincias_minam_postgis_derivative.sh
# Finish ETL into postGIS from postgis_derivative_postgis container
#
# Data source: https://geoservidorperu.minam.gob.pe/arcgis/rest/services/ServicioBase/MapServer/13/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&where=1%3D1&outSR=4326&f=geojson
# Destination postGIS table: hh_provincias_minam
#
# Created by etl() on 2026-12-02 18:19:55
# Do not edit directly

# Move into correct directory
cd /data/hh_provincias_minam/


