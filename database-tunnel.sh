#!/usr/bin/env bash

ssh -L 15432:127.0.0.1:5432 -N -p "$SSH_PORT" "$SSH_USER@$SSH_HOST"