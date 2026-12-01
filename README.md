# Navigation Messages

This repository contains messages used by mapping and navigation packages:

* [map_msgs](map_msgs): messages and services for mapping packages, mainly `OccupancyGridUpdate`, to update a `nav_msgs/OccupancyGrid` map without publishing it again in full.
  See the [documentation](https://docs.ros.org/en/rolling/p/map_msgs/).

`move_base_msgs`, the action of the ROS 1 `move_base` node, only exists in the [ros1](https://github.com/ros-planning/navigation_msgs/tree/ros1) branch.
In ROS 2, use the [`NavigateToPose`](https://github.com/ros-navigation/navigation2/blob/main/nav2_msgs/action/NavigateToPose.action) action of [Nav2](https://docs.nav2.org/) instead.
