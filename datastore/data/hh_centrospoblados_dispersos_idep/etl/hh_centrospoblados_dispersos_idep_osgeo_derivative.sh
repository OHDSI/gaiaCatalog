#!/bin/bash

# hh_centrospoblados_dispersos_idep_osgeo_derivative.sh
# Finish ETL into postGIS from osgeo_derivative_postgis container
#
# Data source: https://www.idep.gob.pe/geoportal/rest/services/DATOS_GEOESPACIALES/CENTROS_POBLADOS_DISPERSOS/FeatureServer/0/query?where=1%3D1&geometry=%22xmin%22%3A-77.33%2C%22ymin%22%3A-10.7%2C%22xmax%22%3A-76.55%2C%22ymax%22%3A-9.8&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=*&where=1%3D1&outSR=4326&f=geojson
# Destination postGIS table: hh_centrospoblados_dispersos_idep
#
# Created by etl() on 2026-12-02 18:20:09
# Do not edit directly

# Move into corrrect directory and create derivative directory in data package on osgeo
cd /data/hh_centrospoblados_dispersos_idep/
mkdir -p derived

# Create shapefile of table in derivate directory on osgeo 
ogr2ogr -f "ESRI Shapefile" -overwrite derived/hh_centrospoblados_dispersos_idep.shp PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" hh_centrospoblados_dispersos_idep

# Create downloadable tarfile of shp in derivative directory on osgeo
rm -f derived/hh_centrospoblados_dispersos_idep.shp.tar.gz
tar -czf derived/hh_centrospoblados_dispersos_idep.shp.tar.gz meta_dcat_hh_centrospoblados_dispersos_idep.json -C derived hh_centrospoblados_dispersos_idep.shp hh_centrospoblados_dispersos_idep.prj hh_centrospoblados_dispersos_idep.shx hh_centrospoblados_dispersos_idep.dbf

# Create gpkg of table in derivate directory on osgeo 
rm -f derived/hh_centrospoblados_dispersos_idep.gpkg
ogr2ogr -f GPKG -overwrite derived/hh_centrospoblados_dispersos_idep.gpkg PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "fuente,descarga,gid,cod_dpto,nom_dpto,cod_prov,nom_prov,cod_dist,nom_dist,cod_ccpp,nom_ccpp,num_viv_pa,num_hogare,pob_total,c5_p2_2,gr_edad_1,gr_edad_2,gr_edad_3,gr_edad_4,gr_edad_5,c5_p8_6,c5_p9_3,c5_p9_4,c5_p9_5,c5_p9_6,c5_p12_2,p_sex_m,p_ge_0a14,p_ge_15a29,p_ge_30a44,p_ge_45a64,p_ge_65ym,p_af_ning,p_dl_hab,p_dl_mov,p_dl_ent,p_dl_rel,p_lees_no,c2_p3_1,c2_p3_3,c2_p3_4,c2_p3_5,c2_p3_7,c2_p5_6,c2_p12_1,c3_p1_2,c3_p1_5,vs_agua_rp,pvs_agua_r,vs_sh,pvs_sh,vs_aelec,pvs_aelec,pv_ptierra,ph_lenna,hs_pclptb,phs_pclptb,hs_tcelu,phs_tcelu,hs_inter,phs_inter,pv_ladri,pv_adobe,pv_tapia,pv_quin,pv_mader,pv_1hab,ph_gasb,viv_pa_op,tipo,cod_tipo,id_ccpp,dpto,prov,dist,ccpp,pob_et14,pob_et14_p,pob_ocup,pob_ocup_p,epatro,epatro_p,indep,indep_p,emple,emple_p,obre,obre_p,negfam,negfam_p,thog,thog_p,cp_etiq,geom" hh_centrospoblados_dispersos_idep

# Create downloadable tarfile of gpkg in derivative directory on osgeo
rm -f derived/hh_centrospoblados_dispersos_idep.gpkg.tar.gz
tar -czf derived/hh_centrospoblados_dispersos_idep.gpkg.tar.gz meta_dcat_hh_centrospoblados_dispersos_idep.json -C derived hh_centrospoblados_dispersos_idep.gpkg

# Create geojson of table in derivate directory on osgeo 
rm -f derived/hh_centrospoblados_dispersos_idep.json
ogr2ogr -f GeoJSON -overwrite derived/hh_centrospoblados_dispersos_idep.json PG:"dbname=$POSTGRES_DB port=$POSTGRES_PORT user=$POSTGRES_USER password=$POSTGRES_PASSWORD host='gaia-db'" -select "fuente,descarga,gid,cod_dpto,nom_dpto,cod_prov,nom_prov,cod_dist,nom_dist,cod_ccpp,nom_ccpp,num_viv_pa,num_hogare,pob_total,c5_p2_2,gr_edad_1,gr_edad_2,gr_edad_3,gr_edad_4,gr_edad_5,c5_p8_6,c5_p9_3,c5_p9_4,c5_p9_5,c5_p9_6,c5_p12_2,p_sex_m,p_ge_0a14,p_ge_15a29,p_ge_30a44,p_ge_45a64,p_ge_65ym,p_af_ning,p_dl_hab,p_dl_mov,p_dl_ent,p_dl_rel,p_lees_no,c2_p3_1,c2_p3_3,c2_p3_4,c2_p3_5,c2_p3_7,c2_p5_6,c2_p12_1,c3_p1_2,c3_p1_5,vs_agua_rp,pvs_agua_r,vs_sh,pvs_sh,vs_aelec,pvs_aelec,pv_ptierra,ph_lenna,hs_pclptb,phs_pclptb,hs_tcelu,phs_tcelu,hs_inter,phs_inter,pv_ladri,pv_adobe,pv_tapia,pv_quin,pv_mader,pv_1hab,ph_gasb,viv_pa_op,tipo,cod_tipo,id_ccpp,dpto,prov,dist,ccpp,pob_et14,pob_et14_p,pob_ocup,pob_ocup_p,epatro,epatro_p,indep,indep_p,emple,emple_p,obre,obre_p,negfam,negfam_p,thog,thog_p,cp_etiq,geom" hh_centrospoblados_dispersos_idep

# Create downloadable tarfile of geojson in derivative directory on osgeo
rm -f derived/hh_centrospoblados_dispersos_idep.geojson.tar.gz
tar -czf derived/hh_centrospoblados_dispersos_idep.geojson.tar.gz meta_dcat_hh_centrospoblados_dispersos_idep.json -C derived hh_centrospoblados_dispersos_idep.json


