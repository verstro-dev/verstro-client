from pathlib import Path
import subprocess,tempfile
client=Path(__file__).resolve().parents[1];src=client/'android/app/src';jsonjar=next((Path.home()/'.gradle/caches/modules-2/files-2.1/org.json/json/20180813').glob('*/*.jar'))
with tempfile.TemporaryDirectory()as d:
 d=Path(d);(d/'android/content').mkdir(parents=True)
 (d/'android/content/Context.java').write_text('package android.content; public abstract class Context {public static final int MODE_PRIVATE=0; public abstract SharedPreferences getSharedPreferences(String n,int m);}')
 (d/'android/content/ContextWrapper.java').write_text('package android.content; public class ContextWrapper extends Context {public ContextWrapper(Context c){}public SharedPreferences getSharedPreferences(String n,int m){throw new AssertionError();}}')
 # Minimal host-only Android signatures; device framework is not emulated.
 (d/'android/content/SharedPreferences.java').write_text('''package android.content; import java.util.*; public interface SharedPreferences { Map<String,?>getAll();String getString(String k,String d);Set<String>getStringSet(String k,Set<String>d);int getInt(String k,int d);long getLong(String k,long d);float getFloat(String k,float d);boolean getBoolean(String k,boolean d);boolean contains(String k);Editor edit();void registerOnSharedPreferenceChangeListener(OnSharedPreferenceChangeListener x);void unregisterOnSharedPreferenceChangeListener(OnSharedPreferenceChangeListener x);interface OnSharedPreferenceChangeListener {} interface Editor {Editor putString(String k,String v);Editor putStringSet(String k,Set<String>v);Editor putInt(String k,int v);Editor putLong(String k,long v);Editor putFloat(String k,float v);Editor putBoolean(String k,boolean v);Editor remove(String k);Editor clear();boolean commit();void apply();}}''')
 files=[*d.glob('android/content/*.java'),src/'main/java/com/follow/clash/qa/NativeQaReceipt.java',src/'main/java/com/follow/clash/qa/QaTarget.java',src/'test/java/com/follow/clash/qa/NativeQaReceiptTest.java']
 subprocess.run(['/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home/bin/javac','-cp',str(jsonjar),'-d',str(d),*map(str,files)],check=True)
 subprocess.run(['/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home/bin/java','-cp',str(d)+':'+str(jsonjar),'com.follow.clash.qa.NativeQaReceiptTest'],check=True)
