#!/bin/bash

#==============================================================================
# pypiserver Docker Startup Script
# Purpose: Start a private PyPI server for offline Dify plugin installation
#==============================================================================

set -e

# Configuration
PORT=8080
PACKAGE_DIR="./wheels"
CONTAINER_NAME="pypiserver"
IMAGE="pypiserver/pypiserver:latest"
# Dify Docker network name
DIFY_NETWORK="docker_default"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  start     Start pypiserver (default)"
    echo "  stop      Stop pypiserver"
    echo "  restart   Restart pypiserver"
    echo "  status    Show pypiserver status"
    echo "  logs      Show pypiserver logs"
    echo "  pull      Force pull Docker image"
    echo ""
    echo "Examples:"
    echo "  $0              # Start pypiserver"
    echo "  $0 start        # Start pypiserver"
    echo "  $0 stop         # Stop pypiserver"
    echo "  $0 restart      # Restart pypiserver"
    echo "  $0 status       # Check status"
    echo "  $0 logs         # View logs"
    echo "  $0 pull         # Force pull image"
}

pull_image() {
    log_info "Pulling Docker image: $IMAGE"
    docker pull $IMAGE
    if [ $? -eq 0 ]; then
        log_info "Image pulled successfully"
    else
        log_error "Failed to pull image"
        exit 1
    fi
}

start_server() {
    log_info "Starting pypiserver..."

    # Check if wheels directory exists
    if [ ! -d "$PACKAGE_DIR" ]; then
        log_error "Directory $PACKAGE_DIR not found!"
        exit 1
    fi

    # Check if wheels directory is empty
    if [ -z "$(ls -A $PACKAGE_DIR 2>/dev/null)" ]; then
        log_error "Directory $PACKAGE_DIR is empty!"
        exit 1
    fi

    # Stop and remove existing container
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        log_warn "Container $CONTAINER_NAME already exists, removing..."
        docker stop $CONTAINER_NAME 2>/dev/null || true
        docker rm $CONTAINER_NAME 2>/dev/null || true
    fi

    # Pull image only if not exists locally
    if [ -z "$(docker images -q $IMAGE 2>/dev/null)" ]; then
        log_info "Image not found locally, pulling: $IMAGE"
        pull_image
    else
        log_info "Image already exists locally, skipping pull: $IMAGE"
    fi

    # Start container with Dify network
    log_info "Starting container on port $PORT..."
    docker run -d \
        --name $CONTAINER_NAME \
        --network $DIFY_NETWORK \
        -p $PORT:8080 \
        -v "$(pwd)/$PACKAGE_DIR:/data/packages" \
        $IMAGE \
        run -p 8080 /data/packages

    # Wait for container to start
    sleep 2

    # Verify
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        log_info "pypiserver started successfully!"
        log_info "Access URL: http://localhost:$PORT"
        log_info "Simple index: http://localhost:$PORT/simple/"
    else
        log_error "Failed to start pypiserver"
        exit 1
    fi
}

stop_server() {
    log_info "Stopping pypiserver..."
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker stop $CONTAINER_NAME
        docker rm $CONTAINER_NAME
        log_info "pypiserver stopped"
    else
        log_warn "Container $CONTAINER_NAME is not running"
    fi
}

show_status() {
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        log_info "pypiserver is running"
        docker ps --filter "name=$CONTAINER_NAME" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    else
        log_warn "pypiserver is not running"
    fi
}

show_logs() {
    if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        docker logs -f $CONTAINER_NAME
    else
        log_error "Container $CONTAINER_NAME does not exist"
    fi
}

# Main
case "${1:-start}" in
    start)
        start_server
        ;;
    stop)
        stop_server
        ;;
    restart)
        stop_server
        start_server
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs
        ;;
    pull)
        pull_image
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        log_error "Unknown option: $1"
        show_help
        exit 1
        ;;
esac
