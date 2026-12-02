# Single typical corner. Add -cap_table / -qrc_tech to the rc corner if the
# reference encounter.conf names one (see the discovery commands below).
create_library_set    -name lib_typ -timing [list $::env(LIB_FILE)]
create_rc_corner      -name rc_typ  -T 25
create_delay_corner   -name dc_typ  -library_set lib_typ -rc_corner rc_typ
create_constraint_mode -name cm     -sdc_files [list $::env(SDC_FILE)]
create_analysis_view  -name av_typ  -constraint_mode cm -delay_corner dc_typ
set_analysis_view -setup av_typ -hold av_typ
