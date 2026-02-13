# Define python  version as base image
FROM python:3.14

ENV PROJPATH /myNotes

# Install Jupyter Notebook
RUN pip install jupyter


# Copy the current directory contents into the container at /app
COPY ./myNotes/ $PROJPATH

WORKDIR $PROJPATH

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir -r requirements.txt


# Make port 8888 available to the world outside this container
EXPOSE 8888

# Run Jupyter Notebook when the container launches
CMD ["jupyter", "notebook", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root"]
