package com.follow.clash.qa;

/** QA-only single bound socket. Allows one 37-byte marker through a fixed SG wire. No DNS, TLS, retry or process binding. */
public final class SgNetworkControl {
 public interface Wire { void connect(int timeoutMs) throws Exception; void close() throws Exception; }
 public interface Platform { long nowMs(); Snapshot snapshot(Runnable guard) throws Exception; Wire open(Object network) throws Exception; }
 public interface Networks { Object active(); Object[] all(); Capabilities capabilities(Object network); }
 public static final class Capabilities {
  final boolean vpn,notVpn,internet,validated,cellular,wifi;
  public Capabilities(boolean vpn,boolean notVpn,boolean internet,boolean validated,boolean cellular,boolean wifi){this.vpn=vpn;this.notVpn=notVpn;this.internet=internet;this.validated=validated;this.cellular=cellular;this.wifi=wifi;}
 }
 public static Snapshot observe(Networks source,Runnable guard){
  guard.run();Object active=source.active();guard.run();
  guard.run();Object[] all=source.all();guard.run();
  if(all==null||all.length>64)throw new IllegalStateException();
  int vpn=0,unknown=0;boolean includes=false;
  for(Object network:all){
   if(network==null){unknown++;continue;}
   if(network.equals(active))includes=true;
   guard.run();Capabilities cap=source.capabilities(network);guard.run();
   if(cap==null)unknown++;else if(cap.vpn)vpn++;
  }
  guard.run();Capabilities cap=active==null?null:source.capabilities(active);guard.run();
  return new Snapshot(active,all.length,vpn,unknown,includes&&cap!=null&&!cap.vpn&&cap.notVpn,cap!=null&&cap.internet,cap!=null&&cap.validated,cap!=null&&cap.cellular,cap!=null&&cap.wifi);
 }
 public static final class Snapshot {
  final Object active; final int visible,vpn,unknown; final boolean nonVpn,internet,validated,cellular,wifi;
  public Snapshot(Object active,int visible,int vpn,int unknown,boolean nonVpn,boolean internet,boolean validated,boolean cellular,boolean wifi){this.active=active;this.visible=visible;this.vpn=vpn;this.unknown=unknown;this.nonVpn=nonVpn;this.internet=internet;this.validated=validated;this.cellular=cellular;this.wifi=wifi;}
  boolean eligible(){return active!=null&&visible>0&&visible<=64&&vpn==0&&unknown==0&&nonVpn&&internet&&validated;}
 }
 public static final class Result {
  public boolean complete,connected; public int attempts; public String error="unknown";
  public boolean connectInvoked,operationElapsedCapped,sessionCancelled,deadlineReached,closeFailure;
  public Boolean operationReturned;public Long operationElapsedMs;public String failureBucket="none";
  Snapshot before,after; boolean closed;String phase="before_snapshot";
  private String snapshotJson(Snapshot value){return value==null?"null":"{\"visible\":"+value.visible+",\"vpn\":"+value.vpn+",\"unknown\":"+value.unknown+",\"activeNonVpn\":"+value.nonVpn+",\"internet\":"+value.internet+",\"validated\":"+value.validated+",\"activeCellular\":"+value.cellular+",\"activeWifi\":"+value.wifi+",\"eligible\":"+value.eligible()+"}";}
  public String json(String nonce) {
   if(!nonce.matches("[a-f0-9]{32}"))throw new IllegalArgumentException();
   return "{\"schema\":\"verstro.sg-flow-result/v1\",\"nonce\":\""+nonce+"\",\"complete\":"+complete+",\"connected\":"+connected+",\"attempts\":"+attempts+",\"attemptsUpperBound\":"+attempts+",\"socketClosed\":"+closed+",\"error\":\""+error+"\",\"phase\":\""+phase+"\",\"before\":"+snapshotJson(before)+",\"after\":"+snapshotJson(after)+",\"connectInvoked\":"+connectInvoked+",\"operationReturned\":"+operationReturned+",\"operationElapsedMs\":"+operationElapsedMs+",\"operationElapsedCapped\":"+operationElapsedCapped+",\"failureBucket\":\""+failureBucket+"\",\"sessionCancelled\":"+sessionCancelled+",\"deadlineReached\":"+deadlineReached+",\"closeFailure\":"+closeFailure+",\"scope\":\"app_visible_sg_marker_socket_only\",\"dns\":0,\"tls\":0,\"gets\":0,\"bodyBytes\":null,\"bodyBytesUpperBound\":37,\"mihomoProven\":false,\"protectProven\":false,\"capacityProven\":false}";
  }
 }
 private final Platform platform; private boolean used,cancelled,closeFailed; private Wire owned; private long deadline;
 public SgNetworkControl(Platform platform){this.platform=platform;}
 public synchronized void cancel(){cancelled=true;closeOwned();}
 private synchronized void closeOwned(){if(owned!=null){Wire wire=owned;owned=null;try{wire.close();}catch(Exception ignored){closeFailed=true;}}}
 private static final class SessionFailure extends IllegalStateException {final String code;SessionFailure(String code){this.code=code;}}
 private synchronized void guard(){if(cancelled)throw new SessionFailure("session_cancelled");if(platform.nowMs()>=deadline)throw new SessionFailure("session_deadline");}
 void checkBudget(){guard();}
 private static String bucket(Exception error){
  if(error instanceof SessionFailure)return ((SessionFailure)error).code;
  if(error instanceof java.net.SocketTimeoutException)return "socket_timeout";
  if(error instanceof java.net.ConnectException)return "connect_exception";
  if(error instanceof java.net.NoRouteToHostException)return "no_route";
  if(error instanceof java.net.SocketException)return "socket_exception";
  if(error instanceof SecurityException)return "security";
  return "other_exception";
 }
 public Result run(){
  Result result=new Result();boolean verified=false;
  synchronized(this){if(used||cancelled){result.error="consumed_or_cancelled";result.sessionCancelled=cancelled;result.deadlineReached=deadline>0&&platform.nowMs()>=deadline;return result;}used=true;deadline=platform.nowMs()+10000;}
  try {
   Snapshot before=platform.snapshot(this::guard);result.before=before;
   if(!before.eligible()){result.error="app_network_not_eligible";return result;}
   guard();result.phase="open_socket";Wire wire=platform.open(before.active);
   synchronized(this){owned=wire;}
   guard();int timeout=(int)Math.min(5000,deadline-platform.nowMs());
   if(timeout<=0)throw new SessionFailure("session_deadline");
   result.phase="connect_and_marker";result.attempts=1;result.connectInvoked=true;result.operationReturned=false;
   long connectStart=platform.nowMs();
   try{wire.connect(timeout);result.operationReturned=true;}
   finally{long elapsed=platform.nowMs()-connectStart;result.operationElapsedCapped=elapsed>600000;result.operationElapsedMs=elapsed<0?null:Math.min(600000,elapsed);}
   guard();result.phase="close_socket";closeOwned();
   if(closeFailed){result.error="socket_close_unknown";return result;}
   result.phase="after_snapshot";Snapshot after=platform.snapshot(this::guard);result.after=after;guard();
   if(!after.eligible()||(!before.active.equals(after.active)||before.cellular!=after.cellular||before.wifi!=after.wifi)){result.error="app_network_changed";return result;}
   verified=true;
  } catch(Exception failure){result.complete=false;result.connected=false;result.failureBucket=bucket(failure);result.error="operation_failed_or_unknown";}
  finally {synchronized(this){
   closeOwned();result.closed=!closeFailed;result.closeFailure=closeFailed;
   result.sessionCancelled=cancelled;result.deadlineReached=platform.nowMs()>=deadline;
   if(verified){
    if(!cancelled&&!result.deadlineReached&&!closeFailed){result.complete=true;result.connected=true;result.phase="terminal";result.error="none";}
    else{result.complete=false;result.connected=false;result.error="operation_failed_or_unknown";result.failureBucket=cancelled?"session_cancelled":result.deadlineReached?"session_deadline":"none";}
   }
   if(closeFailed){result.complete=false;result.connected=false;if(result.error.equals("none")||result.error.equals("unknown"))result.error="socket_close_unknown";}
  }}
  return result;
 }
}
