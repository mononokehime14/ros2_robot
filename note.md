# WSL setup
wsl --install -d Ubuntu
wsl -d Ubuntu
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/$distribution/libnvidia-container.list | \
  sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' | \
  sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt update && sudo apt install -y nvidia-container-toolkit
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
# Verify GPU is visible inside containers:
docker run --rm --gpus all nvidia/cuda:12.3.0-base-ubuntu22.04 nvidia-smi

# Start
docker compose up -d
docker compose exec ros2_slam bash
colcon build --symlink-install
source install/setup.bash
ros2 launch my_slam_robot slam_sim.launch.py

docker compose exec ros2_slam bash
source /opt/ros/humble/setup.bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard

ros2 topic list
ros2 topic echo /scan --once

# 基础知识
ros2_slam_sim/
├── docker/
│   └── Dockerfile
├── docker-compose.yml
├── src/
│   └── my_slam_robot/
│       ├── package.xml -> Declare ROS Package
│       ├── setup.py => colcon build, what files to install 
│       ├── launch/
│       │   └── slam_sim.launch.py -> ROS, Rviz visual launch nodes
│       ├── urdf/
│       │   └── robot.urdf.xacro -> Gazebo, Robot shape, joints, sensors, plugins
│       └── worlds/
│           └── simple_room.world -> Gazebo, 
└── config/
    └── slam_toolbox_params.yaml

Gazebo (physics simulator)
Simulates the physical world.
Reads: .world + URDF plugins
Publishes: /scan /odom /tf

SLAM Toolbox
Builds the map from lidar scans.
Reads: /scan + YAML config
Publishes: /map + /tf (map→odom)

RViz2 (visualizer)
Just displays data, changes nothing.
Reads: /map /scan /tf /robot_model

Robot control
teleop_twist_keyboard sends
/cmd_vel → Gazebo diff_drive
plugin moves the wheels

urdf
link ──joint──> link ──joint──> link
(bone)          (connection)    (bone)
base_footprint
      │
   base_joint (fixed)
      │
   base_link (the body)
      ├── left_wheel_joint (continuous) ──> left_wheel
      ├── right_wheel_joint (continuous) ──> right_wheel
      └── caster_joint (fixed) ──> caster_link

# LiDAR
10 Rotation/Second, 每个rotation发射360度laser，每秒就得到3600数据点
Rays per rotation, max range of each laser, spin speed决定了LiDAR的质量
