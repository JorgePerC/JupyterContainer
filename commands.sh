#!/bin/bash
# Source this file to set up the environment


JUPYTR_CONT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"

buildContainer() {
    podman build -t jupyter-container .
    echo "Container was built from the Containerfile in $JUPYTR_CONT_DIR"
    echo "Just do: runJupyter"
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

cleanJupyter() {
    # I removed -a, to avoid deleting non-stopped containers
    local container_ids
    container_ids=$(podman ps -q --filter "ancestor=jupyter-container"  --filter "status=stopped")
    
    # Stop all containers related to the jupyter-container image
    while IFS= read -r contId; do
        podman rm "$contId"
        echo "Cleared: $contId"
    done <<< "$container_ids"
    echo "All containers related to jupyter-container have been cleared."
}

runJupyter() {
    local mount_dir
    mount_dir="${1:-$JUPYTR_CONT_DIR/myNotes}"  # default if no parameter provided
    mount_dir="$(realpath "$mount_dir")"

    # Verify the directory exists
    if [ ! -d "$mount_dir" ]; then
        echo "Error: Directory '$mount_dir' does not exist."
        exit 1
    fi

    # If runnig container, don't do anything
    runningContsID=$(podman ps -aq --filter "ancestor=jupyter-container" --filter "status=running")

    while IFS= read -r contId; do
        if podman inspect "$contId" | jq -e --arg p "$mount_dir" '.[0].Mounts[].Source == $p' >/dev/null; then
            echo "There is already a container running at $mount_dir"
            journalctl CONTAINER_ID="$contId"
            return 0
        fi
    done <<< "$runningContsID"

    # Run the container
    # I was having problems with SELinux to add volumes, so I added the :Z option
    # To see more, check: https://blog.christophersmart.com/2021/01/31/podman-volumes-and-selinux/
    podman run -p "$(getFreePort)":8888 \
        -v "$mount_dir:/workspace/myNotes:Z" \
        --device nvidia.com/gpu=all \
        --security-opt=label=disable \
        jupyter-container \
        jupyter lab --ip=0.0.0.0 --no-browser --port=8888 --allow-root

    if [ $? -ne 0 ]; then
        echo "Failed to run the container. Please check the error messages above."
        return 1
    fi

    echo "Running container ID is $(podman ps -aq --filter "name=jupyter-container")"
    echo "Access Jupyter Notebook at http://localhost:$(getFreePort)"
}