package com.follow.clash.qa;
import java.util.concurrent.atomic.AtomicInteger;
public final class SgNetworkControlTest {
 static int assertions;
 static void check(boolean x) { assertions++; if (!x) throw new AssertionError("assertion "+assertions); }
 static class Fake implements SgNetworkControl.Platform {
  int reads,creates,connects,closes,lastTimeout; long now; boolean drift,vpn,fail,expire,closeFail; Exception failure; Runnable afterConnect,afterSnapshot; Object token=new Object();
  public long nowMs(){return now;}
  public SgNetworkControl.Snapshot snapshot(Runnable guard){reads++;if(expire)now=10001;if(reads==2){check(closes==1);if(afterSnapshot!=null)afterSnapshot.run();}return new SgNetworkControl.Snapshot(drift&&reads==2?new Object():token,1,vpn?1:0,0,!vpn,true,true,true,false);}
  public SgNetworkControl.Wire open(Object key){creates++;return new SgNetworkControl.Wire(){public void connect(int timeoutMs)throws Exception{lastTimeout=timeoutMs;connects++;if(afterConnect!=null)afterConnect.run();if(failure!=null)throw failure;if(fail)throw new IllegalStateException("private.example");}public void close(){closes++;if(closeFail)throw new IllegalStateException("private close");}};}
 }
 public static void main(String[] args) {
  Fake wifi=new Fake(){public SgNetworkControl.Snapshot snapshot(Runnable g){return new SgNetworkControl.Snapshot(token,1,0,0,true,true,true,false,true);}};check(new SgNetworkControl(wifi).run().complete);
  Fake p=new Fake();SgNetworkControl c=new SgNetworkControl(p);SgNetworkControl.Result r=c.run();check(r.complete&&r.connected&&r.attempts==1&&p.reads==2&&p.closes==1);check(!r.json("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").contains("private"));
  check(r.json("a".repeat(32)).contains("\"activeCellular\":true")&&r.json("a".repeat(32)).contains("\"activeWifi\":false"));
  check(!c.run().complete&&p.connects==1);
  p=new Fake();p.vpn=true;r=new SgNetworkControl(p).run();check(!r.complete&&p.creates==0&&p.connects==0);
  p=new Fake();p.drift=true;r=new SgNetworkControl(p).run();check(!r.complete&&p.connects==1&&p.closes==1&&!r.connected);
  p=new Fake();p.fail=true;r=new SgNetworkControl(p).run();check(!r.complete&&p.connects==1&&p.closes==1&&!r.json("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").contains("private.example"));
  p=new Fake();p.expire=true;r=new SgNetworkControl(p).run();check(!r.complete&&p.connects==0);
  p=new Fake();c=new SgNetworkControl(p);c.cancel();r=c.run();check(!r.complete&&p.connects==0);
  p=new Fake();p.closeFail=true;r=new SgNetworkControl(p).run();check(!r.complete&&!r.closed&&p.closes==1&&p.reads==1&&r.error.equals("socket_close_unknown"));
  p=new Fake();SgNetworkControl finalControl=new SgNetworkControl(p);p.afterSnapshot=finalControl::cancel;r=finalControl.run();check(!r.complete&&p.closes==1&&p.connects==1);
  p=new Fake();SgNetworkControl cancelDuring=new SgNetworkControl(p);p.afterConnect=cancelDuring::cancel;r=cancelDuring.run();check(!r.complete&&r.closed&&p.closes==1&&p.reads==1);
  for(int which=0;which<7;which++){
   final int bad=which;Fake badPlatform=new Fake(){public SgNetworkControl.Snapshot snapshot(Runnable guard){return new SgNetworkControl.Snapshot(bad==0?null:token,bad==1?0:bad==2?65:1,0,bad==3?1:0,bad!=4,bad!=5,bad!=6,true,false);}};
   r=new SgNetworkControl(badPlatform).run();check(!r.complete&&badPlatform.creates==0&&badPlatform.connects==0);
  }
  Fake slow=new Fake(){public SgNetworkControl.Snapshot snapshot(Runnable guard){now=9000;return super.snapshot(guard);}};
  r=new SgNetworkControl(slow).run();check(r.complete&&slow.lastTimeout==1000);
  AtomicInteger calls=new AtomicInteger();Object token=new Object();
  SgNetworkControl.Networks source=new SgNetworkControl.Networks(){public Object active(){calls.incrementAndGet();return token;}public Object[] all(){calls.incrementAndGet();return new Object[]{token,new Object()};}public SgNetworkControl.Capabilities capabilities(Object key){calls.incrementAndGet();return new SgNetworkControl.Capabilities(false,true,true,true,true,false);}};
  SgNetworkControl.Snapshot snapshot=SgNetworkControl.observe(source,()->{});check(snapshot.eligible()&&calls.get()==5);
  calls.set(0);try{SgNetworkControl.observe(source,()->{if(calls.get()==3)throw new IllegalStateException();});throw new AssertionError();}catch(IllegalStateException expected){check(calls.get()==3);}
  calls.set(0);SgNetworkControl.Networks huge=new SgNetworkControl.Networks(){public Object active(){calls.incrementAndGet();return token;}public Object[] all(){calls.incrementAndGet();return new Object[65];}public SgNetworkControl.Capabilities capabilities(Object key){throw new AssertionError();}};
  try{SgNetworkControl.observe(huge,()->{});throw new AssertionError();}catch(IllegalStateException expected){check(calls.get()==2);}
  Exception[] failures={new java.net.SocketTimeoutException("private"),new java.net.ConnectException("private"),new java.net.NoRouteToHostException("private"),new java.net.SocketException("private"),new SecurityException("private"),new RuntimeException("private")};
  String[] buckets={"socket_timeout","connect_exception","no_route","socket_exception","security","other_exception"};
  for(int i=0;i<failures.length;i++){
   Fake f=new Fake();f.failure=failures[i];SgNetworkControl.Result typed=new SgNetworkControl(f).run();
   check(typed.failureBucket.equals(buckets[i])&&typed.connectInvoked&&Boolean.FALSE.equals(typed.operationReturned)&&typed.operationElapsedMs==0&&!typed.sessionCancelled&&!typed.deadlineReached);
   check(!typed.json("a".repeat(32)).contains("private"));
  }
  Fake late=new Fake();late.afterConnect=()->late.now=10001;r=new SgNetworkControl(late).run();check(!r.complete&&r.failureBucket.equals("session_deadline")&&Boolean.TRUE.equals(r.operationReturned)&&r.operationElapsedMs==10001&&r.deadlineReached);
  Fake both=new Fake();both.failure=new java.net.SocketTimeoutException("private");both.closeFail=true;r=new SgNetworkControl(both).run();check(r.failureBucket.equals("socket_timeout")&&r.closeFailure&&!r.closed&&!r.error.equals("socket_close_unknown"));
  Fake zero=new Fake();zero.vpn=true;r=new SgNetworkControl(zero).run();check(!r.connectInvoked&&r.operationReturned==null&&r.operationElapsedMs==null);
  Fake finalEdge=new Fake(){int ticks;public long nowMs(){return ++ticks>=10?10001:0;}};
  r=new SgNetworkControl(finalEdge).run();check(!(r.complete&&(r.deadlineReached||r.sessionCancelled)));
  for(int bits:new int[]{0,2,3}){
   final int transport=bits;Fake f=new Fake(){public SgNetworkControl.Snapshot snapshot(Runnable guard){reads++;return new SgNetworkControl.Snapshot(token,1,0,0,true,true,true,(transport&1)!=0,(transport&2)!=0);}};
   r=new SgNetworkControl(f).run();check(r.complete&&f.connects==1);
  }
  Fake transportChanged=new Fake(){public SgNetworkControl.Snapshot snapshot(Runnable guard){reads++;return new SgNetworkControl.Snapshot(token,1,0,0,true,true,true,reads==1,reads==2);}};
  r=new SgNetworkControl(transportChanged).run();check(!r.complete&&transportChanged.connects==1&&transportChanged.closes==1);
  check(snapshot.cellular&&!snapshot.wifi);
  final int[] writes={0};
  Fake markerLate=new Fake(){public SgNetworkControl.Wire open(Object key){return new SgMarker(new SgMarker.Peer(){
   public void connect(byte[] ip,int port,int timeout){now=11000;}
   public void write(byte[] b){writes[0]++;}
   public void close(){closes++;}
  },"f".repeat(32),()->{if(now>=10000)throw new IllegalStateException();});}};
  r=new SgNetworkControl(markerLate).run();check(!r.complete&&writes[0]==0&&markerLate.closes==1);
  System.out.println(assertions+" SgNetworkControl assertions passed; no real network");
 }
}
