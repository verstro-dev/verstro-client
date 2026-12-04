package com.follow.clash.qa;

import android.app.Activity;
import android.content.Context;
import android.net.ConnectivityManager;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.Process;
import android.os.SystemClock;
import android.widget.TextView;
import com.follow.clash.BuildConfig;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.util.concurrent.atomic.AtomicBoolean;

/** Explicit dev-only Activity, no Flutter engine or MainActivity startup. */
public final class SgFlowActivity extends Activity {
 private final Handler handler=new Handler(Looper.getMainLooper());
 private final AtomicBoolean terminal=new AtomicBoolean();
 private volatile SgMarker marker;private SgNetworkControl control;private TextView view;private String nonce;
 @Override public void onCreate(Bundle state){
  super.onCreate(state);
  if(!BuildConfig.VERSTRO_NETWORK_QA||!getPackageName().equals("com.verstro.app.dev")||Process.myUid()!=10404||state!=null){finish();return;}
  nonce=getIntent().getStringExtra("nonce");
  if(!"com.verstro.app.dev.action.QA_SG_FLOW".equals(getIntent().getAction())||nonce==null||!nonce.matches("[a-f0-9]{32}")){finish();return;}
  view=new TextView(this);view.setTextSize(12);setContentView(view);
  if(!SgFlowReceipt.claim(this,nonce)){finish();return;}
  control=new SgNetworkControl(new AndroidPlatform(this));
  view.setText("verstro.sg-flow-result/v1:pending");
  handler.postDelayed(()->{control.cancel();show("{\"schema\":\"verstro.sg-flow-result/v1\",\"nonce\":\""+nonce+"\",\"complete\":false,\"attempts\":null,\"attemptsUpperBound\":1,\"connectInvoked\":null,\"operationReturned\":null,\"operationElapsedMs\":null,\"operationElapsedCapped\":null,\"failureBucket\":null,\"sessionCancelled\":null,\"deadlineReached\":null,\"closeFailure\":null,\"error\":\"watchdog_unknown\"}");},10000);
  new Thread(()->{SgNetworkControl.Result result=control.run();handler.post(()->show(result.json(nonce)));},"verstro-network-qa").start();
 }
 private void show(String json){if(terminal.compareAndSet(false,true)){try{
  org.json.JSONObject value=new org.json.JSONObject(json);SgMarker m="watchdog_unknown".equals(value.optString("error"))?null:marker;
  value.put("tcpConnectReturned",m==null?org.json.JSONObject.NULL:m.tcpReturned);
  value.put("markerWriteInvoked",m==null?org.json.JSONObject.NULL:m.writeInvoked);
  value.put("markerWritten",m==null?org.json.JSONObject.NULL:m.markerWritten);
  value.put("bodyBytes",m!=null&&m.markerWritten?37:org.json.JSONObject.NULL);
  value.put("bodyBytesUpperBound",37);json=value.toString();
 }catch(Exception failure){json="";}SgFlowReceipt.publish(this,nonce,json);handler.removeCallbacksAndMessages(null);finish();}}
 @Override public void onStop(){if(control!=null)control.cancel();super.onStop();}
 @Override public void onDestroy(){handler.removeCallbacksAndMessages(null);if(control!=null)control.cancel();super.onDestroy();if(nonce!=null&&control!=null)SgFlowReceipt.destroyed(this,nonce);}
 private final class AndroidPlatform implements SgNetworkControl.Platform {
  private final ConnectivityManager manager;
  AndroidPlatform(Context context){manager=(ConnectivityManager)context.getSystemService(Context.CONNECTIVITY_SERVICE);}
  public long nowMs(){return SystemClock.elapsedRealtime();}
  @SuppressWarnings("deprecation") public SgNetworkControl.Snapshot snapshot(Runnable guard){
   if(manager==null)throw new IllegalStateException();
   return SgNetworkControl.observe(new SgNetworkControl.Networks(){
    public Object active(){return manager.getActiveNetwork();}
    public Object[] all(){return manager.getAllNetworks();}
    public SgNetworkControl.Capabilities capabilities(Object key){
     NetworkCapabilities cap=manager.getNetworkCapabilities((Network)key);
     return cap==null?null:new SgNetworkControl.Capabilities(cap.hasTransport(NetworkCapabilities.TRANSPORT_VPN),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED),cap.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR),cap.hasTransport(NetworkCapabilities.TRANSPORT_WIFI));
    }
   },guard);
  }
  public SgNetworkControl.Wire open(Object key)throws Exception {
   Socket socket=((Network)key).getSocketFactory().createSocket();
   marker=new SgMarker(new SgMarker.Peer(){
    public void connect(byte[] ip,int port,int timeout)throws Exception{socket.connect(new InetSocketAddress(InetAddress.getByAddress(ip),port),timeout);}
    public void write(byte[] bytes)throws Exception{socket.getOutputStream().write(bytes);}
    public void close()throws Exception{socket.close();}
   },nonce,control::checkBudget);
   return marker;
  }
 }
}
