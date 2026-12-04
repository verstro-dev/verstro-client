package com.follow.clash.qa;
import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.net.Uri;
import android.os.Binder;
import android.os.Bundle;
import android.os.ParcelFileDescriptor;
import android.os.Process;
import com.follow.clash.BuildConfig;
import java.io.FileNotFoundException;

/** DUMP-protected, shell-only, one nonce / one read. No socket or Activity start. */
public final class NetworkControlProvider extends ContentProvider {
 @Override public boolean onCreate(){return true;}
 private String validate(Uri uri)throws FileNotFoundException{
  if(!BuildConfig.VERSTRO_NETWORK_QA||getContext()==null||!getContext().getPackageName().equals("com.verstro.app.dev")||Process.myUid()!=10404||Binder.getCallingUid()!=2000||!"content".equals(uri.getScheme())||!"com.verstro.app.dev.networkqa".equals(uri.getAuthority())||uri.getQuery()!=null||uri.getFragment()!=null||uri.getPathSegments().size()!=2||!uri.getPathSegments().get(0).equals("receipt")||!uri.getPathSegments().get(1).matches("[a-f0-9]{32}"))throw new FileNotFoundException("receipt unavailable");
  return uri.getPathSegments().get(1);
 }
 @Override public ParcelFileDescriptor openFile(Uri uri,String mode)throws FileNotFoundException{
  String nonce=validate(uri);if(!mode.equals("r"))throw new FileNotFoundException("read only");
  try{
   byte[] payload=NativeQaReceipt.take(getContext(),nonce);ParcelFileDescriptor[] pipe=ParcelFileDescriptor.createPipe();
   new Thread(()->{try(ParcelFileDescriptor.AutoCloseOutputStream out=new ParcelFileDescriptor.AutoCloseOutputStream(pipe[1])){out.write(payload);}catch(Exception ignored){}},"verstro-qa-receipt").start();return pipe[0];
  }catch(Exception ignored){throw new FileNotFoundException("receipt unavailable");}
 }
 @Override public String getType(Uri uri){try{validate(uri);return "application/json";}catch(FileNotFoundException ignored){throw new SecurityException("receipt unavailable");}}
 @Override public Cursor query(Uri uri,String[] projection,String selection,String[] args,String sort){throw new UnsupportedOperationException();}
 @Override public Uri insert(Uri uri,ContentValues values){throw new UnsupportedOperationException();}
 @Override public int update(Uri uri,ContentValues values,String selection,String[] args){throw new UnsupportedOperationException();}
 @Override public int delete(Uri uri,String selection,String[] args){throw new UnsupportedOperationException();}
 @Override public Bundle call(String method,String arg,Bundle extras){throw new UnsupportedOperationException();}
}
