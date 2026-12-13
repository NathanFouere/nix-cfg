#!/usr/bin/env bash

# Start k3s on every node (server first, then agent)
ssh admin@thinkcentre-1 "sudo systemctl start k3s"
ssh admin@thinkcentre-2 "sudo systemctl start k3s"
