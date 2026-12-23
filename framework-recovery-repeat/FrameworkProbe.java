package com.android.server.display;
import java.lang.reflect.*;
import java.io.File;

// Compile-only signatures. Only SwapLab*.class goes into the dex.
class DisplayAdapter {}
class DisplayDeviceInfo { public String uniqueId, name; public int width,height,type,densityDpi; }
abstract class DisplayDevice {
 public DisplayDevice(DisplayAdapter a,android.os.IBinder b,String id,android.content.Context c){}
 public abstract DisplayDeviceInfo getDisplayDeviceInfoLocked();
}

public class FrameworkProbe {
 static final class Screen extends DisplayDevice {
  final DisplayDeviceInfo info = new DisplayDeviceInfo();
  Screen(String id,int w,int h,int dpi,int type){
   super(null,null,id,null);
   info.uniqueId=id; info.name=id; try { Class<?> ad=Class.forName("android.view.DisplayAddress"); info.getClass().getField("address").set(info,ad.getMethod("fromPhysicalDisplayId",long.class).invoke(null,Long.parseLong(id.substring(6)))); }catch(Exception e){throw new RuntimeException(e);} info.width=w; info.height=h; info.densityDpi=dpi; info.type=type;
  }
  public DisplayDeviceInfo getDisplayDeviceInfoLocked(){ return info; }
 }
 static Class<?> type(String name) throws Exception {
  return Class.forName("com.android.server.display."+name);
 }
 public static void main(String[] args) throws Exception {
  // The standalone VM needs its own display-info cache backing.
  Class<?> mem=Class.forName("com.android.internal.os.ApplicationSharedMemory");
  mem.getMethod("setInstance",mem).invoke(null,mem.getMethod("create").invoke(null));
  Class<?> mapperType=type("LogicalDisplayMapper");
  Method fix=mapperType.getDeclaredMethod("kpadRecoverPrimaryLocked",DisplayDevice.class);
  fix.setAccessible(true);
  Class<?> unsafeType=Class.forName("sun.misc.Unsafe");
  Field uf=unsafeType.getDeclaredField("theUnsafe"); uf.setAccessible(true);
  Object unsafe=uf.get(null);
  Method alloc=unsafeType.getMethod("allocateInstance",Class.class);
  Class<?> ld=type("LogicalDisplay"), cache=Class.forName("android.util.CopyOnWriteSparseArray");
  Object shared=cache.getDeclaredConstructor().newInstance();
  Constructor<?> ctor=ld.getDeclaredConstructor(int.class,int.class,DisplayDevice.class,cache);
  ctor.setAccessible(true);
  Screen panel=new Screen("local:4627039422300187648",1880,3008,450,1);
  Screen dp=new Screen("local:4639175559211316225",2560,1440,218,2);
  Object zero=ctor.newInstance(0,0,dp,shared), second=ctor.newInstance(2,2,panel,shared);
  android.util.SparseArray<Object> displays=new android.util.SparseArray<>();
  displays.put(0,zero); displays.put(2,second);
  Object mapper=alloc.invoke(unsafe,mapperType);
  put(mapper,"mLogicalDisplays",displays);
  Class<?> producer=type("layout.DisplayIdProducer");
  Object ids=Proxy.newProxyInstance(producer.getClassLoader(),new Class[]{producer},(p,m,a)->Boolean.TRUE.equals(a[0])?0:2);
  Class<?> map=type("DeviceStateToLayoutMap");
  Constructor<?> mc=map.getDeclaredConstructor(producer,File.class,boolean.class);mc.setAccessible(true);
  Object layouts=mc.newInstance(ids,new File(args[0]),true);
  put(mapper,"mDeviceStateToLayoutMap",layouts);
  Class<?> builder=Class.forName("android.hardware.devicestate.DeviceState$Configuration$Builder");
  Object b=builder.getConstructor(int.class,String.class).newInstance(1,"KPAD_DP_TRIAL");
  Object config=builder.getMethod("build").invoke(b);
  Object state=Class.forName("android.hardware.devicestate.DeviceState").getConstructor(config.getClass()).newInstance(config);
  put(mapper,"mDeviceState",state);
  Object repo=alloc.invoke(unsafe,type("DisplayDeviceRepository"));
  java.util.ArrayList<Object> hardware=new java.util.ArrayList<>();
  hardware.add(panel);
  put(repo,"mDisplayDevices",hardware);
  put(mapper,"mDisplayDeviceRepo",repo);
  Method primary=ld.getDeclaredMethod("getPrimaryDisplayDeviceLocked");primary.setAccessible(true);

  Class<?> layout=type("layout.Layout");
  Object fallback=alloc.invoke(unsafe,layout), trial=alloc.invoke(unsafe,layout);
  put(fallback,"mDisplays",new java.util.ArrayList<>());
  put(trial,"mDisplays",new java.util.ArrayList<>());
  Method mapPut=map.getDeclaredMethod("put",int.class,layout);mapPut.setAccessible(true);
  Method mapGet=map.getDeclaredMethod("get",int.class);mapGet.setAccessible(true);
  mapPut.invoke(layouts,0,fallback);mapPut.invoke(layouts,1,trial);
  Object cb=builder.getConstructor(int.class,String.class).newInstance(0,"DEFAULT");
  Object cfg=builder.getMethod("build").invoke(cb);
  Object state0=state.getClass().getConstructor(cfg.getClass()).newInstance(cfg);
  Method restore=mapperType.getDeclaredMethod("kpadRestoreTrialLayoutLocked",state.getClass());restore.setAccessible(true);
  Method swap=ld.getDeclaredMethod("swapDisplaysLocked",ld);swap.setAccessible(true);
  for(int cycle=0;cycle<5;cycle++){
   if(cycle>0)swap.invoke(zero,second);
   put(mapper,"mDeviceState",state);
   hardware.clear();
   fix.invoke(mapper,dp);
   if(primary.invoke(zero)!=dp)throw new AssertionError("missing panel must block fallback");
   hardware.add(panel);
   fix.invoke(mapper,panel);
   if(primary.invoke(zero)!=dp)throw new AssertionError("non DP removal changed primary");
   fix.invoke(mapper,dp);
   if(primary.invoke(zero)!=panel || primary.invoke(second)!=dp)throw new AssertionError("bad primary transfer");
   if(mapGet.invoke(layouts,1)!=fallback)throw new AssertionError("trial not suspended");
   fix.invoke(mapper,dp);
   restore.invoke(mapper,state);
   if(mapGet.invoke(layouts,1)!=fallback)throw new AssertionError("premature trial restore");
   put(mapper,"mDeviceState",state0);
   restore.invoke(mapper,state0);
   if(mapGet.invoke(layouts,1)!=trial)throw new AssertionError("trial lost after reset");
   put(mapper,"mDeviceState",state0);
   restore.invoke(mapper,state0);
   System.out.println("PASS repeated recovery cycle "+cycle);
  }

 }
 static void put(Object target,String name,Object value)throws Exception{
  Field f=target.getClass().getDeclaredField(name);f.setAccessible(true);f.set(target,value);
 }
}
