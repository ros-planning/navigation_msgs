# Points added to or deleted from a map stored as a point cloud.

# Possible values of type.
uint32 ADD=0
uint32 DELETE=1

# Time of the update, and frame of the points.
std_msgs/Header header

# Type of update, one of ADD or DELETE.
uint32 type

# The points that are added to or deleted from the map.
sensor_msgs/PointCloud2 points
