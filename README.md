# Ubuntu Scripts

A collection of useful bash scripts for Ubuntu system administration and remote server management.

## Overview

This repository contains shell scripts that simplify common server management tasks, including remote connections, system monitoring, backups, and service management.

## Scripts

### Connection & Access

#### `go.sh`
Quick SSH connection to a remote host.
```bash
./go.sh
```
**Requirements:** Environment variables:
- `SSH_PORT` - SSH port (default: 22)
- `SSH_USER` - SSH username
- `SSH_HOST` - Remote host address

#### `database-tunnel.sh`
Creates an SSH tunnel to access a remote PostgreSQL database locally.
```bash
./database-tunnel.sh
```
**Usage:** Establishes a local tunnel on port 15432 connected to 127.0.0.1:5432 on the remote host.

**Requirements:** Environment variables:
- `SSH_PORT` - SSH port
- `SSH_USER` - SSH username
- `SSH_HOST` - Remote host address

### System Monitoring

#### `state.sh`
Displays current system state including memory usage, disk space, and an interactive process monitor.
```bash
./state.sh
```
**Output:**
- Free memory and disk space (human-readable format)
- Interactive htop process viewer

#### `ports.sh`
Shows all listening TCP/UDP ports and associated processes.
```bash
./ports.sh
```

#### `services.sh`
Lists all running systemd services.
```bash
./services.sh
```

#### `logs.sh`
Displays the last 100 lines of system journal logs.
```bash
./logs.sh
```

### System Management

#### `update.sh`
Updates system packages and reboots the server.
```bash
./update.sh
```
**Actions:**
1. Updates package lists
2. Upgrades installed packages
3. Removes unnecessary packages
4. Reboots the system

**Note:** Requires `sudo` privileges and will trigger a system reboot.

### Backup

#### `backup.sh`
Performs file synchronization backup to a remote SSH host using rsync.
```bash
./backup.sh
```
**Features:**
- Incremental backup with rsync
- Deletes files on destination that don't exist in source
- Recursive archive mode with compression

**Requirements:** Environment variables:
- `BACKUP_SRC` - Local source directory path
- `BACKUP_DEST` - Remote destination directory path
- `SSH_USER` - SSH username
- `SSH_HOST` - Remote host address

### Deployment

#### `deploy.sh`
Synchronizes a local directory to a remote host, then restarts its Docker Compose project.
For example:
```bash
export SSH_USER=ubuntu
export SSH_HOST=paweldywan.com
export SSH_PORT=22 # Replace with your SSH port if different
export DEPLOY_SRC=/mnt/c/Users/pawel/source/repos/MonthlyReport/MonthlyReport.Server/bin/Release/net10.0/publish
export DEPLOY_DEST='~/docker/monthly-report/app'
export DEPLOY_COMPOSE_DIR='~/docker/monthly-report'

./deploy.sh --exclude='/puppeteer/' --exclude='/\puppeteer/'
```

Use `--exclude PATTERN` repeatedly for rsync exclude patterns. No exclusions are
applied by default. **Warning:** `--delete` removes destination files not present
in the source, except excluded files. Check the destination and exclusions
carefully before deploying. The Compose restart runs only after a successful sync.
The remote host needs Docker Compose; both hosts need a version of rsync that
supports `--protect-args`.

## Environment Variables

Create a `.env` file or export the following variables before running the scripts:

```bash
export SSH_PORT=22
export SSH_USER=username
export SSH_HOST=example.com
export BACKUP_SRC=/path/to/local/backup
export BACKUP_DEST=/path/on/remote/server
```

## Prerequisites

- Bash shell
- SSH client
- `rsync` (for backup.sh and deploy.sh)
- `ss` (net-tools) - usually pre-installed
- `htop` (for state.sh)
- `journalctl` (systemd)

On Ubuntu, install missing tools with:
```bash
sudo apt install rsync net-tools htop
```

## Usage

Make scripts executable:
```bash
chmod +x *.sh
```

Run any script:
```bash
./script-name.sh
```

## License

MIT
