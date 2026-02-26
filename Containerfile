# Define tensorflo runtime as base image
# Note that this was built to also include cuda 
FROM docker.io/nvidia/cuda:13.1.1-base-ubuntu22.04 

## Set environment variables for apt to be noninteractive
ARG DEBIAN_FRONTEND noninteractive
ARG DEBCONF_NONINTERACTIVE_SEEN true

# Copy the tzdata configuration file
COPY ./tzdata.config /tmp/tzdata.config

# Clear timezone configuration to avoid conflicts
# Set the timezone
RUN rm -f /etc/timezone /etc/localtime && \
    debconf-set-selections /tmp/tzdata.config

# Install tzdata and set the timezone
RUN apt-get update && apt-get install -y tzdata locales


RUN locale-gen en_US en_US.UTF-8 && \
    update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8

ENV LANG=en_US.UTF-8


RUN apt install software-properties-common -y && \
    add-apt-repository universe


RUN apt update && apt install curl -y
# STEP 1: Fetch ROS_APT_SOURCE_VERSION dynamically
RUN ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F\" '{print $4}') && \
    echo "ROS_APT_SOURCE_VERSION=${ROS_APT_SOURCE_VERSION}" && \
    curl -L -o /tmp/ros2-apt-source.deb "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
RUN dpkg -i /tmp/ros2-apt-source.deb


RUN apt update && apt upgrade -y


RUN apt install ros-humble-desktop -y

RUN echo "source /opt/ros/humble/setup.bash" > ~/.bashrc
