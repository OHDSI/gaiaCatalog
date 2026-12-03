#!/bin/bash

# hh_puntos_interes_osm_postgis_derivative.sh
# Finish ETL into postGIS from postgis_derivative_postgis container
#
# Data source: https://overpass-api.de/api/interpreter?data=%28node%5B%22historic%22=%22archaeological_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22natural%22=%22spring%22%5D%28-10.7,-77.33,-9.8,-76.55%29;node%5B%22tourism%22~%22viewpoint|camp_site%22%5D%28-10.7,-77.33,-9.8,-76.55%29;%29;%28._;%3E;%29;out;
# Destination postGIS table: hh_puntos_interes_osm
#
# Created by etl() on 2026-12-02 18:20:22
# Do not edit directly

# Move into correct directory
cd /data/hh_puntos_interes_osm/


