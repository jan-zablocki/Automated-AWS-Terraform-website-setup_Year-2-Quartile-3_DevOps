#!/bin/bash

if [[ "$1" == "build" ]]; then
  echo "Downloading all neccesary images..."
  docker pull mariadb 
  echo "Building all neccesary images..."
  docker build -t finalassigment-gradle ./backend  
  docker build -t finalassigment-flutter ./frontend  
elif [[ "$1" == "run" ]]; then
  echo "Starting all docker containers..."
  docker-compose up -d
  echo "Adding playlist data to backend..."
  cd seed-application
  ./add_tracks.sh
elif [[ "$1" == "stop" ]]; then
  echo "Pausing all containers..."
  echo "Container '$(docker stop frontend)' is paused"
  echo "Container '$(docker stop backend)' is paused"
  echo "Container '$(docker stop database)' is paused" 
else
  echo "Usage:"
  echo "dockerize.sh build - Build all docker containers"
  echo "dockerize.sh run - Start all docker containers"
  echo "dockerize.sh stop - Pause all docker containers"
fi