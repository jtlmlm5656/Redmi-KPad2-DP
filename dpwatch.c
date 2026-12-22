// Android arm64. Only observe connector status. No display reconfiguration here.
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <string.h>
#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>
#include <sys/prctl.h>

static int matches(int fd, const char *prefix) {
    char b[96];
    ssize_t n=pread(fd,b,sizeof b,0);
    return n >= (ssize_t)strlen(prefix) && !memcmp(b,prefix,strlen(prefix));
}
int main(int argc,char **argv) {
    if(argc!=2 || getppid()<=1) return 1;
    int test=!strcmp(argv[1],"--check");
    pid_t parent=getppid();
    if(!test && atoi(argv[1])!=parent) return 2;
    prctl(PR_SET_PDEATHSIG,SIGTERM);
    if(getppid()!=parent) return 3;
    int fd=open("/sys/class/drm/card0-DP-1/status",O_RDONLY|O_CLOEXEC);
    int audio=open("/sys/class/extcon/dp_audio/state",O_RDONLY|O_CLOEXEC);
    if(!matches(fd,"connected")) return 4;
    int observe=matches(audio,"HDMI=1");
    if(test) { printf("DRM connected, extcon=%d\n",observe);return 0; }
    struct pollfd event={audio,POLLPRI,0};
    if(!observe) event.fd=-1;
    int ready=open("link.ready",O_WRONLY|O_CREAT|O_EXCL,0600);
    if(ready<0) return 5;
    close(ready);
    while(getppid()==parent){
        if(poll(&event,1,50)<0) break;
        if(!matches(fd,"connected") || (observe&&!matches(audio,"HDMI=1")) ||
           access("black.request",F_OK) || !access("disable",F_OK) || !access("remove",F_OK)) break;
    }
    unlink("link.ready");
    if(getppid()==parent) kill(parent,SIGTERM);
    return 0;
}
