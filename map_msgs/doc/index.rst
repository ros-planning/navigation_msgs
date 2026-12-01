map_msgs
========

``map_msgs`` defines messages and services for mapping packages.
They complement the map types of `nav_msgs <https://docs.ros.org/en/rolling/p/nav_msgs/>`_, mainly to update a large map without publishing it again in full.

The most widely used interface is :doc:`map_msgs/msg/OccupancyGridUpdate <interfaces/msg/OccupancyGridUpdate>`: the Nav2 costmaps publish their changes with it, and the Map display of RViz applies it to the map it shows.

.. toctree::
   :maxdepth: 2

   self
   tutorials
   Message definitions </interfaces/message_definitions>
   Service definitions </interfaces/service_definitions>
   Package information </standards>

1. Interfaces
-------------

.. list-table::
   :header-rows: 1
   :widths: 35 65

   * - Interface
     - Description
   * - :doc:`msg/OccupancyGridUpdate <interfaces/msg/OccupancyGridUpdate>`
     - Replaces a rectangular block of cells of a ``nav_msgs/msg/OccupancyGrid``.
   * - :doc:`msg/PointCloud2Update <interfaces/msg/PointCloud2Update>`
     - Points added to or deleted from a map stored as a point cloud.
   * - :doc:`msg/ProjectedMap <interfaces/msg/ProjectedMap>`
     - A 2D occupancy grid made by projecting a slice of a 3D map, between two heights.
   * - :doc:`msg/ProjectedMapInfo <interfaces/msg/ProjectedMapInfo>`
     - Describes such a projection: frame, region and heights.
   * - :doc:`srv/GetMapROI <interfaces/srv/GetMapROI>`
     - Get a region of an occupancy grid map.
   * - :doc:`srv/GetPointMap <interfaces/srv/GetPointMap>`
     - Get a map stored as a point cloud.
   * - :doc:`srv/GetPointMapROI <interfaces/srv/GetPointMapROI>`
     - Get the points of a map stored as a point cloud, in a sphere or a box.
   * - :doc:`srv/SaveMap <interfaces/srv/SaveMap>`
     - Ask a node to save its map to a file.
   * - :doc:`srv/ProjectedMapsInfo <interfaces/srv/ProjectedMapsInfo>`
     - Send the description of the 2D projections of a 3D map.
   * - :doc:`srv/SetMapProjections <interfaces/srv/SetMapProjections>`
     - Get the description of the 2D projections of a 3D map.

.. note::

   The services and the messages other than ``OccupancyGridUpdate`` come from ROS 1 mapping packages.
   No core ROS 2 package provides or uses them, so their exact behavior, for example whether the region of interest of ``GetMapROI`` is centered on ``(x, y)``, depends on the node that implements them.

   Despite their names, ``ProjectedMapsInfo`` *sends* the descriptions of the projections in its request, and ``SetMapProjections`` *returns* them in its response.

2. Updating an occupancy grid
-----------------------------

A ``nav_msgs/msg/OccupancyGrid`` contains the whole map, which can be large: a 100 m x 100 m map with 5 cm cells has 4 million cells.
When only a part of the map changes, publishing a ``map_msgs/msg/OccupancyGridUpdate`` with the new values of the cells that changed is much cheaper.

By convention, the updates are published on the topic of the map with an ``_updates`` suffix, for example ``map`` and ``map_updates``.
This is what the Nav2 costmaps do (``global_costmap/costmap`` and ``global_costmap/costmap_updates``), and the topic on which the Map display of RViz listens by default.

An update replaces a block of ``width`` x ``height`` cells, starting at column ``x`` and row ``y`` of the map:

* ``x``, ``y``, ``width`` and ``height`` are in cells, not in meters. The cell (0, 0) is the first cell of the map, at the origin given in its ``info.origin``.
* ``data`` contains the ``width * height`` new values, in row-major order, with the same meaning as in ``OccupancyGrid``: the probability that the cell is occupied, from 0 to 100, or -1 if it is unknown.
* The block must fit inside the map: an update cannot change the size, the resolution or the origin of the map. To do that, publish a new full map.

A subscriber keeps a copy of the last full map and copies each update into it:

.. code-block:: python

   def apply_update(grid, update):
       """Copy the cells of an OccupancyGridUpdate into the OccupancyGrid it updates."""
       if (update.x < 0 or update.y < 0 or
               update.x + update.width > grid.info.width or
               update.y + update.height > grid.info.height):
           raise ValueError('The update does not fit in the map')
       for row in range(update.height):
           start = (update.y + row) * grid.info.width + update.x
           grid.data[start:start + update.width] = \
               update.data[row * update.width:(row + 1) * update.width]

Updates are only meaningful together with the map they apply to, so:

* A subscriber must ignore updates until it has received a full map, and replace its copy whenever a new full map arrives.
* A subscriber that joins late, or that misses an update, has a wrong map until the next full map.
  Publishers usually publish the map with the ``TRANSIENT_LOCAL`` durability, so that late subscribers get the last full map, and publish the full map again from time to time, or when it changes a lot.

See the :doc:`Tutorials/Publishing-Map-Updates-Python` tutorial for a complete publisher.
