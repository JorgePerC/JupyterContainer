# Define cuda runtime as base image
FROM docker.io/nvidia/cuda:13.1.1-cudnn-runtime-ubuntu24.04

## ===============================
# Install necessary packages and set timezone
## ===============================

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
RUN apt-get update && apt-get install -y tzdata python3 python3-venv graphviz

## ===============================
# Create virtual environment
## ===============================
# Copy the current directory contents into the container at /myNotes
COPY ./myNotes/requirements.txt /tmp/requirements.txt


# Create it, and update pip
RUN python3 -m venv /venv && \
    /venv/bin/pip install --upgrade pip

# Install TF with cuda
RUN /venv/bin/pip install 'tensorflow[and-cuda]'

# Install any needed packages specified in requirements.txt
RUN /venv/bin/pip install --no-cache-dir -r /tmp/requirements.txt

# Set the virtual environment as the default for Jupyter Notebook 
RUN /venv/bin/python -m ipykernel install --user --name=cudaNotebook --display-name "Jupyter_cudaNotebook"

## ===============================
# Make Jupyter Notebook available 
## ===============================

# Make port 8888 available to the world outside this container
EXPOSE 8888

# Run Jupyter Notebook when the container launches
# Verify the installation:
CMD ["/venv/bin/python", "-c", "import tensorflow as tf; print(tf.config.list_physical_devices('GPU'))"]

# CMD ["/venv/bin/python", "-m", "notebook", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root"]
