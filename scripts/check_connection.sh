#!/usr/bin/env bash
set -euo pipefail
ssh hpc3-cpu 'hostname; whoami; pwd'
