package com.follow.clash.qa;
import java.io.*;
public final class SgMarkerTest {
 static int checks;static void ok(boolean b){checks++;if(!b)throw new AssertionError();}
 static class Peer implements SgMarker.Peer {
  int connects,closes,writes; boolean failConnect,failWrite;byte[] sent;
  public void connect(byte[] ip,int port,int timeout)throws Exception{connects++;ok(java.util.Arrays.equals(ip,new byte[]{(byte)168,(byte)144,45,(byte)134}));ok(port==8443&&timeout<=5000);if(failConnect)throw new IOException();}
  public void write(byte[] b)throws Exception{writes++;if(failWrite)throw new IOException();sent=b;}
  public void close(){closes++;}
 }
 public static void main(String[] args)throws Exception{
  Peer p=new Peer();SgMarker w=new SgMarker(p,"a".repeat(32),()->{});w.connect(5000);w.close();ok(p.connects==1&&p.writes==1&&p.sent.length==37&&w.tcpReturned&&w.markerWritten);try{w.connect(5000);throw new AssertionError();}catch(IllegalStateException expected){}ok(p.connects==1);
  p=new Peer();p.failConnect=true;w=new SgMarker(p,"b".repeat(32),()->{});try{w.connect(1000);}catch(IOException expected){}ok(p.writes==0&&!w.tcpReturned&&!w.markerWritten);
  p=new Peer();p.failWrite=true;w=new SgMarker(p,"c".repeat(32),()->{});try{w.connect(5000);}catch(IOException expected){}ok(w.tcpReturned&&!w.markerWritten&&w.writeInvoked);
  for(String n:new String[]{"", "Z".repeat(32)}){try{new SgMarker(new Peer(),n,()->{});throw new AssertionError();}catch(IllegalArgumentException expected){checks++;}}
  p=new Peer();w=new SgMarker(p,"d".repeat(32),()->{});w.close();try{w.connect(5000);throw new AssertionError();}catch(IllegalStateException expected){}ok(p.connects==0);
  p=new Peer();Peer expired=p;w=new SgMarker(p,"e".repeat(32),()->{if(expired.connects>0)throw new IllegalStateException();});try{w.connect(5000);throw new AssertionError();}catch(IllegalStateException expected){}ok(p.writes==0);
  System.out.println("SgMarker assertions="+checks);
 }
}
