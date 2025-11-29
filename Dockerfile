# Use official OmniDB image from Docker Hub
FROM taivokasper/omnidb:latest

# Install sqlite3 for database manipulation
USER root
RUN apk add --no-cache sqlite

# Expose OmniDB default port
EXPOSE 8000
