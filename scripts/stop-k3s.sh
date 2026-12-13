#!/usr/bin/env bash

# Stop k3s on every node (agent first, then server)
ssh admin@thinkcentre-2 "sudo systemctl stop k3s"
ssh admin@thinkcentre-1 "sudo systemctl stop k3s"
