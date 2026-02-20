#!/bin/bash
# Source this file to set up the environment


JUPYTR_CONT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"

buildContainer() {
    podman build -t jupyter-container .
}

getFreePort() {
    local port=8888
    # Check if the port is in use, and if so, increment it until we find a free one
    while lsof -i :$port >/dev/null; do
        port=$((port + 1))
    done
    # Return the free port
    echo $port
}

stopJupyter() {
    local container_ids=$(podman ps -aq --filter "ancestor=jupyter-container")
    
    # Stop all containers related to the jupyter-container image
    while IFS= read -r contId; do
        podman stop "$contId"
        podman rm "$contId"
        echo "Cleared: $contId"
    done <<< "$container_ids"
    echo "All containers related to jupyter-container have been stopped."
}

runJupyter() {
    # I was having problems with SELinux to add volumes, so I added the :Z option
    # To see more, check: https://blog.christophersmart.com/2021/01/31/podman-volumes-and-selinux/
    podman run -p $(getFreePort):8888 \
        -v "$JUPYTR_CONT_DIR/myNotes:/myNotes:Z" \
        --device nvidia.com/gpu=all \
        --security-opt=label=disable \
        jupyter-container \
        /venv/bin/jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --allow-root

    if [ $? -ne 0 ]; then
        echo "Failed to run the container. Please check the error messages above."
        exit 1
    fi
    
    echo "Container was built from the Containerfile in $JUPYTR_CONT_DIR and is now running."
    echo "Container is running. Access Jupyter Notebook at http://localhost:$(getFreePort)"

}
