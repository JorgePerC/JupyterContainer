# Define tensorflo runtime as base image
# Note that this was built to also include cuda 
FROM nvcr.io/nvidia/tensorflow:25.02-tf2-py3


## ===============================
# Install additional dependencies in environment
## ===============================
# Copy the current directory contents into the container 
COPY ./myNotes/requirements.txt .

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

## ===============================
# Install OpenCV
## ===============================
WORKDIR /opt

RUN git clone --depth 1 --branch 4.11.0 https://github.com/opencv/opencv.git && \
    git clone --depth 1 --branch 4.11.0 https://github.com/opencv/opencv_contrib.git

WORKDIR /opt/opencv/build

RUN cmake -D CMAKE_BUILD_TYPE=Release \
          -D CMAKE_INSTALL_PREFIX=/usr/local \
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

RUN rm -rf /opt/opencv /opt/opencv_contrib

## ===============================
# Make Jupyter Notebook available 
## ===============================

# Move back to workspace
WORKDIR /workspace

# Make port 8888 available to the world outside this container
EXPOSE 8888

# Run Jupyter Notebook when the container launches
# Verify the installation:
CMD ["python", "-c", "import tensorflow as tf; print(tf.config.list_physical_devices('GPU'))"]
