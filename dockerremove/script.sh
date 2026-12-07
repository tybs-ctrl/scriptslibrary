#!/bin/bash

containers=$(docker ps -qa)
if [ ! -z "$containers" ]
then
    echo "Removing containers"
    docker stop $containers
    docker rm $containers
fi

images=$(docker images -qa)
if [ ! -z "$images" ]
then
    echo "Removing images"
    docker rmi -f $images
fi

volumes=$(docker volume ls -q)
if [ ! -z "$volumes" ]
then
    echo "Removing volumes"
    docker volume rm $volumes
fi

networks=$(docker network ls -q)
if [ ! -z "$networks" ]
then
    echo "Removing networks"
    docker network rm $networks

fi