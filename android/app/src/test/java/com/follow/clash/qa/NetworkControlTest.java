package com.follow.clash.qa;
import java.util.concurrent.atomic.AtomicInteger;
public final class NetworkControlTest {
 static int assertions;
 static void check(boolean x) { assertions++; if (!x) throw new AssertionError("assertion "+assertions); }
 static class Fake implements NetworkControl.Platform {
  int reads,creates,connects,closes,lastTimeout; long now; boolean drift,vpn,fail,expire,closeFail; Exception failure; Runnable afterConnect,afterSnapshot; Object token=new Object();
  public long nowMs(){return now;}
  public NetworkControl.Snapshot snapshot(Runnable guard){reads++;if(expire)now=10001;if(reads==2){check(closes==1);if(afterSnapshot!=null)afterSnapshot.run();}return new NetworkControl.Snapshot(drift&&reads==2?new Object():token,1,vpn?1:0,0,!vpn,true,true,true,false);}
  public NetworkControl.Wire open(Object key){creates++;return new NetworkControl.Wire(){public void connect(int timeoutMs)throws Exception{lastTimeout=timeoutMs;connects++;if(afterConnect!=null)afterConnect.run();if(failure!=null)throw failure;if(fail)throw new IllegalStateException("private.example");}public void close(){closes++;if(closeFail)throw new IllegalStateException("private close");}};}
 }
 public static void main(String[] args) {
  Fake p=new Fake();NetworkControl c=new NetworkControl(p);NetworkControl.Result r=c.run();check(r.complete&&r.connected&&r.attempts==1&&p.reads==2&&p.closes==1);check(!r.json("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").contains("private"));
  check(r.json("a".repeat(32)).contains("\"activeCellular\":true")&&r.json("a".repeat(32)).contains("\"activeWifi\":false"));
  check(!c.run().complete&&p.connects==1);
  p=new Fake();p.vpn=true;r=new NetworkControl(p).run();check(!r.complete&&p.creates==0&&p.connects==0);
  p=new Fake();p.drift=true;r=new NetworkControl(p).run();check(!r.complete&&p.connects==1&&p.closes==1&&!r.connected);
  p=new Fake();p.fail=true;r=new NetworkControl(p).run();check(!r.complete&&p.connects==1&&p.closes==1&&!r.json("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").contains("private.example"));
  p=new Fake();p.expire=true;r=new NetworkControl(p).run();check(!r.complete&&p.connects==0);
  p=new Fake();c=new NetworkControl(p);c.cancel();r=c.run();check(!r.complete&&p.connects==0);
  p=new Fake();p.closeFail=true;r=new NetworkControl(p).run();check(!r.complete&&!r.closed&&p.closes==1&&p.reads==1&&r.error.equals("socket_close_unknown"));
  p=new Fake();NetworkControl finalControl=new NetworkControl(p);p.afterSnapshot=finalControl::cancel;r=finalControl.run();check(!r.complete&&p.closes==1&&p.connects==1);
  p=new Fake();NetworkControl cancelDuring=new NetworkControl(p);p.afterConnect=cancelDuring::cancel;r=cancelDuring.run();check(!r.complete&&r.closed&&p.closes==1&&p.reads==1);
  for(int which=0;which<7;which++){
   final int bad=which;Fake badPlatform=new Fake(){public NetworkControl.Snapshot snapshot(Runnable guard){return new NetworkControl.Snapshot(bad==0?null:token,bad==1?0:bad==2?65:1,0,bad==3?1:0,bad!=4,bad!=5,bad!=6,true,false);}};
   r=new NetworkControl(badPlatform).run();check(!r.complete&&badPlatform.creates==0&&badPlatform.connects==0);
  }
  Fake slow=new Fake(){public NetworkControl.Snapshot snapshot(Runnable guard){now=9000;return super.snapshot(guard);}};
  r=new NetworkControl(slow).run();check(r.complete&&slow.lastTimeout==1000);
  AtomicInteger calls=new AtomicInteger();Object token=new Object();
  NetworkControl.Networks source=new NetworkControl.Networks(){public Object active(){calls.incrementAndGet();return token;}public Object[] all(){calls.incrementAndGet();return new Object[]{token,new Object()};}public NetworkControl.Capabilities capabilities(Object key){calls.incrementAndGet();return new NetworkControl.Capabilities(false,true,true,true,true,false);}};
  NetworkControl.Snapshot snapshot=NetworkControl.observe(source,()->{});check(snapshot.eligible()&&calls.get()==5);
  calls.set(0);try{NetworkControl.observe(source,()->{if(calls.get()==3)throw new IllegalStateException();});throw new AssertionError();}catch(IllegalStateException expected){check(calls.get()==3);}
  calls.set(0);NetworkControl.Networks huge=new NetworkControl.Networks(){public Object active(){calls.incrementAndGet();return token;}public Object[] all(){calls.incrementAndGet();return new Object[65];}public NetworkControl.Capabilities capabilities(Object key){throw new AssertionError();}};
  try{NetworkControl.observe(huge,()->{});throw new AssertionError();}catch(IllegalStateException expected){check(calls.get()==2);}
  Exception[] failures={new java.net.SocketTimeoutException("private"),new java.net.ConnectException("private"),new java.net.NoRouteToHostException("private"),new java.net.SocketException("private"),new SecurityException("private"),new RuntimeException("private")};
  String[] buckets={"socket_timeout","connect_exception","no_route","socket_exception","security","other_exception"};
  for(int i=0;i<failures.length;i++){
   Fake f=new Fake();f.failure=failures[i];NetworkControl.Result typed=new NetworkControl(f).run();
   check(typed.failureBucket.equals(buckets[i])&&typed.connectInvoked&&Boolean.FALSE.equals(typed.connectReturned)&&typed.connectElapsedMs==0&&!typed.sessionCancelled&&!typed.deadlineReached);
   check(!typed.json("a".repeat(32)).contains("private"));
  }
  Fake late=new Fake();late.afterConnect=()->late.now=10001;r=new NetworkControl(late).run();check(!r.complete&&r.failureBucket.equals("session_deadline")&&Boolean.TRUE.equals(r.connectReturned)&&r.connectElapsedMs==10001&&r.deadlineReached);
  Fake both=new Fake();both.failure=new java.net.SocketTimeoutException("private");both.closeFail=true;r=new NetworkControl(both).run();check(r.failureBucket.equals("socket_timeout")&&r.closeFailure&&!r.closed&&!r.error.equals("socket_close_unknown"));
  Fake zero=new Fake();zero.vpn=true;r=new NetworkControl(zero).run();check(!r.connectInvoked&&r.connectReturned==null&&r.connectElapsedMs==null);
  Fake finalEdge=new Fake(){int ticks;public long nowMs(){return ++ticks>=10?10001:0;}};
  r=new NetworkControl(finalEdge).run();check(!(r.complete&&(r.deadlineReached||r.sessionCancelled)));
  check(QaTarget.TARGET_CLASS.equals("original_cp_public_https")&&QaTarget.PORT==443);
  check(java.util.Arrays.equals(QaTarget.address(),new byte[]{45,76,(byte)203,(byte)242}));
  byte[] mutable=QaTarget.address();mutable[0]=0;check(QaTarget.address()[0]==45);
  for(int bits:new int[]{0,2,3}){
   final int transport=bits;Fake f=new Fake(){public NetworkControl.Snapshot snapshot(Runnable guard){reads++;return new NetworkControl.Snapshot(token,1,0,0,true,true,true,(transport&1)!=0,(transport&2)!=0);}};
   r=new NetworkControl(f).run();check(!r.complete&&f.creates==0&&f.connects==0&&r.error.equals("app_network_not_eligible"));
  }
  Fake transportChanged=new Fake(){public NetworkControl.Snapshot snapshot(Runnable guard){reads++;return new NetworkControl.Snapshot(token,1,0,0,true,true,true,reads==1,reads==2);}};
  r=new NetworkControl(transportChanged).run();check(!r.complete&&transportChanged.connects==1&&transportChanged.closes==1&&r.error.equals("app_network_changed"));
  check(snapshot.cellular&&!snapshot.wifi);
  System.out.println(assertions+" NetworkControl assertions passed; no real network");
 }
}
