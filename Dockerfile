# Use official OmniDB image from Docker Hub
FROM taivokasper/omnidb:latest

# Expose OmniDB default port
EXPOSE 8000

# OmniDB will run automatically via the base image's CMD
