CC ?= cc
CPPFLAGS += -D_GNU_SOURCE
CFLAGS ?= -std=c17 -O0 -g -Wall -Wextra -Wpedantic
PROGRAMS = pinfo forkdemo launcher childinfo signalwatch pipe-demo fifo-reader fifo-writer shm-writer shm-reader cow-demo zombie-demo orphan-demo threads-demo myps myrun mytimeout safe-launch mypmap proc-audit audit-target audit-launch
.PHONY: all clean
all: $(PROGRAMS)
%: %.c common.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $< -o $@ -pthread
clean:
	rm -f $(PROGRAMS)
