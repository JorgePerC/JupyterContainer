# JupyterContainer
Base repo to run a Jupyter Notebook in a container


## How to use:

This repo includes the file 'commands.sh' so you can start working with your containers as soon as possible


```
source commands.sh
```

Every time you update the requirements.txt, you'll need to rebuild everything.
Also, you need to do it for the first time

```
buildContainer
```

Then, just run the container 

```
runJupyter
```

If you wish to stop the Jupyter server, Ctrl+C it, but also clean the containers


```
stopJupyter
```


