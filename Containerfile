#Start with the official CUDA base image (this also includes NVIDIA drivers)
FROM nvidia/cuda:12.4.1-cudnn-devel-ubuntu22.04 AS cuda-base

RUN echo "Building OpenCV..."  
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    libopenexr-dev \
    libilmbase-dev \
    libglew-dev \
    libavif-dev \
    libtiff-dev \
    libjpeg-dev \
    libpng-dev \
    libavcodec-dev \
    libavformat-dev \
    libswscale-dev \
    libv4l-dev \
    libxvidcore-dev \
    libx264-dev \
    libopenjp2-7-dev \
    protobuf-compiler \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /opt
RUN git clone --depth 1 --branch 4.13.0 https://github.com/opencv/opencv.git && \
    git clone --depth 1 --branch 4.13.0 https://github.com/opencv/opencv_contrib.git

WORKDIR /opt/opencv/build
RUN cmake -D CMAKE_BUILD_TYPE=Release \
          -D OPENCV_DOWNLOAD_PATH=/tmp/opencv-cache \
          -D CMAKE_INSTALL_PREFIX=/usr/local \
          -D CMAKE_CXX_STANDARD=17 \
          -D CMAKE_CXX_STANDARD_REQUIRED=ON \
          -D CMAKE_CUDA_STANDARD=17 \
          -D CMAKE_CUDA_STANDARD_REQUIRED=ON \
          -D CMAKE_CXX_EXTENSIONS=OFF \
          -D CUDA_NVCC_FLAGS="--std=c++17" \
          -D OPENCV_EXTRA_MODULES_PATH=/opt/opencv_contrib/modules \
          -D WITH_CUDA=ON \
          -D WITH_CUDNN=ON \
          -D OPENCV_DNN_CUDA=ON \
          -D ENABLE_FAST_MATH=1 \
          -D CUDA_FAST_MATH=1 \
          -D BUILD_TESTS=OFF \
          -D BUILD_EXAMPLES=OFF \
          -D BUILD_opencv_python3=ON \
          -D PYTHON3_EXECUTABLE=$(which python) \
          .. && \
    make -j$(nproc) && \
    make install && \
    ldconfig

#Clean up source to save space
RUN rm -rf /opt/opencv /opt/opencv_contrib

# Now install the TensorFlow image on top of the CUDA base image
FROM tensorflow/tensorflow:latest-gpu-jupyter
COPY --from=cuda-base /usr/local /usr/local

# Install OpenCV with CUDA support (if needed as backup)
## ===============================
# Copy the current directory contents into the container 
COPY ./myNotes/requirements.txt .

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

## ===============================
# Install OpenCV
## ===============================
RUN pip install opencv-python-headless==4.11.0.86

# Set working directory for the workspace
WORKDIR /workspace

# Expose the Jupyter Notebook port
EXPOSE 8888

# Default command to check GPU availability
CMD ["python", "-c", " jupyter lab --ip=0.0.0.0 --no-browser --port=8888 --allow-root"]