restoreDesign db_tie/08_tie.enc.dat aes128_core
saveNetlist ../cal/aes_lvs.v -includePowerGround -excludeLeafCell
streamOut ../cal/aes_lvs.gds -mapFile ../cal/ncsu.map -merge [glob ../cal/cells/*.gds] -units 1000 -mode ALL
exit
