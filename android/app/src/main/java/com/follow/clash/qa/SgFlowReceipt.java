package com.follow.clash.qa;
import android.content.Context;
import android.content.SharedPreferences;
import org.json.JSONObject;

/** Only fixed request summaries, never network identifiers or account data. */
final class SgFlowReceipt {
 private static boolean writeFailed;
 private static SharedPreferences store(Context context){return context.getSharedPreferences("verstro-sg-flow-candidate-v1",Context.MODE_PRIVATE);}
 static synchronized boolean claim(Context context,String nonce){
  SharedPreferences s=store(context);
  return !s.getBoolean("consumed",false)&&s.edit().putBoolean("consumed",true).putString("nonce",nonce).putBoolean("destroyed",false).putBoolean("read",false).putString("payload","").commit();
 }
 static synchronized void publish(Context context,String nonce,String payload){
  SharedPreferences s=store(context);
  if(!nonce.equals(s.getString("nonce",""))||payload.length()>4096){writeFailed=true;return;}
  if(!s.edit().putString("payload",payload).commit())writeFailed=true;
 }
 static synchronized void destroyed(Context context,String nonce){
  SharedPreferences s=store(context);
  if(nonce.equals(s.getString("nonce",""))&&!s.edit().putBoolean("destroyed",true).commit())writeFailed=true;
 }
 static synchronized byte[] take(Context context,String nonce)throws Exception{
  SharedPreferences s=store(context);
  if(writeFailed||!s.getBoolean("consumed",false)||!nonce.matches("[a-f0-9]{32}")||!nonce.equals(s.getString("nonce",""))||s.getBoolean("read",false)||!s.edit().putBoolean("read",true).commit())throw new IllegalStateException();
  String payload=s.getString("payload","");if(payload==null||payload.length()>4096||payload.isEmpty())throw new IllegalStateException();
  JSONObject result=new JSONObject(payload);
  if(!nonce.equals(result.optString("nonce"))||!"verstro.sg-flow-result/v1".equals(result.optString("schema")))throw new IllegalStateException();
  JSONObject out=new JSONObject().put("schema","verstro.sg-flow-envelope/v1").put("versionCode",com.follow.clash.BuildConfig.VERSION_CODE).put("targetClass","original_sg_reality").put("targetPort",8443).put("nonce",nonce).put("onDestroyObserved",s.getBoolean("destroyed",false)).put("result",result);
  byte[] bytes=out.toString().getBytes(java.nio.charset.StandardCharsets.UTF_8);if(bytes.length>8192)throw new IllegalStateException();return bytes;
 }
}
