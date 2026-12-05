#!/usr/bin/env bash
# Run from ~/BOS/lab4: bash collect-lab4.sh "$$"
set -u
export LC_ALL=C
cd -- "$(dirname -- "$0")" || exit 1
shell_pid=${1:-$PPID}
[[ $shell_pid =~ ^[0-9]+$ && -r /proc/$shell_pid/status ]] || exit 2
mkdir -p results
work=$(mktemp -d "$PWD/results/auto.XXXXXX") || exit 1
children=()
cleanup(){ local p; for p in "${children[@]}"; do if [[ $(ps -p "$p" -o ppid= 2>/dev/null | tr -d ' ') == "$$" ]]; then kill -CONT "$p" 2>/dev/null || :; kill -TERM "$p" 2>/dev/null || :; fi; done; wait 2>/dev/null || :; }
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
section(){ printf '\n========== %s ==========\n' "$*"; }
run(){ printf '\n$'; printf ' %q' "$@"; printf '\n'; "$@"; local rc=$?; printf '[exit=%s]\n' "$rc"; return 0; }
stop(){ kill -TERM "$1" 2>/dev/null || :; wait "$1" 2>/dev/null || :; }
ready(){ local i; for i in {1..100}; do grep -q "$2" "$1" 2>/dev/null && return 0; sleep .05; done; echo "FAILED waiting for $2"; return 1; }
section 'Environment'
run hostname; run id; run uname -m; run cat /etc/os-release; run make
section '2.1.1 shell'
run ps -p "$shell_pid" -o pid,ppid,uid,user,tty,stat,args
parent=$(ps -p "$shell_pid" -o ppid= | tr -d ' ')
run ps -p "$parent" -o pid,ppid,uid,user,tty,stat,args
run readlink "/proc/$shell_pid/fd/0"
section '2.1.2 ps'
run ps -ef; run ps aux; run ps -p "1,$shell_pid,$parent" -o pid,ppid,user,stat,args
section '2.1.3 tree'
run pstree -p 1; run pstree -sp "$shell_pid"; run ps -p 1 -o pid,ppid,comm
section '2.1.4-2.1.5 sleep'
sleep 120 & p=$!; children+=("$p"); sleep .1
run pgrep -a -u "$UID" -P "$$" -x sleep; run ps -p "$p" -o pid,ppid,user,stat,args
run top -b -d 1 -n 3 -p "$p"; run ps -p "$p" -o pid,ppid,stat,pcpu,pmem,time,args
stop "$p"; run ps -p "$p"
section '2.1.6 status and cmdline'
run grep -E '^(Name|Pid|PPid|State|Uid|Threads):' "/proc/$shell_pid/status"
tr '\0' '\n' < "/proc/$shell_pid/cmdline"; run od -An -tx1c "/proc/$shell_pid/cmdline"
section '2.1.7 self'
run readlink /proc/self; run cat /proc/self/comm; run cat "/proc/$shell_pid/comm"; run readlink /proc/self/exe; run readlink "/proc/$shell_pid/exe"
section '2.1.8-2.1.9 exe cwd threads'
run readlink "/proc/$shell_pid/exe"; run readlink "/proc/$shell_pid/cwd"; run ps -p "$shell_pid" -o pid,comm,args; run ps -L -p "$shell_pid" -o pid,tid,stat,comm; run grep '^Threads:' "/proc/$shell_pid/status"; run ls "/proc/$shell_pid/task"
section '2.1.10 maps'
sleep 120 & p=$!; children+=("$p"); sleep .1
run cat "/proc/$p/maps"; run grep -E '^(VmSize|VmRSS):' "/proc/$p/status"; stop "$p"
section '2.1.11 kernel threads (unprivileged)'
run ps -p 2 -o pid,ppid,user,stat,comm
ps --ppid 2 -o pid,ppid,user,stat,comm | head -n 12
for p in $(ps --ppid 2 -o pid= | head -n 3) "$shell_pid"; do run ps -p "$p" -o pid,ppid,user,stat,comm; run readlink "/proc/$p/exe"; run wc -c "/proc/$p/cmdline" "/proc/$p/maps"; done
section '2.2.3-2.2.5 background jobs (automated, terminal demonstration separate)'
(while :; do printf 'A %s\n' "$BASHPID"; sleep 1; done) >> "$work/jobs.log" & a=$!; children+=("$a")
(while :; do printf 'B %s\n' "$BASHPID"; sleep 1; done) >> "$work/jobs.log" & b=$!; children+=("$b")
sleep 2; jobs -l; run cat "$work/jobs.log"; run kill -STOP "$a"; sleep 3; run ps -p "$a,$b" -o pid,ppid,stat,args; run tail -n 8 "$work/jobs.log"; run kill -CONT "$a"; sleep 2; run tail -n 8 "$work/jobs.log"; stop "$a"; stop "$b"; jobs -l; run ps -p "$a,$b"
section '2.2.8-2.2.9 nice and renice'
nice -n 5 sleep 120 & a=$!; children+=("$a"); nice -n 10 sleep 120 & b=$!; children+=("$b"); sleep .1
run ps -p "$a,$b" -o pid,ni,pri,stat,args; run top -b -n 2 -d 1 -p "$a,$b"; run renice -n 15 -p "$a"; run ps -p "$a" -o pid,ni,pri,args; run renice -n 5 -p "$a"; run ps -p "$a" -o pid,ni,pri,args; stop "$a"; stop "$b"
section '2.2.10 exec (automated equivalent)'
bash -c 'printf "before exec PID=%s\n" "$$"; exec sleep 120' & p=$!; children+=("$p"); sleep .2; run ps -p "$p" -o pid,ppid,comm,args; stop "$p"
section '2.3.1 file descriptors of interactive shell'
run ls -l "/proc/$shell_pid/fd"; run ls -l /dev/stdin /dev/stdout /dev/stderr
section '2.3.2 redirection'
ls -ld . "$work/nonexistent" > "$work/stdout.txt" 2> "$work/stderr.txt"; run cat "$work/stdout.txt" "$work/stderr.txt"
ls -ld . "$work/nonexistent" > "$work/combined.txt" 2>&1; run cat "$work/combined.txt"
section '2.3.3-2.3.4 FD and unlink (collector Bash)'
exec 3> "$work/fd-test.txt"; exec 4< "$work/fd-test.txt"
run cat /proc/$$/fdinfo/{3,4}; printf 'alpha\nbeta\n' >&3; IFS= read -r line <&4; printf 'read=%s\n' "$line"; run ls -l /proc/$$/fd/{3,4}; run cat /proc/$$/fdinfo/{3,4}
run rm "$work/fd-test.txt"; run cat "$work/fd-test.txt"; run ls -l /proc/$$/fd/{3,4}; IFS= read -r line <&4; printf 'read after unlink=%s\n' "$line"; exec 3>&-; exec 4<&-; run ls -l /proc/$$/fd
section '2.3.6-2.3.9 FIFO (automated, two-terminal demonstration separate)'
fifo="$work/shell.fifo"; run mkfifo "$fifo"; run stat -c '%F %U %a %A' "$fifo"; printf 'regular\n' > "$work/regular.txt"; run ls -l "$fifo" "$work/regular.txt"
cat "$fifo" > "$work/reader.txt" & p=$!; children+=("$p"); sleep .2; run ps -p "$p" -o pid,stat,wchan,comm; printf 'one\ntwo\nthree\n' > "$fifo"; wait "$p"; run cat "$work/reader.txt"
bash -c 'printf "writer first\n" > "$1"' _ "$fifo" & p=$!; children+=("$p"); sleep .2; run ps -p "$p" -o pid,stat,wchan,comm; run cat "$fifo"; wait "$p"
cat "$fifo" > "$work/reader1.txt" & a=$!; children+=("$a"); cat "$fifo" > "$work/reader2.txt" & b=$!; children+=("$b"); sleep .5; seq 1 20000 > "$fifo"; wait "$a" "$b"; run wc -lc "$work/reader1.txt" "$work/reader2.txt"; seq 1 20000 | wc -c; run head -n 5 "$work/reader1.txt" "$work/reader2.txt"; run chmod 600 "$fifo"; run stat -c '%F %U %a %A' "$fifo"; run rm "$fifo"
section '2.4.1 pinfo'
./pinfo 3 & p=$!; children+=("$p"); sleep .1; run ps -p "$p" -o pid,ppid,ruid,euid,comm; run grep -E '^(Pid|PPid|Uid):' "/proc/$p/status"; wait "$p"
section '2.4.2-2.4.8 and 2.5 smoke'
run bash smoke.sh
section '2.4.9 copy-on-write with smaps_rollup'
mkfifo "$work/cow.in"; exec 7<> "$work/cow.in"
./cow-demo < "$work/cow.in" 7>&- > "$work/cow.out" 2>&1 & p=$!; children+=("$p")
if ready "$work/cow.out" BEFORE; then
  c=$(sed -n 's/^parent PID=[0-9]* child=\([0-9]*\).*/\1/p' "$work/cow.out" | head -n 1)
  run cat "$work/cow.out"
  for x in "$p" "$c"; do echo "BEFORE PID=$x"; run grep -E '^(Rss|Pss|Shared_Clean|Shared_Dirty|Private_Clean|Private_Dirty):' "/proc/$x/smaps_rollup"; done
  printf '\n' >&7
  if ready "$work/cow.out" AFTER; then
    for x in "$p" "$c"; do echo "AFTER PID=$x"; run grep -E '^(Rss|Pss|Shared_Clean|Shared_Dirty|Private_Clean|Private_Dirty):' "/proc/$x/smaps_rollup"; done
    printf '\n' >&7; wait "$p"
  else stop "$p"; fi
