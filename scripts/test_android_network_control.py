#!/usr/bin/env python3
"""Host JVM checks using fake network APIs only; never adb or Android runtime."""
from pathlib import Path
import os,shutil,subprocess,tempfile
root=Path(__file__).resolve().parents[1]
java_bin=Path(os.environ.get('JAVA_HOME','/Library/Java/JavaVirtualMachines/jdk-17.jdk/Contents/Home'))/'bin'
source=root/'android/app/src/main/java/com/follow/clash/qa/NetworkControl.java'
test=root/'android/app/src/test/java/com/follow/clash/qa/NetworkControlTest.java'
with tempfile.TemporaryDirectory(prefix='verstro-network-control-') as output:
 subprocess.run([str(java_bin/'javac'),'-d',output,str(source),str(source.parent/'QaTarget.java'),str(test)],check=True)
 subprocess.run([str(java_bin/'java'),'-cp',output,'com.follow.clash.qa.NetworkControlTest'],check=True)
