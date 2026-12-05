#include "common.h"
#include <sys/ipc.h>
#include <sys/shm.h>
int main(int argc,char **argv){if(argc!=2)return 2;int id=(int)number(argv[1],0,INT_MAX);struct shmid_ds st;if(shmctl(id,IPC_STAT,&st)<0)die("shmctl IPC_STAT");if(st.shm_perm.uid!=getuid()){fprintf(stderr,"not owner\n");return 1;}char *p=shmat(id,NULL,SHM_RDONLY);if(p==(void*)-1)die("shmat");size_t n=strnlen(p,st.shm_segsz);printf("%.*s\n",(int)(n>4096?4096:n),p);if(shmdt(p)<0)die("shmdt");if(shmctl(id,IPC_RMID,NULL)<0)die("shmctl IPC_RMID");return 0;}
