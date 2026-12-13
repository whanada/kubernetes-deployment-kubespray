#!/usr/bin/env bash
set -euo pipefail
# Explicit, opt-in preparation on an existing Ceph cluster. No CephX keys are handled here.
if [[ $# -ne 5 || ( $1 != --plan && $1 != --apply ) ]]; then
  echo "Usage: $0 --plan|--apply <ssh-host> <cephfs-name> <cephfs-data-pool> <rbd-pool>" >&2
  exit 1
fi
mode=$1 host=$2 fs=$3 fs_pool=$4 rbd_pool=$5
for value in "$fs" "$fs_pool" "$rbd_pool"; do
  [[ $value =~ ^[a-zA-Z0-9_.-]+$ ]] || { echo 'Invalid Ceph name.' >&2; exit 1; }
done
[[ $host =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.@:-]*$ ]] || { echo 'Invalid SSH host.' >&2; exit 1; }
if [[ $mode == --plan ]]; then
  printf 'Host: %s\nExisting filesystem: %s\nCephFS data pool: %s\nRBD pool: %s\n' "$host" "$fs" "$fs_pool" "$rbd_pool"
  echo 'Apply creates missing pools, attaches the data pool, initializes RBD and creates the csi subvolume group.'
  echo 'It does not create the filesystem, MDS or CephX users. Review replication and pool settings first.'
  exit 0
fi
ssh "$host" bash -s -- "$fs" "$fs_pool" "$rbd_pool" <<'REMOTE'
set -euo pipefail
fs=$1; fs_pool=$2; rbd_pool=$3
ceph fs get "$fs" >/dev/null
ceph osd pool ls | grep -Fxq -- "$fs_pool" || ceph osd pool create "$fs_pool"
ceph fs add_data_pool "$fs" "$fs_pool"
ceph fs subvolumegroup create "$fs" csi
ceph osd pool ls | grep -Fxq -- "$rbd_pool" || ceph osd pool create "$rbd_pool"
ceph osd pool application enable "$rbd_pool" rbd
rbd pool init "$rbd_pool"
REMOTE
