#include <fcntl.h>
#include <linux/input.h>
#include <sys/ioctl.h>
#include <string.h>
#include <stdio.h>
#include <unistd.h>
int main(int argc,char **argv){
 if(argc!=2)return 2;
 for(int i=0;i<64;i++){
  char path[64],name[128]={0};
  snprintf(path,sizeof path,"/dev/input/event%d",i);
  int fd=open(path,O_RDWR|O_CLOEXEC);
  if(fd<0)continue;
  if(ioctl(fd,EVIOCGNAME(sizeof name),name)<0||strcmp(name,"NVTCapacitiveTouchScreen")){close(fd);continue;}
  struct input_absinfo x,y;
  if(ioctl(fd,EVIOCGABS(ABS_MT_POSITION_X),&x)||ioctl(fd,EVIOCGABS(ABS_MT_POSITION_Y),&y))return 3;
  if(x.minimum||y.minimum||y.maximum!=300799||(x.maximum!=187999&&x.maximum!=300799))return 4;
  int target=!strcmp(argv[1],"wide")?300799:!strcmp(argv[1],"reset")?187999:0;
  if(!target)return 2;
  if(x.maximum!=target){
   x.maximum=target;
   if(ioctl(fd,EVIOCSABS(ABS_MT_POSITION_X),&x)){perror("axis");return 5;}
  }
  if(ioctl(fd,EVIOCGABS(ABS_MT_POSITION_X),&x)||x.maximum!=target)return 6;
  printf("%s maxX=%d\n",path,x.maximum);
  return 0;
 }
 return 1;
}
