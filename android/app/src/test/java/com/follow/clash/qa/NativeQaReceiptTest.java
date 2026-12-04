package com.follow.clash.qa;
import android.content.Context;
import android.content.ContextWrapper;
import android.content.SharedPreferences;
import java.util.*;
import org.json.JSONObject;

public final class NativeQaReceiptTest {
 static int checks;
 static void check(boolean x){checks++;if(!x)throw new AssertionError("check "+checks);}
 interface Action{void run()throws Exception;}
 static void denied(Action action)throws Exception{try{action.run();throw new AssertionError("expected refusal");}catch(IllegalStateException expected){checks++;}}
 static class Prefs implements SharedPreferences {
  Map<String,Object> data=new HashMap<>();boolean fail;
  public Map<String,?> getAll(){return data;}public String getString(String k,String d){return (String)data.getOrDefault(k,d);}
  public Set<String> getStringSet(String k,Set<String>d){return d;}public int getInt(String k,int d){return d;}public long getLong(String k,long d){return d;}public float getFloat(String k,float d){return d;}public boolean getBoolean(String k,boolean d){return (Boolean)data.getOrDefault(k,d);}public boolean contains(String k){return data.containsKey(k);}public void registerOnSharedPreferenceChangeListener(OnSharedPreferenceChangeListener x){}public void unregisterOnSharedPreferenceChangeListener(OnSharedPreferenceChangeListener x){}
  public Editor edit(){return new Editor(){Map<String,Object> next=new HashMap<>();public Editor putString(String k,String v){next.put(k,v);return this;}public Editor putBoolean(String k,boolean v){next.put(k,v);return this;}public Editor putStringSet(String k,Set<String>v){return this;}public Editor putInt(String k,int v){return this;}public Editor putLong(String k,long v){return this;}public Editor putFloat(String k,float v){return this;}public Editor remove(String k){return this;}public Editor clear(){return this;}public void apply(){commit();}public boolean commit(){data.putAll(next);return !fail;}};}
 }
 static class Fake extends ContextWrapper {
  final Prefs prefs=new Prefs();Fake(){super(null);}public SharedPreferences getSharedPreferences(String name,int mode){check(name.equals("verstro-network-control-26924"));return prefs;}
 }
 static Fake fresh()throws Exception{java.lang.reflect.Field f=NativeQaReceipt.class.getDeclaredField("writeFailed");f.setAccessible(true);f.setBoolean(null,false);return new Fake();}
 static String nonce="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
 static String payload(){return "{\"schema\":\"verstro.app-network-control/v3\",\"nonce\":\""+nonce+"\",\"complete\":false}";}
 public static void main(String[] args)throws Exception{
  Fake a=fresh();check(NativeQaReceipt.claim(a,nonce));check(!NativeQaReceipt.claim(a,nonce));NativeQaReceipt.publish(a,nonce,payload());NativeQaReceipt.destroyed(a,nonce);JSONObject result=new JSONObject(new String(NativeQaReceipt.take(a,nonce),java.nio.charset.StandardCharsets.UTF_8));check(result.getBoolean("onDestroyObserved"));check(result.getInt("versionCode")==26924);check(result.getString("targetClass").equals("original_cp_public_https")&&result.getInt("targetPort")==443);denied(()->NativeQaReceipt.take(a,nonce));
  Fake b=fresh();check(NativeQaReceipt.claim(b,nonce));NativeQaReceipt.publish(b,nonce,payload());denied(()->NativeQaReceipt.take(b,"b".repeat(32)));check(!new JSONObject(new String(NativeQaReceipt.take(b,nonce))).getBoolean("onDestroyObserved"));
  Fake c=fresh();check(NativeQaReceipt.claim(c,nonce));c.prefs.fail=true;NativeQaReceipt.publish(c,nonce,payload());denied(()->NativeQaReceipt.take(c,nonce));
  Fake d=fresh();check(NativeQaReceipt.claim(d,nonce));NativeQaReceipt.publish(d,nonce,payload());d.prefs.fail=true;NativeQaReceipt.destroyed(d,nonce);denied(()->NativeQaReceipt.take(d,nonce));
  Fake e=fresh();e.prefs.fail=true;check(!NativeQaReceipt.claim(e,nonce));
  Fake f=fresh();check(NativeQaReceipt.claim(f,nonce));NativeQaReceipt.publish(f,nonce,"x".repeat(4097));denied(()->NativeQaReceipt.take(f,nonce));
  Fake h=fresh();check(NativeQaReceipt.claim(h,nonce));denied(()->NativeQaReceipt.take(h,nonce));NativeQaReceipt.publish(h,nonce,payload());denied(()->NativeQaReceipt.take(h,nonce));
  System.out.println(checks+" receipt-store assertions passed; host SharedPreferences stub, no Android runtime");
 }
}
