# A partial update of a map published as a nav_msgs/OccupancyGrid.
#
# It replaces the values of a rectangular block of cells of the map, so a
# large map can be kept up to date without publishing it again in full.
# It is usually published on the topic of the map with an "_updates" suffix,
# for example "map" and "map_updates".

# Time of the update, and frame of the map.
std_msgs/Header header

# Column (x) and row (y) of the first cell of the block, in cells.
# The cell (0, 0) is the first cell of the map, at its origin.
int32 x
int32 y

# Size of the block, in cells. The block must fit inside the map.
uint32 width
uint32 height

# The new values of the cells of the block, in row-major order, starting with the cell (x, y).
# It has width * height values, with the same meaning as in nav_msgs/OccupancyGrid:
# the probability that the cell is occupied, from 0 to 100, or -1 if it is unknown.
int8[] data
