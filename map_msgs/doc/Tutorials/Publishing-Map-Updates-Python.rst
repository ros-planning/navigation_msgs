Publishing map updates (Python)
===============================

Overview
--------

This tutorial writes a node that publishes a map as a ``nav_msgs/msg/OccupancyGrid``, and then updates parts of it with ``map_msgs/msg/OccupancyGridUpdate`` messages, as a mapping or exploration node would do.
The result is displayed in RViz, which applies the updates to the map as they arrive.

Prerequisites
-------------

This tutorial assumes you have a working knowledge of ROS 2 and that RViz is installed.

If you have not done so already `create a workspace <https://docs.ros.org/en/rolling/ROS-Framework/client-libraries/Working-with-Client-Libraries/Creating-A-Workspace/Creating-A-Workspace.html>`_.

1. Create a package
-------------------

In the ``src`` directory of your workspace, create a Python package that depends on ``map_msgs``:

.. code-block:: console

   $ ros2 pkg create --build-type ament_python --license Apache-2.0 map_updates_tutorial \
       --dependencies rclpy nav_msgs map_msgs

2. Write the node
-----------------

Create the file ``map_updates_tutorial/map_updates_tutorial/map_updater.py`` with the following content:

.. code-block:: python

   from map_msgs.msg import OccupancyGridUpdate
   from nav_msgs.msg import OccupancyGrid
   import rclpy
   from rclpy.executors import ExternalShutdownException
   from rclpy.node import Node
   from rclpy.qos import DurabilityPolicy, QoSProfile

   UNKNOWN = -1
   FREE = 0
   OCCUPIED = 100


   class MapUpdater(Node):

       def __init__(self):
           super().__init__('map_updater')

           # Late subscribers, like RViz, still get the last full map
           map_qos = QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL)
           self.map_pub = self.create_publisher(OccupancyGrid, 'map', map_qos)
           self.update_pub = self.create_publisher(OccupancyGridUpdate, 'map_updates', 10)

           # A 10 m x 10 m map with 5 cm cells, entirely unknown
           self.map = OccupancyGrid()
           self.map.header.frame_id = 'map'
           self.map.info.resolution = 0.05
           self.map.info.width = 200
           self.map.info.height = 200
           self.map.data = [UNKNOWN] * (self.map.info.width * self.map.info.height)
           self.publish_map()

           self.block = 0
           self.timer = self.create_timer(0.2, self.explore_next_block)

       def publish_map(self):
           self.map.header.stamp = self.get_clock().now().to_msg()
           self.map_pub.publish(self.map)

       def explore_next_block(self):
           # Reveal the map in blocks of 40 x 40 cells, row after row
           size = 40
           blocks_per_row = self.map.info.width // size
           if self.block == blocks_per_row * (self.map.info.height // size):
               self.timer.cancel()
               return

           update = OccupancyGridUpdate()
           update.header.stamp = self.get_clock().now().to_msg()
           update.header.frame_id = self.map.header.frame_id
           update.x = (self.block % blocks_per_row) * size
           update.y = (self.block // blocks_per_row) * size
           update.width = size
           update.height = size

           # Free cells, with an obstacle on the diagonal of the block
           update.data = [
               OCCUPIED if row == column else FREE
               for row in range(size) for column in range(size)]
           self.update_pub.publish(update)

           # Keep the full map up to date, and publish it again after each row of blocks
           for row in range(size):
               start = (update.y + row) * self.map.info.width + update.x
               self.map.data[start:start + size] = update.data[row * size:(row + 1) * size]
           if update.x + size == self.map.info.width:
               self.publish_map()

           self.block += 1


   def main():
       try:
           with rclpy.init():
               rclpy.spin(MapUpdater())
       except (KeyboardInterrupt, ExternalShutdownException):
           pass


   if __name__ == '__main__':
       main()

3. Examine the code
-------------------

.. code-block:: python

           # Late subscribers, like RViz, still get the last full map
           map_qos = QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL)
           self.map_pub = self.create_publisher(OccupancyGrid, 'map', map_qos)
           self.update_pub = self.create_publisher(OccupancyGridUpdate, 'map_updates', 10)

The full map is published on ``map`` with the ``TRANSIENT_LOCAL`` durability: a subscriber that starts later, such as RViz, still receives the last full map.
The updates are published on ``map_updates``, the name of the map topic with the ``_updates`` suffix, which is where RViz expects them.

.. code-block:: python

           # A 10 m x 10 m map with 5 cm cells, entirely unknown
           self.map = OccupancyGrid()
           self.map.header.frame_id = 'map'
           self.map.info.resolution = 0.05
           self.map.info.width = 200
           self.map.info.height = 200
           self.map.data = [UNKNOWN] * (self.map.info.width * self.map.info.height)
           self.publish_map()

The initial map is 200 x 200 cells of 5 cm, all unknown (-1).

.. code-block:: python

           update = OccupancyGridUpdate()
           update.header.stamp = self.get_clock().now().to_msg()
           update.header.frame_id = self.map.header.frame_id
           update.x = (self.block % blocks_per_row) * size
           update.y = (self.block // blocks_per_row) * size
           update.width = size
           update.height = size

           # Free cells, with an obstacle on the diagonal of the block
           update.data = [
               OCCUPIED if row == column else FREE
               for row in range(size) for column in range(size)]
           self.update_pub.publish(update)

Every 0.2 seconds, an update replaces a block of 40 x 40 cells.
``x``, ``y``, ``width`` and ``height`` are in cells, and ``data`` contains the ``40 * 40`` new values row after row: free cells (0), with an obstacle (100) on the diagonal of the block.

.. code-block:: python

           # Keep the full map up to date, and publish it again after each row of blocks
           for row in range(size):
               start = (update.y + row) * self.map.info.width + update.x
               self.map.data[start:start + size] = update.data[row * size:(row + 1) * size]
           if update.x + size == self.map.info.width:
               self.publish_map()

The node also applies the update to its own copy of the map, and publishes the full map again after each row of blocks.
A subscriber that missed some updates, for example because it started late, gets a correct map again at the next full map.

4. Add an entry point
---------------------

Add the node to the ``console_scripts`` of ``setup.py``:

.. code-block:: python

   entry_points={
       'console_scripts': [
           'map_updater = map_updates_tutorial.map_updater:main',
       ],
   },

5. Build and run
----------------

Build the package from the root of your workspace and source it:

.. code-block:: console

   $ colcon build --packages-select map_updates_tutorial
   $ source install/setup.bash

Start RViz:

.. code-block:: console

   $ rviz2

In RViz:

#. Set the **Fixed Frame** in **Global Options** to ``map``.
#. Click **Add**, select the **By topic** tab and choose **Map** under ``/map``.
#. Expand **Topic** in the new **Map** display and set **Durability Policy** to **Transient Local**.

The **Update Topic** of the display is set to ``/map_updates`` automatically.

Then, in another terminal, start the node:

.. code-block:: console

   $ ros2 run map_updates_tutorial map_updater

The map appears, unknown cells in gray, and it is revealed block after block as the updates arrive:

.. image:: ../images/map_updates_rviz.png
   :width: 60%

The whole map is revealed after 5 seconds.
Restart RViz while the node is still running: thanks to the ``TRANSIENT_LOCAL`` durability, it gets the complete map straight away.
