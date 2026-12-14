---
name: long-jobs
description: Starting or monitoring anything that runs long (a remote cluster job, a training or eval run, a download, a long build or script) from a Windows OpenCode desktop over SSH. Read before launching a long job, and when a remote command hangs, disconnects, or times out.
---

# Long jobs (Windows desktop -> SSH cluster)

No agent sits blocking on a long run. Launch it so it survives SSH disconnects and
desktop sleeps, writes its own end marker, and lets you inspect its status with short
non-blocking checks.

## Persistence belongs on the remote cluster

A local shell command started by OpenCode dies when its command timeout hits, when the
OpenCode session closes, or when SSH drops. Start long experiments on the remote cluster
through one of these, in order of preference (check `cluster-compute` for this cluster's
standard mechanism):

1. **Cluster scheduler** (e.g., Slurm `sbatch`, Kubernetes/job CLI): records a job ID,
   stdout/stderr log path, and terminal state natively.
2. **Remote `tmux` or `screen`**: for interactive or non-scheduled nodes, launch inside a
   detached remote `tmux` session with a log file and `.exit` marker:

   ```bash
   tmux new-session -d -s "$NAME" \
     "bash -lc 'cd \"$WORKDIR\" && ( $CMD ) > \"$LOG\" 2>&1; echo \$? > \"$LOG.exit\"'"
   ```

3. **Remote `nohup` detached from stdin/stdout/stderr** (when `tmux` is unavailable):

   ```bash
   nohup bash -lc 'cd "$WORKDIR" && ( '"$CMD"' ) > "$LOG" 2>&1; echo $? > "$LOG.exit"' \
     </dev/null >/dev/null 2>&1 &
   echo $! > "$LOG.pid"
   ```

   Detaching all three file descriptors (`</dev/null >/dev/null 2>&1`) is required so the
   `ssh` command returns immediately instead of hanging until the remote job exits.

Record the remote host, job ID (or `tmux` session / PID file), working directory, code
commit SHA, and `LOG` path in `STATE.md` right after launching so any later session can
check or resume it.

## SSH options and short checks

Always bound SSH calls from the Windows desktop so a flaky link fails visibly instead of
hanging the tool call:

```bash
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -o ServerAliveCountMax=3 <host> "<cmd>"
```

- **Poll in short bounded rounds, never unbounded loops.** Print what you last saw on
  every exit path, timeout included, so a broken condition fails visibly:

  ```bash
  for i in $(seq 1 20); do
    test -f "$LOG.exit" && break
    sleep 15
  done
  if test -f "$LOG.exit"; then
    echo "DONE exit=$(cat "$LOG.exit")"
  else
    echo "STILL_RUNNING"
    tail -n 20 "$LOG" 2>/dev/null || true
  fi
  ```

  For jobs expected to run longer than a few minutes, return control to the user (or do
  other useful work) after confirming the job started and is making progress, rather than
  burning command timeouts sleeping.

- **Use marker files and PIDs, never `pgrep -f` / `pkill -f` loops.** `pgrep -f PATTERN`
  and `pkill -f PATTERN` match the shell carrying `PATTERN` (`ssh ... "bash -c ..."`), so
  an `until ! pgrep -f ...` loop waits forever and `pkill -f` kills your own SSH command.
  Wait on `LOG.exit` or scheduler state; when checking or stopping a process by PID, look
  up the PID (or read `LOG.pid`) in one command and call `kill -0 PID` / `kill PID` in the
  next.
- **Python stdout buffering**: Python buffers stdout when redirected to a file, so an
  empty log mid-run is normal. Run scripts with `python -u` (or `PYTHONUNBUFFERED=1`) so
  progress appears immediately.
- **Line endings before running**: scripts uploaded from Windows must use LF line
  endings; a trailing `\r` in a `#!/usr/bin/env bash` shebang causes obscure
  `bad interpreter: No such file or directory` errors on Linux.
- **Silent jobs**: before assuming a quiet job is stuck, inspect its log tail, remote
  process tree (`ps`), and accelerator utilization (`nvidia-smi` / `npu-smi`) over SSH.
