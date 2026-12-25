{ pkgs, ... }:
let
  verifyApollo = pkgs.writeShellScriptBin "verify-apollo" ''
    set -u
    FAIL=0
    pass() { printf "  [OK]   %s\n" "$1"; }
    fail() { printf "  [FAIL] %s\n" "$1"; FAIL=1; }

    echo "=== 1. Boot, Disks & GTX 1060 GPU ==="
    if ${pkgs.sbctl}/bin/sbctl status 2>/dev/null | grep -qi "Secure Boot:.*Enabled"; then
      pass "Lanzaboote Secure Boot enabled"
    else
      fail "Secure Boot not yet enabled (check sbctl status)"
    fi
    for m in / /nix /srv /var/lib/docker /var/lib/monero /mnt/plexy /mnt/timemachine; do
      if mountpoint -q "$m"; then pass "mount $m"; else fail "mount $m missing"; fi
    done
    if ${pkgs.e2fsprogs}/bin/lsattr -d /var/lib/monero | awk '{print $1}' | grep -q C; then
      pass "/var/lib/monero has Btrfs NOCOW (+C)"
    else
      fail "/var/lib/monero missing Btrfs NOCOW (+C)"
    fi
    if nvidia-smi -L >/dev/null 2>&1; then pass "host nvidia-smi OK"; else fail "host nvidia-smi failed"; fi
    if ${pkgs.docker}/bin/docker exec plex nvidia-smi -L >/dev/null 2>&1; then
      pass "plex container GTX 1060 CDI OK"
    else
      fail "plex container nvidia-smi failed"
    fi

    echo "=== 2. Post-Quantum OpenSSH ==="
    if [ -s /etc/ssh/ssh_host_mldsa44_ed25519_key.pub ]; then
      pass "host key ssh_host_mldsa44_ed25519_key present"
    else
      fail "missing ssh_host_mldsa44_ed25519_key"
    fi
    if sshd -T | grep -iq "^kexalgorithms mlkem768x25519-sha256"; then
      pass "sshd PQ KexAlgorithms active"
    else
      fail "sshd PQ KexAlgorithms mismatch"
    fi

    echo "=== 3. Docker Container Health ==="
    UNHEALTHY="$(${pkgs.docker}/bin/docker ps --format '{{.Names}}:{{.Status}}' | grep -iE 'unhealthy|restarting|exited' || true)"
    if [ -z "$UNHEALTHY" ]; then
      COUNT="$(${pkgs.docker}/bin/docker ps -q | wc -l)"
      pass "all $COUNT running containers healthy"
    else
      fail "unhealthy containers: $UNHEALTHY"
    fi

    echo "=== 4. Local Services & Inter-Container Links ==="
    if ${pkgs.curl}/bin/curl -fsS --max-time 5 http://127.0.0.1:8787/ >/dev/null 2>&1 || ${pkgs.curl}/bin/curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://127.0.0.1:8787/ | grep -qE '^[234]'; then
      pass "enchiridion responding on 127.0.0.1:8787"
    else
      fail "enchiridion not reachable on 127.0.0.1:8787"
    fi
    if ${pkgs.docker}/bin/docker exec lidarr curl -fsS --max-time 5 http://plexy:5030/health >/dev/null 2>&1; then
      pass "lidarr -> http://plexy:5030 (slskd alias) OK"
    else
      fail "lidarr -> http://plexy:5030 failed"
    fi
    if ${pkgs.docker}/bin/docker exec monerod wget -qO- http://127.0.0.1:18081/get_height >/dev/null 2>&1; then
      pass "monerod local RPC get_height OK"
    else
      fail "monerod RPC failed"
    fi
    if ${pkgs.iproute2}/bin/ss -tln | grep -q ':445 '; then pass "Time Machine SMB :445 listening"; else fail "SMB :445 not listening"; fi
    if ${pkgs.iproute2}/bin/ss -tln | grep -q ':50300 '; then pass "Soulseek P2P :50300 listening"; else fail "Soulseek :50300 not listening"; fi

    echo "=== 5. Tailscale & docktail Services ==="
    for svc in bn booru calibre git home lidarr links pass plex rss search slskd uptime; do
      code="$(${pkgs.curl}/bin/curl -ksS -o /dev/null -w '%{http_code}' --max-time 8 "https://$svc.coat-matrix.ts.net/" || echo 000)"
      if echo "$code" | grep -qE '^[234]'; then
        pass "https://$svc.coat-matrix.ts.net (HTTP $code)"
      else
        fail "https://$svc.coat-matrix.ts.net (HTTP $code)"
      fi
    done

    exit "$FAIL"
  '';
in
{
  environment.systemPackages = [ verifyApollo ];
}
