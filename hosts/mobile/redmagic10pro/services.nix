# Lightweight user-managed services. Nix-on-Droid has no systemd and no
# root, so sshd is started by hand (or from a tmux session) and Android may
# stop it when the app is backgrounded. Use `termux-wake-lock` for long
# sessions; there is no boot-time autostart.
{ pkgs, lib, ... }:
let
  sshd = "${pkgs.openssh}/bin/sshd";
  ssh-keygen = "${pkgs.openssh}/bin/ssh-keygen";
  defaultPort = 8023;

  # The scripts run under the user's interactive shell, whose PATH may not
  # contain coreutils right after a switch. Keep the inherited PATH behind it
  # so `nix`/`nix-on-droid` still resolve.
  toolPath = ''
    export PATH="${lib.makeBinPath [ pkgs.coreutils ]}:$PATH"
  '';

  # Shared state and probes. Port-based liveness is deliberate: pidfiles go
  # stale across proot sessions, and PID reuse can make an unrelated process
  # look like sshd.
  sshdLib = pkgs.writeText "sshd-lib.sh" ''
    keydir="$HOME/.ssh"
    key="$keydir/ssh_host_ed25519_key"
    pidfile="$keydir/sshd.pid"
    portfile="$keydir/sshd.port"
    logfile="$keydir/sshd.log"
    defaultPort=${toString defaultPort}

    current_port() {
      if [ -n "''${SSHD_PORT:-}" ]; then
        printf '%s\n' "$SSHD_PORT"
      elif [ -r "$portfile" ]; then
        cat "$portfile" 2>/dev/null || printf '%s\n' "$defaultPort"
      else
        printf '%s\n' "$defaultPort"
      fi
    }

    # 0 = answering SSH, 1 = port open but mute, 2 = nothing reachable,
    # 3 = probe timed out (the port may be open but unresponsive).
    probe() {
      local port=$1 rc=0
      ${pkgs.coreutils}/bin/timeout 4 ${pkgs.bash}/bin/bash -c '
        exec 3<>"/dev/tcp/127.0.0.1/$0" || exit 2
        banner=""
        IFS= read -r -t 3 banner <&3
        case "$banner" in
          SSH-*) exit 0 ;;
          *)     exit 1 ;;
        esac
      ' "$port" 2>/dev/null || rc=$?
      if [ "$rc" -eq 124 ]; then
        rc=3
      fi
      return "$rc"
    }

    read_pid() {
      local pid
      [ -r "$pidfile" ] || return 1
      pid=$(cat "$pidfile" 2>/dev/null) || return 1
      case "$pid" in
        *[!0-9]*|"") return 1 ;;
      esac
      printf '%s\n' "$pid"
    }

    is_our_pid() {
      local pid=$1 comm cmdline
      case "$pid" in
        *[!0-9]*|"") return 1 ;;
      esac
      kill -0 "$pid" 2>/dev/null || return 1
      comm=$(cat "/proc/$pid/comm" 2>/dev/null) || return 1
      [ "$comm" = "sshd" ] || return 1
      cmdline=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null) || return 1
      case "$cmdline" in
        *"$key"*) return 0 ;;
      esac
      return 1
    }

    find_sshd_pids() {
      local d
      for d in /proc/[0-9]*; do
        [ -d "$d" ] || continue
        if is_our_pid "''${d#/proc/}"; then
          printf '%s\n' "''${d#/proc/}"
        fi
      done
    }
  '';

  mkSshdScript =
    name: body:
    pkgs.writeShellScriptBin name ''
      set -eu
      ${toolPath}
      . ${sshdLib}

      ${body}
    '';
