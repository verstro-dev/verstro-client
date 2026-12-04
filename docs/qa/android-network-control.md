# 私有Android单socket网络对照

只供原独立测试包com.verstro.app.dev／UID10404。默认构建的VERSTRO_NETWORK_QA=false且manifest Activity disabled；仅Gradle属性verstroNetworkQa=true显式启用。Activity由系统要求调用者持有DUMP权限，再核固定包名／UID／action和32hex nonce。无普通UI启动入口、无Flutter/MainActivity、无后台定时采集。Activity和单nonce只读Provider均默认disabled且DUMP保护；Provider另核caller UID2000，固定URI/read-only模式，所有写入和call拒绝。Application只初始化GlobalState。

进入后先同步持久消费版本26924的私有一次标记，失败／已用不访问网络API；不清除标记、登录或数据。首次只读该App可见的active/all Networks及Capabilities，每快照至多64条／67次CM方法调用，前后最多134次。逐方法调用前后共用10秒session guard；在途Binder不能保证即时中断，回返后不再继续，unknown不冒已停止所有线程。所有Network对象只内存比较；不导出ID、UID、IP、SSID、接口、DNS、连接或原Capabilities。计数与固定布尔仅存本版本私有SharedPreferences本次摘要及nonce；Native Activity终态后自行finish，在super.onDestroy通过后记录onDestroyObserved。这个标记是原生销毁回调到达证明，非全系统窗口/线程终止证明。Provider仅原shell按本nonce读取一次<=8KiB的固定JSON，先持久消费读取资格；无全屏UI读取、焦点清单或全局BACK，不读账号／配置／日志。写入失败或未到销毁回调保持unknown。

门要求active在可见集合、无可见VPN／未知Capabilities，active的NOT_VPN/INTERNET/VALIDATED为true且本次activeCellular=true/activeWifi=false；仅App可见范围，非全系统VPN空。active Network.socketFactory创建唯一绑定socket，byte literal192.0.2.1:443，connect超时min(5000ms,session剩余)，不开任何stream、无域名解析／TLS／HTTP／正文／retry。立即关闭后再读第二快照，active内存身份和资格须同。关闭失败或生命周期取消保持unknown，10秒Activity watchdog仅关闭owned socket；不改VPN、线路、设置、进程绑定或Go/JNI/protect ABI。

Result内attempts是本API connect调用次数，非服务端接收证明；无完整回执用保守上界，不能冒0。成功只证明这一个App UID绑定socket当次连接，不能回填Mihomo/protect、历史timeout、实际出口或容量。

本地检查：`python3 scripts/test_android_network_control.py`，JDK17编译fake Platform／Wire／Networks测试，不接触设备或真实网络。52个定向断言含慢前置剩余超时、逐次CM取消、关闭失败、身份漂移、deadline、重复run及隐私。固定5000和移除guard负控副本均失败；`python3 scripts/test_android_qa_receipt.py`用host SharedPreferences签名stub及本地JSON库做44项摘要store断言，覆盖重复消费／重复读取／pending后不补读、cache虽改变但commit失败仍拒绝。stub不模拟Android权限或生命周期；这些是纯主机验证，不冒Android生命周期／持久consume真实接缝已验。

实际部署须先固定APK／同测试签名／保留数据、独审及一次明确新授权；本源码提交不代表已安装或发起连接。普通App与Mac TUN、节点配置、权益、资金、业务来源和销售新免费开关均不变，不push。

26921取证v2：记录connectInvoked、connectReturned（guard之前）、相对单调connectElapsedMs（最多600000并标capped）；固定Java异常bucket，不读原异常文本/动态类名。独立sessionCancelled/deadlineReached和closeFailure，关闭失败不覆盖首错；watchdog未知为null。26920原generic不能回填为某类型或未曾连接。新预算文件不清除/复用旧版本，目标/连接次数/timeout/网络门/ABI均不变。

独审取证一致性边界：最终success与取消/截止标记在同一锁/最终化时点冻结，完成后不再重读状态覆盖历史；elapsedCapped仅可与600000同时出现。两项均先负控RED再修补GREEN，不改变连接策略。

26922仅固定SG独立控制：QaTarget编译唯一original_sg/168.144.45.134:8443/fresh bytes；Socket与Envelope v3目标标记同源，无Intent目标选择。26921消费及数据保留；引擎/CM门/1次/剩余timeout/10秒/ABI不变。成功仅增加SG当次正样本，失败/拒绝即结束，不继续US或其它节点；跨批环境未知，不能反推US根因。

26923唯一CP公网443正控制：QaTarget固定original_cp_public_https/192.0.2.1:443，非通用目标；管理SSH/面板API/SQL仍0，但新增生产CP公网TCP一次必须明确新批，不能写CP访问0。只检验该App到此443当次L4；阴性后停止端点轮换，不跟节点/其它公开站点或切网；不认证CP/TLS/HTTP、无API调用。旧26922消费保留，其他引擎/门/次数/超时/ABI不变。

26924同CP443移动数据控制：Native schema v3/Envelope v4及新预算文件，旧26923消费/原数据保留。仅从已读取的active Capabilities对象hasTransport(CELLULAR/WIFI)取两固定布尔，不增加CM调用，不取SSID/网络ID/运营商/接口/其它transport或连接详情。前后资格同时要求cellular真、wifi假；WiFi/非cell/两者真/未知均不建socket，同Network但后置标记变动也不成功。此为App可见两位，非全部transport集合、物理路径或旧批次网络身份。同一CP目标，不追加端点；只有本人新批准且先手动暂切移动数据、确认可恢复原WiFi后才可另行一次实测。主机摘要/提案要求cellular_switch_confirmed/restore_possible_confirmed/original_wifi_on=true并记录original_mobile_data_on原值，未确认0ADB；原生L4成功也只单列native_connect_proven，主机整体unknown/physical_restore_pending且physical_restore_confirmed=false；测试结束请本人恢复原WiFi/移动数据设置并确认，另存同提案/原值确认，代理不自动切换或覆盖旧终态。阴性后结束跨网连接试验，不接其它目标/重试。普通构建默认关闭、DUMP/UID/单nonce/单次Provider门及Go/JNI/protect ABI保持。
