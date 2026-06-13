# From ~/ros2_slam_sim in WSL2

# Allow X11 forwarding (WSLg handles this automatically on Win11;
# on Win10 start XLaunch first, then:)
export DISPLAY=$(cat /etc/resolv.conf | grep nameserver | awk '{print $2}'):0

# Build and start the container
docker compose up --build -d
docker compose exec ros2_slam bash

# Inside container — build your workspace
cd /ros2_ws
colcon build --symlink-install
source install/setup.bash

# Launch the SLAM sim!
ros2 launch my_slam_robot slam_sim.launch.py

# In a second terminal — drive the robot
docker compose exec ros2_slam bash
source /opt/ros/humble/setup.bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard