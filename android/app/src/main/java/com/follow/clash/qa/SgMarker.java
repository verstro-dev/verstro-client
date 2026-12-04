package com.follow.clash.qa;
/** Fixed SG peer and bounded raw marker; no runtime target, DNS, TLS or HTTP. */
public final class SgMarker implements SgNetworkControl.Wire {
 public interface Peer {void connect(byte[] ip,int port,int timeout)throws Exception;void write(byte[] bytes)throws Exception;void close()throws Exception;}
 private final Runnable guard;private final Peer peer;private final byte[] marker;private boolean used;private volatile boolean closed;
 public volatile boolean tcpReturned,writeInvoked,markerWritten;
 public SgMarker(Peer peer,String nonce,Runnable guard){if(guard==null||peer==null||nonce==null||!nonce.matches("[a-f0-9]{32}"))throw new IllegalArgumentException();this.guard=guard;this.peer=peer;marker=("VSG1:"+nonce).getBytes(java.nio.charset.StandardCharsets.US_ASCII);}
 public void connect(int timeout)throws Exception{
  synchronized(this){if(used||closed||timeout<=0||timeout>5000)throw new IllegalStateException();used=true;}
  guard.run();peer.connect(new byte[]{(byte)168,(byte)144,45,(byte)134},8443,timeout);tcpReturned=true;
  if(closed)throw new IllegalStateException();guard.run();writeInvoked=true;peer.write(marker);markerWritten=true;
 }
 public void close()throws Exception{closed=true;peer.close();}
}
