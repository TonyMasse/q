#!/bin/bash

# ################
# docker.monitor.logs.sh
# ####
# 2026
# Sits and wait for Docker containers to stop, so it can dump their logs to file


# Directory to store logs
LOG_DIR="./"
mkdir -p "$LOG_DIR"

# Listen to Docker events and act on 'die' (container exit)
docker events --filter event=die --format '{{.Actor.ID}} {{.Actor.Attributes.name}}' |
while read CONTAINER_ID CONTAINER_NAME; do
    IMAGE_NAME=$(docker inspect --format='{{.Config.Image}}' "$CONTAINER_ID")
    SANITIZED_IMAGE_NAME=$(echo "$IMAGE_NAME" | sed 's/[\/:]/_/g')
    
    TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
    LOG_FILE="${LOG_DIR}/${TIMESTAMP}.${SANITIZED_IMAGE_NAME}.${CONTAINER_NAME}.${CONTAINER_ID:0:12}.log"
    
    echo "Saving logs for container $CONTAINER_NAME ($SANITIZED_IMAGE_NAME) to $LOG_FILE"
    
    # Save the logs
    docker logs "$CONTAINER_ID" &> "$LOG_FILE"
done
