# map_msgs

`map_msgs` defines messages and services for mapping packages.
The most widely used one is `map_msgs/msg/OccupancyGridUpdate`, which replaces a rectangular block of cells of a `nav_msgs/msg/OccupancyGrid`, so a large map can be updated without publishing it again in full.
For example, the Nav2 costmaps publish their changes with it, and the Map display of RViz applies them.

```console
$ ros2 interface show map_msgs/msg/OccupancyGridUpdate
```

## Documentation

The full documentation, including the description of each interface and a tutorial, is in the [doc](https://github.com/ros-planning/navigation_msgs/blob/rolling/map_msgs/doc/index.rst) directory and it is published at [docs.ros.org](https://docs.ros.org/en/rolling/p/map_msgs/).

To build it locally, [install rosdoc2](https://github.com/ros-infrastructure/rosdoc2#installation) and run:

```console
rosdoc2 build --package-path .
```

The result is written to `docs_output/map_msgs/index.html`.

This package provides a preliminary implementation of messages defined
in the work-in-progress REP 129. For more information, please have a
look at the
[pull request](https://github.com/ros-infrastructure/rep/pull/8/files).
