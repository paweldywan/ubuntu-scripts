#!/usr/bin/env bash

rsync -avz --delete "$BACKUP_SRC" "$SSH_USER@$SSH_HOST:$BACKUP_DEST"
