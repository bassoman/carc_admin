# Base image
FROM python:3.9-slim

# Environment variables
ENV OMNIDB_VERSION=3.0.0
ENV OMNIDB_HOME=/opt/omnidb

# Install dependencies
RUN apt-get update && apt-get install -y \
    wget unzip build-essential \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR $OMNIDB_HOME

# Download OmniDB source from GitHub
RUN wget https://github.com/OmniDB/OmniDB/archive/refs/tags/$OMNIDB_VERSION.zip -O omnidb.zip \
    && unzip omnidb.zip \
    && rm omnidb.zip

# Install Python requirements
RUN pip install -r OmniDB-$OMNIDB_VERSION/requirements.txt

# Expose OmniDB default port
EXPOSE 8000

# Run OmniDB server
CMD ["python", "OmniDB-3.0.0/OmniDB/OmniDB.py", "-H", "0.0.0.0", "-p", "8000"]
