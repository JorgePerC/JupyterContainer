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
    local container_id=$(podman ps -q --filter "ancestor=jupyter-container")
    if [ -n "$container_id" ]; then
        podman stop $container_id
        echo "Container stopped."
    else
        echo "No running container found for jupyter-container."
    fi
}

runContainer() {
    podman run -p $(getFreePort):8888 -v "$SCRIPT_DIR/myNotes:/myNotes" jupyter-container

    echo "Container was built from the Containerfile in $SCRIPT_DIR and is now running."
    echo "Container is running. Access Jupyter Notebook at http://localhost:$(getFreePort)"

}
