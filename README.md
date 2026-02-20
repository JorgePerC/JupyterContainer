
# JupyterContainer

Base repo to run a Jupyter Notebook in a container

## How to use

This repo includes the file 'commands.sh' so you can start working with your containers as soon as possible

``` bash
source commands.sh
```

Every time you update the requirements.txt, you'll need to rebuild everything.
Also, you need to do it for the first time

``` bash
buildContainer
```

Then, just run the container.

``` bash
runJupyter
```

If you wish to stop the Jupyter server, Ctrl+C it, but also clean the containers

``` bash
stopJupyter
```

## Notes

If you try to install opencv-python from pip, it will fail due to the lack of libGl in the container.
To avoid these issues, install
