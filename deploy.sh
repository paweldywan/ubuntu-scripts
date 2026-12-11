#!/usr/bin/env bash

set -e

usage() {
  echo "Usage: $0 [--exclude PATTERN]..."
  echo "Required environment: DEPLOY_SRC, DEPLOY_DEST, DEPLOY_COMPOSE_DIR, SSH_USER, SSH_HOST"
  echo "Optional environment: SSH_PORT (default: 22)"
}

excludes=()
while (($#)); do
  case "$1" in
    --exclude)
      if (($# < 2)) || [[ -z "$2" ]]; then
        echo "Error: --exclude requires a pattern" >&2
        exit 1
      fi
      excludes+=(--exclude "$2")
      shift 2
      ;;
    --exclude=*)
      if [[ -z "${1#--exclude=}" ]]; then
        echo "Error: --exclude requires a pattern" >&2
        exit 1
      fi
      excludes+=(--exclude "${1#--exclude=}")
      shift
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

: "${DEPLOY_SRC:?DEPLOY_SRC must be set}"
: "${DEPLOY_DEST:?DEPLOY_DEST must be set}"
: "${DEPLOY_COMPOSE_DIR:?DEPLOY_COMPOSE_DIR must be set}"
: "${SSH_USER:?SSH_USER must be set}"
: "${SSH_HOST:?SSH_HOST must be set}"
SSH_PORT=${SSH_PORT:-22}

if [[ ! -d "$DEPLOY_SRC" ]]; then
  echo "Error: source directory does not exist: $DEPLOY_SRC" >&2
  exit 1
fi
if [[ ! "$SSH_PORT" =~ ^[0-9]{1,5}$ ]] || ((10#$SSH_PORT < 1 || 10#$SSH_PORT > 65535)); then
  echo "Error: SSH_PORT must be between 1 and 65535" >&2
  exit 1
fi

remote="$SSH_USER@$SSH_HOST"
compose_dir=$DEPLOY_COMPOSE_DIR
case "$compose_dir" in
  '~') compose_dir='"$HOME"' ;;
  '~/'*)
    compose_dir=${compose_dir#\~/}
    compose_dir=${compose_dir//\'/\'\\\'\'}
    compose_dir='"$HOME"/'\'"$compose_dir"\'
    ;;
  *)
    compose_dir=${compose_dir//\'/\'\\\'\'}
    compose_dir=\'"$compose_dir"\'
    ;;
esac

rsync -avz --delete --protect-args "${excludes[@]}" \
  -e "ssh -p $SSH_PORT" -- "${DEPLOY_SRC%/}/" "$remote:${DEPLOY_DEST%/}/"
ssh -p "$SSH_PORT" "$remote" \
  "cd -- $compose_dir && docker compose down && docker compose up -d"
