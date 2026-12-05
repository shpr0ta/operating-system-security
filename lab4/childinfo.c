#include "common.h"
int main(int argc,char **argv){printf("childinfo PID=%ld\n",(long)getpid());for(int i=0;i<argc;i++)printf("argv[%d]=%s\n",i,argv[i]);const char *keys[]={"LAB_MODE","LAB_USER","LAB_FAKE"};for(size_t i=0;i<sizeof keys/sizeof keys[0];i++){const char *s=getenv(keys[i]);printf("%s=%s\n",keys[i],s?s:"(unset)");}return 0;}