in
{
  environment.packages = [
    pkgs.openssh

    (mkSshdScript "sshd-start" ''
      port="$(current_port)"

      umask 077
      mkdir -p "$keydir"
      chmod 700 "$keydir"

      if probe "$port"; then
        printf '%s\n' "$port" > "$portfile"
        echo "sshd already running on port $port"
        exit 0
      else
        probe_rc=$?
      fi

      if [ "$probe_rc" -eq 1 ]; then
        running="$(find_sshd_pids)"
        if [ -n "$running" ]; then
          echo "an sshd process is running but port $port is not answering SSH; run sshd-stop first" >&2
        else
          echo "port $port is open but not answering SSH; another process may own it (sshd-stop will not free it)" >&2
        fi
        exit 1
      fi

      running="$(find_sshd_pids)"
      if [ -n "$running" ]; then
        echo "sshd is already running (pid $(printf '%s' "$running" | tr '\n' ' ')); run sshd-stop first" >&2
        exit 1
      fi

      if [ ! -f "$key" ]; then
        ${ssh-keygen} -q -t ed25519 -N "" -f "$key"
      fi
      chmod 600 "$key"

      # StrictModes=no: Android home directory permissions never look
      # canonical to sshd (the app data parents are not owned by the login
      # user). Redirect all stdio and use -E so the daemonized server does
      # not keep the caller's pty open and startup errors land in the log.
      if ! ${sshd} -E "$logfile" -f /dev/null \
        -p "$port" \
        -h "$key" \
        -o "PidFile=$pidfile" \
        -o "AllowUsers=$(id -un)" \
        -o "StrictModes=no" \
        -o "PasswordAuthentication=no" \
        -o "KbdInteractiveAuthentication=no" \
        -o "PermitRootLogin=no" \
        -o "UsePAM=no" \
        -o "X11Forwarding=no" \
        -o "AllowTcpForwarding=yes" \
        -o "Subsystem sftp internal-sftp" \
        < /dev/null >> "$logfile" 2>&1
      then
        echo "sshd failed to start; last log lines:" >&2
        tail -n 20 "$logfile" >&2 || true
        exit 1
      fi

      i=0
      while [ "$i" -lt 25 ]; do
        if probe "$port"; then
          printf '%s\n' "$port" > "$portfile"
          echo "sshd listening on port $port (pid $(cat "$pidfile" 2>/dev/null || echo unknown))"
          exit 0
        fi
        i=$((i + 1))
        sleep 0.2
      done

      echo "sshd started but port $port is not answering; last log lines:" >&2
      tail -n 20 "$logfile" >&2 || true
      exit 1
    '')

    (mkSshdScript "sshd-stop" ''
      pids="$(find_sshd_pids)"
      if [ -z "$pids" ]; then
        rm -f "$pidfile" "$portfile"
        echo "sshd is not running"
        exit 0
      fi

      for pid in $pids; do
        kill "$pid" 2>/dev/null || true
      done

      i=0
      while [ "$i" -lt 25 ]; do
        remaining="$(find_sshd_pids)"
        if [ -z "$remaining" ]; then
          break
        fi
        i=$((i + 1))
        sleep 0.2
      done

      remaining="$(find_sshd_pids)"
      if [ -n "$remaining" ]; then
        for pid in $remaining; do
          kill -KILL "$pid" 2>/dev/null || true
        done
        echo "sshd did not stop cleanly; sent SIGKILL to $(printf '%s' "$remaining" | tr '\n' ' ')" >&2
      else
        echo "sshd stopped"
      fi

      rm -f "$pidfile" "$portfile"
    '')

    (mkSshdScript "sshd-status" ''
      port="$(current_port)"

      if probe "$port"; then
        pid="$(read_pid 2>/dev/null || true)"
        if [ -n "$pid" ] && is_our_pid "$pid"; then
          echo "sshd running on port $port (pid $pid)"
        else
          echo "sshd running on port $port (pidfile stale or missing)"
        fi
      else
        probe_rc=$?
        if [ "$probe_rc" -eq 1 ]; then
          echo "port $port is open but not answering SSH (wedged sshd or another service)"
        elif [ "$probe_rc" -eq 3 ]; then
          running="$(find_sshd_pids)"
          if [ -n "$running" ]; then
            echo "sshd is running but not answering on port $port (pids $(printf '%s' "$running" | tr '\n' ' '))"
          else
            echo "no sshd process found; port $port did not answer within the probe timeout"
          fi
        else
          echo "sshd is not running (port $port)"
        fi
        exit 1
      fi
    '')
  ];
}
