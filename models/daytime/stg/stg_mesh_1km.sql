{# 1km メッシュのポリゴン。e_stat の境界データから読む。 #}
SELECT mesh_code, geometry
FROM e_stat.boundary.mesh_1km_boundaries
