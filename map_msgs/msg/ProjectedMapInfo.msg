# Describes a 2D map made by projecting a part of a 3D map on the XY plane.

# Frame in which the region below is defined.
string frame_id

# Position and size of the projected region in the XY plane, in meters.
float64 x
float64 y
float64 width
float64 height

# Only the part of the 3D map with a z coordinate between min_z and max_z is projected.
float64 min_z
float64 max_z