else stop "$p"; fi
exec 7>&-; run cat "$work/cow.out"; rm -f "$work/cow.in"
section '2.4.10 zombie and waitpid'
for mode in zombie wait; do
  if [[ $mode == zombie ]]; then ./zombie-demo > "$work/$mode.out" & else ./zombie-demo wait > "$work/$mode.out" & fi
  p=$!; children+=("$p"); sleep 1; run cat "$work/$mode.out"; c=$(sed -n 's/^parent=[0-9]* child=\([0-9]*\).*/\1/p' "$work/$mode.out" | head -n 1); run ps -p "$p,$c" -o pid,ppid,stat,comm; wait "$p"; run ps -p "$c"
done
section '2.4.11 orphan'
./orphan-demo > "$work/orphan.out"; sleep .3; run cat "$work/orphan.out"; c=$(sed -n 's/^child=[0-9]* new PPID=\([0-9]*\).*/\1/p' "$work/orphan.out" | head -n 1); [[ -z $c ]] || run ps -p "$c" -o pid,ppid,comm,args
section '2.4.12 pthreads'
./threads-demo > "$work/threads.out" & p=$!; children+=("$p"); sleep .5; run cat "$work/threads.out"; run ps -L -p "$p" -o pid,tid,stat,comm; run ls "/proc/$p/task"; run grep '^Threads:' "/proc/$p/status"; wait "$p"; run cat "$work/threads.out"
section '2.4.13 strace'
for name in forkdemo launcher myrun; do
  case $name in forkdemo) args=(multi);; launcher) args=();; myrun) args=(/bin/true);; esac
  run strace -e trace=process -o "$work/$name.trace" "./$name" "${args[@]}"; run cat "$work/$name.trace"
  run strace -f -e trace=process -o "$work/$name-follow.trace" "./$name" "${args[@]}"; run cat "$work/$name-follow.trace"
done
section '2.5.1 compare ps'
run ./myps; run ps -U "$UID" -o pid,ppid,state,comm
section '2.5.5 compare maps and errors'
sleep 120 & p=$!; children+=("$p"); sleep .2; run ./mypmap "$p"; run pmap "$p"; run ./mypmap "$p" x; stop "$p"; run ./mypmap "$p"; run ./mypmap 1
section '2.5.6 audit comparison'
./audit-launch > "$work/audit.out" & p=$!; children+=("$p"); sleep .3; run ./proc-audit "$p"; run ps -p "$p" -o pid,comm,args; tr '\0' '\n' < "/proc/$p/cmdline"; run cat "/proc/$p/comm"; run readlink "/proc/$p/exe"; stop "$p"
section 'END automated collection; interactive exercises remain'
printf 'Intermediate files: %s\n' "$work"
