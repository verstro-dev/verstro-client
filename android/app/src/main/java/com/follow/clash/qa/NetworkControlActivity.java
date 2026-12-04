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
public final class NetworkControlActivity extends Activity {
 private final Handler handler=new Handler(Looper.getMainLooper());
 private final AtomicBoolean terminal=new AtomicBoolean();
 private NetworkControl control;private TextView view;private String nonce;
 @Override public void onCreate(Bundle state){
  super.onCreate(state);
  if(!BuildConfig.VERSTRO_NETWORK_QA||!getPackageName().equals("com.verstro.app.dev")||Process.myUid()!=10404||state!=null){finish();return;}
  nonce=getIntent().getStringExtra("nonce");
  if(!"com.verstro.app.dev.action.QA_NETWORK_CONTROL".equals(getIntent().getAction())||nonce==null||!nonce.matches("[a-f0-9]{32}")){finish();return;}
  view=new TextView(this);view.setTextSize(12);setContentView(view);
  if(!NativeQaReceipt.claim(this,nonce)){finish();return;}
  control=new NetworkControl(new AndroidPlatform(this));
  view.setText("verstro.app-network-control/v3:pending");
  handler.postDelayed(()->{control.cancel();show("{\"schema\":\"verstro.app-network-control/v3\",\"nonce\":\""+nonce+"\",\"complete\":false,\"attempts\":null,\"attemptsUpperBound\":1,\"connectInvoked\":null,\"connectReturned\":null,\"connectElapsedMs\":null,\"connectElapsedCapped\":null,\"failureBucket\":null,\"sessionCancelled\":null,\"deadlineReached\":null,\"closeFailure\":null,\"error\":\"watchdog_unknown\"}");},10000);
  new Thread(()->{NetworkControl.Result result=control.run();handler.post(()->show(result.json(nonce)));},"verstro-network-qa").start();
 }
 private void show(String json){if(terminal.compareAndSet(false,true)){NativeQaReceipt.publish(this,nonce,json);handler.removeCallbacksAndMessages(null);finish();}}
 @Override public void onStop(){if(control!=null)control.cancel();super.onStop();}
 @Override public void onDestroy(){handler.removeCallbacksAndMessages(null);if(control!=null)control.cancel();super.onDestroy();if(nonce!=null&&control!=null)NativeQaReceipt.destroyed(this,nonce);}
 private static final class AndroidPlatform implements NetworkControl.Platform {
  private final ConnectivityManager manager;
  AndroidPlatform(Context context){manager=(ConnectivityManager)context.getSystemService(Context.CONNECTIVITY_SERVICE);}
  public long nowMs(){return SystemClock.elapsedRealtime();}
  @SuppressWarnings("deprecation") public NetworkControl.Snapshot snapshot(Runnable guard){
   if(manager==null)throw new IllegalStateException();
   return NetworkControl.observe(new NetworkControl.Networks(){
    public Object active(){return manager.getActiveNetwork();}
    public Object[] all(){return manager.getAllNetworks();}
    public NetworkControl.Capabilities capabilities(Object key){
     NetworkCapabilities cap=manager.getNetworkCapabilities((Network)key);
     return cap==null?null:new NetworkControl.Capabilities(cap.hasTransport(NetworkCapabilities.TRANSPORT_VPN),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET),cap.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED),cap.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR),cap.hasTransport(NetworkCapabilities.TRANSPORT_WIFI));
    }
   },guard);
  }
  public NetworkControl.Wire open(Object key)throws Exception {
   Socket socket=((Network)key).getSocketFactory().createSocket();
   return new NetworkControl.Wire(){
    public void connect(int timeoutMs)throws Exception{socket.connect(new InetSocketAddress(InetAddress.getByAddress(QaTarget.address()),QaTarget.PORT),timeoutMs);}
    public void close()throws Exception{socket.close();}
   };
  }
 }
}
