---
name: cluster-compute
description: Remote compute clusters accessed over SSH from this desktop - SSH host aliases, GPU or NPU hardware, job submission and monitoring, code sync, storage paths, Python environments, and known hardware or scheduler traps. Read before connecting to a cluster, syncing code, or submitting, renewing, or cancelling any remote job.
---

# Cluster compute runbook

<!--
Skeleton skill — run `/adapt-harness` (or follow BOOTSTRAP.md) on the target desktop to
populate this file from real read-only SSH probes. Re-running `install.ps1` / `install.sh`
preserves this file once customized.
-->

## 1. SSH hosts and access

| Alias | Role (login / jump / compute) | OS | Notes (ProxyJump, VPN, auth) |
| --- | --- | --- | --- |
| `[TBD]` | `[TBD]` | `[TBD]` | `[TBD]` |

Default SSH flags from Windows:

```bash
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -o ServerAliveCountMax=3 <alias> "<cmd>"
```

## 2. Accelerators and partitions

- **Hardware**: `[TBD — e.g., NVIDIA GPUs (nvidia-smi), Ascend NPUs (npu-smi info), etc.]`
- **Status / utilization commands**: `[TBD]`
- **Queues / partitions / quotas**: `[TBD — max devices per job, walltime limits, preemption rules]`
- **Deterministic flags for debugging**: `[TBD — e.g., CUDA / NPU determinism env vars]`

## 3. Job submission and monitoring

- **Scheduler**: `[TBD — Slurm (sbatch/squeue/scancel), Kubernetes/Volcano, custom CLI, or direct SSH + tmux]`
- **Submit pattern**: `[TBD]`
- **Check / tail logs / cancel**: `[TBD]`
- **Long-run persistence**: follow the `long-jobs` skill (log file + `.exit` marker, remote
  `tmux` or scheduler, never rely on local Windows processes).

## 4. Code sync and directory layout

- **Sync method**: `[TBD — git push/pull via internal remote, rsync, scp, tar-over-ssh, or shared network mount]`
- **Remote workspace root**: `[TBD — fast local scratch vs shared NFS/Lustre]`
- **Branch isolation**: keep one remote code folder and output prefix per branch or
  worktree (`worktrees` skill) so concurrent runs never overwrite each other.
- **Line endings**: ensure `.sh` and `.py` files uploaded from Windows have LF line
  endings.

## 5. Storage, datasets, and environments

- **Home vs scratch vs shared storage** (quotas and cleanup policies): `[TBD]`
- **Pre-downloaded models / datasets / caches**: `[TBD]`
- **Python / Conda / Container activation**: `[TBD — exact activation command for non-interactive SSH shells]`
- **Network / pip / HuggingFace mirrors on compute nodes**: `[TBD — e.g., offline compute nodes, internal PyPI/HF mirrors, proxy env vars]`

## 6. Known traps and bad nodes

- `[Record observed cluster quirks here as you discover them: non-interactive PATH differences, login-node CPU limits, bad nodes, stale mounts, file-descriptor limits, etc.]`
