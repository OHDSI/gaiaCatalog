#!/bin/bash

# hh_centrospoblados_inei_postgis_derivative.sh
# Finish ETL into postGIS from postgis_derivative_postgis container
#
# Data source: https://maps.inei.gob.pe/T10Limites/ows?service=WFS&version=2.0.0&request=GetFeature&typeName=T10Limites:ig_cpoblado&OUTPUTFORMAT=application/json&bbox=-77.33,-10.7,-76.55,-9.8,EPSG:4326
# Destination postGIS table: hh_centrospoblados_inei
#
# Created by etl() on 2026-12-02 18:18:51
# Do not edit directly

# Move into correct directory
cd /data/hh_centrospoblados_inei/


