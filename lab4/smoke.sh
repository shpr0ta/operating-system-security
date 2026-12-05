#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
make
out=$(mktemp -d)
children=()
shmid=''
fifo_created=0
cleanup() { for p in "${children[@]}"; do kill "$p" 2>/dev/null || :; wait "$p" 2>/dev/null || :; done; [[ -z $shmid ]] || ipcrm -m "$shmid" 2>/dev/null || :; [[ $fifo_created == 0 ]] || rm -f lab4.fifo; rm -rf "$out"; }
trap cleanup EXIT
expect() { local want=$1 rc=0; shift; "$@" || rc=$?; [[ $rc == "$want" ]] || { echo "Expected $want, got $rc: $*" >&2; exit 1; }; }
./pinfo
./forkdemo
./forkdemo multi
./forkdemo signal
./launcher
expect 1 ./launcher missing
./signalwatch > "$out/signal" & p=$!; children=("$p")
for i in {1..100}; do grep -q ready "$out/signal" && break; sleep .02; done
grep -q ready "$out/signal"; kill -USR1 "$p"
for i in {1..100}; do grep -q SIGUSR1 "$out/signal" && break; sleep .02; done
grep -q SIGUSR1 "$out/signal"; kill -TERM "$p"; wait "$p"; children=(); cat "$out/signal"
./pipe-demo
[[ ! -e lab4.fifo && ! -L lab4.fifo ]]; mkfifo -m 600 lab4.fifo; fifo_created=1
./fifo-reader > "$out/fifo" & p=$!; children=("$p"); ./fifo-writer; wait "$p"; children=(); cat "$out/fifo"; grep -q third "$out/fifo"; rm lab4.fifo; fifo_created=0
shmid=$(./shm-writer); ipcs -m -i "$shmid"; ./shm-reader "$shmid"; shmid=''
printf '\n\n' | ./cow-demo
./myps
./myrun /bin/true
expect 127 ./myrun nonexistent-lab4-program
expect 1 ./myrun /bin/false
./mytimeout 2 /bin/true
expect 124 ./mytimeout 1 sleep 5
expect 124 ./mytimeout 1 python3 -c 'import signal,time; signal.signal(signal.SIGTERM,signal.SIG_IGN); time.sleep(10)'
LAB_FAKE=hidden ./safe-launch childinfo 'literal; echo TEST' | tee "$out/safe"; grep -q 'LAB_FAKE=(unset)' "$out/safe"; grep -q 'literal; echo TEST' "$out/safe"
expect 2 ./safe-launch /bin/ls
./mypmap "$$" > "$out/maps"; tail -n 1 "$out/maps"; ./mypmap "$$" x | tail -n 1
./audit-launch > "$out/audit" & p=$!; children=("$p"); for i in {1..100}; do grep -q argv "$out/audit" && break; sleep .02; done
grep -q argv "$out/audit"; ./proc-audit "$p" | tee "$out/audit-result"; grep -q 'argv\[0\] vs exe: different' "$out/audit-result"; kill "$p"; wait "$p" || :; children=()
echo 'SMOKE OK (interactive experiments and strace are separate)'
