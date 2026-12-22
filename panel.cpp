namespace android {
struct IBinder;
template<class T> struct sp { T* ptr; ~sp(){} };
struct PhysicalDisplayId { unsigned long id; };
struct SurfaceComposerClient {
 static sp<IBinder> getPhysicalDisplayToken(PhysicalDisplayId);
 static void setDisplayPowerMode(const sp<IBinder>&,int);
};
}
extern "C" void _exit(int);
extern "C" void run(unsigned long* stack){
 using namespace android;
 if(stack[0]!=2) _exit(2);
 auto cmd=(char*)stack[2];
 auto token=SurfaceComposerClient::getPhysicalDisplayToken({4627039422300187648UL});
 if(!token.ptr) _exit(3);
 if(cmd[0]=='?' && !cmd[1]) _exit(0);
 if(cmd[1] || (cmd[0]!='0' && cmd[0]!='2')) _exit(4);
 SurfaceComposerClient::setDisplayPowerMode(token,cmd[0]-'0');
 _exit(0);
}
asm(".global _start\n_start:\n mov x0, sp\n bl run\n");
