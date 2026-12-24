from lib import mat
# дерево
mat('wood_l','d1924c',.72,0,0,1,.1); mat('wood','a9652f',.74,0,0,1,.1); mat('wood_d','6e401f',.8,0,0,1,.1); mat('wood_r','a84a22',.72,0,0,1,.1)
mat('plank','92694a',.85,0,0,1,.14); mat('plank_d','4c3a2e',.9,0,0,1,.14); mat('bark','5f4c3d',.95,0,0,5,.14); mat('bark_d','372c29',.95,0,0,5,.14)
mat('bark_t','4a5a58',.95,0,0,5,.14); mat('char','25201f',.95,0,0,5,.12); mat('birch','d8d2c2',.8,0,0,5,.1); mat('stump_in','c89a62',.8,0,0,1,.1)
# металл
mat('iron','5a616b',.42,.85,0,4,.08); mat('iron_d','33373e',.5,.8,0,4,.08); mat('copper','c9713c',.36,.9,0,4,.08); mat('gold','e8ae3c',.3,.95,0,4,.05)
mat('steel','a9b4bf',.28,.95,0,4,.06); mat('rust','7c4630',.8,.4,0,4,.12); mat('black_i','1d1f25',.45,.75,0,4,.06); mat('verdig','4f9a86',.6,.5,0,4,.1)
# плоть, кость, ткань
mat('bone','e2d6b4',.6,0,0,5,.08); mat('bone_d','a8977a',.7,0,0,5,.1); mat('teeth','f3ead0',.35,0,0,0,.05); mat('ghoul','8fa58c',.6,0,0,0,.12); mat('ghoul_d','5d7468',.65,0,0,0,.12)
mat('imp','6b3f7a',.55,0,0,0,.12); mat('imp_l','a36aa8',.5,0,0,0,.1); mat('fur','4b4650',.95,0,0,5,.16); mat('fur_l','857c80',.95,0,0,5,.14); mat('skin_w','b9c4a0',.6,0,0,0,.1)
mat('cloth_r','b0302b',.9,0,0,3,.07); mat('cloth_b','2d6586',.9,0,0,3,.07); mat('linen','d6c6a0',.92,0,0,3,.07); mat('cloth_g','49703a',.9,0,0,3,.08); mat('cloth_v','5b3a72',.9,0,0,3,.07)
mat('cloth_k','2a2732',.92,0,0,3,.08); mat('rope','c0a06a',.95,0,0,3,.1); mat('leather','6f4128',.65,0,0,5,.08); mat('hay','d8b257',.95,0,0,5,.15); mat('cat','2b2a33',.9,0,0,5,.1); mat('cat_w','e6e0d6',.9,0,0,5,.05)
mat('paintA','cfcfcf',.7,0,0,11,.08); mat('paintB','cfcfcf',.8,0,0,23,.07); mat('paintAc','cfcfcf',.85,0,0,13,.07); mat('paintBw','cfcfcf',.7,0,0,21,.08)
# камень, снег, земля
mat('stone','7b8088',.9,0,0,2,.1); mat('stone_d','4b4f5a',.92,0,0,2,.1); mat('stone_w','8f8272',.9,0,0,2,.1); mat('stone_g','4f6f66',.85,0,0,2,.12); mat('stone_b','2b2c36',.7,0,0,2,.1); mat('stone_o','6a4a40',.9,0,0,2,.12)
mat('snow','dfe9f5',.7,0,0,0,.03); mat('moss','6f8f3c',.98,0,0,3,.16); mat('moss_t','3f8073',.98,0,0,3,.16); mat('leaf','4f8a45',.85,0,0,0,.18); mat('leaf_y','c79a2f',.85,0,0,0,.18); mat('leaf_t','2f7d74',.85,0,0,0,.18); mat('needle','2f5a4c',.9,0,0,0,.16)
mat('ice','8fd0ec',.12,0,.6,0,.08); mat('malach','1f9a72',.18,.1,.35,2,.16); mat('malach_l','45e0a4',.12,.1,1.6,0,.12); mat('coal','1b191c',.6,.1,0,2,.1)
mat('glass','bfe3e8',.1,0,.3,0,.04); mat('mush','8d5a86',.6,0,0,0,.1); mat('mush_c','3fd6c8',.4,0,1.8,0,.12); mat('mush_s','cfc4a8',.7,0,0,0,.08); mat('water','2b7f8a',.05,0,.2,0,.05)
# свечение
for n,c,e in (('ember','ff7a22',5),('fire','ffb347',6),('g_cyan','4ff2e2',5),('g_green','7dff5a',5),('g_red','ff3b2e',5),('g_vio','b26bff',5),('g_blue','55a8ff',5),('g_yel','ffd94a',5),('g_white','fff4d8',5),('g_mal','3dffb0',4),('g_win','ffc05a',3.2),('g_ice','a8ecff',3),('lava','ff5a14',4.5)):
    mat(n,c,.5,0,e,0,.04)
