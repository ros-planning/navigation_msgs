# A 2D map made by projecting a part of a 3D map on the XY plane.

# The projected map.
nav_msgs/OccupancyGrid map

# Only the part of the 3D map with a z coordinate between min_z and max_z was projected.
float64 min_z
float64 max_z
