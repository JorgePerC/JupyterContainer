#!/bin/bash
# Source this file to set up the environment


SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"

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

stopContainer() {
    local container_ids=$(podman ps -aq --filter "ancestor=jupyter-container")
    
    # Stop all containers related to the jupyter-container image
    while IFS= read -r contId; do
        podman stop "$contId"
        podman rm "$contId"
        echo "Cleared: $contId"
    done <<< "$container_ids"
    echo "All containers related to jupyter-container have been stopped."
}

runContainer() {
    # I was having problems with SELinux to add volumes, so I added the :Z option
    # To see more, check: https://blog.christophersmart.com/2021/01/31/podman-volumes-and-selinux/
    podman run -p $(getFreePort):8888 -v "$SCRIPT_DIR/myNotes:/myNotes:Z" jupyter-container

    echo "Container was built from the Containerfile in $SCRIPT_DIR and is now running."
    echo "Container is running. Access Jupyter Notebook at http://localhost:$(getFreePort)"

}
