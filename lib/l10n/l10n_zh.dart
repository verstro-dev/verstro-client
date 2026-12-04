// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get rule => '规则';

  @override
  String get rules => '规则';

  @override
  String get global => '全局';

  @override
  String get direct => '直连';

  @override
  String get dashboard => '仪表盘';

  @override
  String get proxies => '代理';

  @override
  String get profile => '配置';

  @override
  String get profiles => '配置';

  @override
  String get tools => '工具';

  @override
  String get logs => '日志';

  @override
  String get resources => '资源';

  @override
  String get trafficUsage => '流量统计';

  @override
  String get networkSpeed => '网络速度';

  @override
  String get outboundMode => '出站模式';

  @override
  String get serviceStatus => '服务状态';

  @override
  String get serviceRestricted => '访问受限';

  @override
  String get serviceAvailable => '可用';

  @override
  String get serviceUnavailable => '不可用';

  @override
  String get serviceFailed => '检测失败';

  @override
  String get serviceDisallowedIsp => '不允许的 ISP';

  @override
  String get serviceBlocked => '已被封禁';

  @override
  String get serviceUnsupportedRegion => '地区不支持';

  @override
  String get serviceOriginalsOnly => '仅限自制内容';

  @override
  String get serviceComingSoon => '即将上线';

  @override
  String get servicePending => '待检测';

  @override
  String get serviceManage => '管理服务';

  @override
  String get serviceCheckAll => '全部检测';

  @override
  String get upload => '上传';

  @override
  String get download => '下载';

  @override
  String get usedTraffic => '已用流量';

  @override
  String get totalTraffic => '总流量';

  @override
  String get expireTime => '到期时间';

  @override
  String get nullProfileDesc => '添加一个配置文件后即可开始使用';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get defaultText => '默认';

  @override
  String get more => '更多';

  @override
  String get other => '其他';

  @override
  String get about => '关于';

  @override
  String get en => '英语';

  @override
  String get es => '西班牙语';

  @override
  String get fr => '法语';

  @override
  String get ja => '日语';

  @override
  String get ko => '韩语';

  @override
  String get ru => '俄语';

  @override
  String get zhCN => '中文简体';

  @override
  String get theme => '主题';

  @override
  String get extend => '扩展';

  @override
  String get runtimeConfig => '运行时配置';

  @override
  String get allowLan => '局域网代理';

  @override
  String get tun => '虚拟网卡';

  @override
  String get tunDesc => '虚拟网卡仅在管理员模式生效。';

  @override
  String get minimizeOnExit => '退出时最小化';

  @override
  String get autoLaunch => '自启动';

  @override
  String get silentLaunch => '静默启动';

  @override
  String get autoRun => '自动运行';

  @override
  String get autoRunDesc => '自动运行会在打开应用时启动代理。';

  @override
  String get logcat => '日志捕获';

  @override
  String get logcatDesc => '关闭日志捕获会隐藏日志入口。';

  @override
  String get autoCheckUpdate => '自动检查更新';

  @override
  String get updateChannel => '更新渠道';

  @override
  String get updateChannelStable => '正式版';

  @override
  String get updateChannelPre => '预览版';

  @override
  String get checkCertificate => '校验 TLS 证书';

  @override
  String get checkCertificateDesc => '关闭证书校验后，订阅和备份可能遭中间人攻击。';

  @override
  String get accessControl => '访问控制';

  @override
  String get edit => '编辑';

  @override
  String get confirm => '确定';

  @override
  String get update => '更新';

  @override
  String get add => '添加';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => '二维码';

  @override
  String get qrcodeDesc => '扫描二维码获取配置文件';

  @override
  String get url => 'URL';

  @override
  String get link => '链接';

  @override
  String get file => '文件';

  @override
  String get name => '名称';

  @override
  String get profileNameNullValidationDesc => '请输入配置名称';

  @override
  String get rename => '重命名';

  @override
  String get profileUrlNullValidationDesc => '请输入配置URL';

  @override
  String get profileUrlInvalidValidationDesc => '请输入有效配置URL';

  @override
  String get autoUpdate => '自动更新';

  @override
  String get autoUpdateInterval => '自动更新间隔';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '请输入自动更新间隔时间';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc => '请输入有效间隔时间格式';

  @override
  String get themeMode => '主题模式';

  @override
  String get themeColor => '主题色彩';

  @override
  String get preview => '预览';

  @override
  String get auto => '自动';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get importFromLink => '从链接导入';

  @override
  String get sendFromPhone => '从手机发送';

  @override
  String get sendFromPhoneTip => '用手机相机扫描二维码，在打开的页面里粘贴链接。两台设备需要连在同一个网络。';

  @override
  String get sendFromPhoneNoNetwork => '这台设备没有连接局域网';

  @override
  String get sendFromPhonePermissionDenied =>
      '从手机接收链接需要「附近的设备」权限，FlClash 才能访问局域网。请在应用设置中开启。';

  @override
  String get sendFromPhonePageTitle => '把链接发送到 FlClash';

  @override
  String get sendFromPhonePageHint => '订阅链接或代理分享链接';

  @override
  String get send => '发送';

  @override
  String get sendFromPhonePageSent => '已发送，请在另一台设备上确认导入。';

  @override
  String get sendFromPhoneConfirmTitle => '导入手机发来的链接？';

  @override
  String get shareQrcodeTip => '在另一台设备上用 FlClash 扫码即可导入此配置。';

  @override
  String get qrcodeTooLongTip => '链接过长，无法生成二维码，请改用“复制链接”。';

  @override
  String get submit => '提交';

  @override
  String createProfileFromUrlTip(Object url) {
    return '是否要通过 $url 创建配置？';
  }

  @override
  String get create => '创建';

  @override
  String get pleaseUploadValidQrcode => '请上传有效的二维码';

  @override
  String get blacklistMode => '黑名单模式';

  @override
  String get whitelistMode => '白名单模式';

  @override
  String get selectAll => '全选';

  @override
  String get cancelSelectAll => '取消全选';

  @override
  String get appAccessControl => '应用访问控制';

  @override
  String get accessControlAllowDesc => '只允许选中应用进入VPN';

  @override
  String get accessControlNotAllowDesc => '选中应用将会被排除在VPN之外';

  @override
  String get accessControlDisabledDesc => '应用访问控制已关闭';

  @override
  String accessControlSelectedCount(num count) {
    return '已选 $count';
  }

  @override
  String get port => '端口';

  @override
  String get logLevel => '日志等级';

  @override
  String get show => '显示';

  @override
  String get exit => '退出';

  @override
  String get systemProxy => '系统代理';

  @override
  String get safeMode => '安全模式';

  @override
  String safeModeAppTitle(Object appName) {
    return '$appName（安全模式）';
  }

  @override
  String get project => '项目';

  @override
  String get core => '内核';

  @override
  String get tabAnimation => '选项卡动画';

  @override
  String get desc => '基于ClashMeta的多平台代理客户端，简单易用，开源无广告。';

  @override
  String get startVpn => '正在启动VPN…';

  @override
  String get stopVpn => '正在停止VPN…';

  @override
  String get localNetworkDeniedTip => '本地网络权限被拒绝：已改用 gvisor 栈，局域网无法访问。';

  @override
  String get compatible => '兼容模式';

  @override
  String get notSelectedTip => '当前代理组无法选中';

  @override
  String get changeProxyFailedTip => '切换代理失败，已恢复上一次的选择';

  @override
  String get databaseWriteFailedTip => '保存更改失败，已回滚';

  @override
  String get tip => '提示';

  @override
  String get account => '账号';

  @override
  String get backup => '备份';

  @override
  String get backupSuccess => '备份成功';

  @override
  String get noInfo => '暂无信息';

  @override
  String get pleaseBindWebDAV => '请绑定WebDAV';

  @override
  String get bind => '绑定';

  @override
  String get connectivity => '连通性：';

  @override
  String get webDAVConfiguration => 'WebDAV配置';

  @override
  String get address => '地址';

  @override
  String get addressTip => '请输入有效的WebDAV地址';

  @override
  String get password => '密码';

  @override
  String get authentication => '认证';

  @override
  String get authenticationSystemProxyDesc => '认证启用时，系统代理不生效。';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get discoverNewVersion => '发现新版本';

  @override
  String get checkUpdateError => '当前应用已经是最新版了';

  @override
  String get goDownload => '前往下载';

  @override
  String get unknown => '未知';

  @override
  String get country => '区域';

  @override
  String get search => '搜索';

  @override
  String get allowBypass => '允许应用绕过VPN';

  @override
  String get externalController => '外部控制器';

  @override
  String get externalControllerDesc => '外部控制器监听 9090 端口。';

  @override
  String get externalControllerSecret => '外部控制器密钥';

  @override
  String get ipv6Desc => '开启 IPv6 后才会接收 IPv6 流量。';

  @override
  String get app => '应用';

  @override
  String get general => '常规';

  @override
  String get startupAndBackground => '启动与后台';

  @override
  String get logsAndDiagnostics => '日志与诊断';

  @override
  String get userAgent => '用户代理';

  @override
  String get unifiedDelay => '统一延迟';

  @override
  String get tcpConcurrent => 'TCP并发';

  @override
  String get geodataLoader => 'Geo低内存模式';

  @override
  String get requests => '请求';

  @override
  String get recentRequests => '最近请求';

  @override
  String get alwaysFindProcess => '始终查找进程';

  @override
  String get init => '初始化';

  @override
  String get infiniteTime => '长期有效';

  @override
  String get connections => '连接';

  @override
  String get liveConnections => '实时连接';

  @override
  String get speed => '速度';

  @override
  String get closeActiveConnections => '关闭全部活动连接';

  @override
  String closeActiveConnectionsTip(int count) {
    return '关闭全部 $count 条活动连接？正在使用它们的应用会自行重连，进行中的下载或通话可能中断。';
  }

  @override
  String get connectionsAll => '全部';

  @override
  String get connectionsActive => '活动';

  @override
  String get connectionsFailed => '失败';

  @override
  String get connectionsDecrypted => '已解密';

  @override
  String get connectionRuleGlobal => '全局模式';

  @override
  String get connectionRuleNone => '未经规则';

  @override
  String get failureRefused => '连接被拒绝';

  @override
  String get failureUnreachable => '不可达';

  @override
  String get failureDns => 'DNS 解析失败';

  @override
  String get dnsNoSuchDomain => '域名不存在';

  @override
  String get dnsServerFailure => '上游出错';

  @override
  String get dnsRefused => '上游拒绝了查询';

  @override
  String get dnsTimedOut => '查询超时';

  @override
  String get dnsBlockedByRule => '被规则拦截';

  @override
  String get failureHandshake => '握手失败';

  @override
  String get failureOther => '其他错误';

  @override
  String get connectionClosed => '已关闭';

  @override
  String get timeline => '时间线';

  @override
  String get connectionInfo => '信息';

  @override
  String get decryption => '解密';

  @override
  String connectionRuleIndex(Object number) {
    return '第 $number 条';
  }

  @override
  String get handshake => '握手';

  @override
  String get now => '现在';

  @override
  String get mitmCertificateRefused => '客户端拒绝了证书';

  @override
  String get connectionEndLocal => '本地关闭';

  @override
  String get connectionEndRemote => '对端关闭';

  @override
  String get connectionEndFinished => '已结束';

  @override
  String get connectionEndReset => '被重置';

  @override
  String get connectionEndCore => '被核心关闭';

  @override
  String get fakeIpMapping => 'fake-ip 映射';

  @override
  String get dnsFromHosts => '来自 hosts';

  @override
  String get condition => '条件';

  @override
  String get addCondition => '添加条件';

  @override
  String get conditionField => '字段';

  @override
  String get conditionContains => '包含';

  @override
  String get conditionEquals => '等于';

  @override
  String get conditionTip =>
      '同一字段的条件满足其一即可，不同字段的都要满足。搜索框里也能这样写：host:github.com -app:slack';

  @override
  String get conditionNotContains => '不包含';

  @override
  String get conditionNotEquals => '不等于';

  @override
  String get editCondition => '编辑条件';

  @override
  String conditionValuesIn(String field) {
    return '当前连接里的$field';
  }

  @override
  String conditionShows(String count) {
    return '将筛出 $count 条连接';
  }

  @override
  String get conditionRows => '同一行满足其一，各行都要满足';

  @override
  String get clearAll => '清除全部';

  @override
  String get conditionOr => '或';

  @override
  String get selectConnection => '选择一条连接';

  @override
  String get selectConnectionHint => '这里会显示它的时间线、HTTP 请求和连接信息';

  @override
  String get selectDnsQuery => '选择一次查询';

  @override
  String get selectDnsQueryHint => '这里会显示它的应答、上游，以及相关的连接';

  @override
  String get relatedConnections => '相关的连接';

  @override
  String get upstream => '上游';

  @override
  String get dnsQueryFields => '查询';

  @override
  String dnsQueryAskedBy(String initiator) {
    return '$initiator发起';
  }

  @override
  String get dnsConditionTip => '同一字段的条件满足其一即可，不同字段的都要满足。';

  @override
  String dnsConditionValuesIn(String field) {
    return '当前查询里的$field';
  }

  @override
  String dnsConditionShows(String count) {
    return '将筛出 $count 次查询';
  }

  @override
  String get connectionPath => '链路';

  @override
  String get processPath => '进程路径';

  @override
  String get proxyNode => '节点';

  @override
  String get closingTime => '关闭时间';

  @override
  String processUid(int uid) {
    return 'UID $uid';
  }

  @override
  String get onlyThisApp => '只看此应用';

  @override
  String get onlyThisDomain => '只看此域名';

  @override
  String get hideThisHost => '隐藏此主机';

  @override
  String get copySummary => '复制摘要';

  @override
  String get copyDomain => '复制域名';

  @override
  String get copyAnswers => '复制应答';

  @override
  String get viewHttp => '查看 HTTP';

  @override
  String get inbound => '入站';

  @override
  String get intranetIP => '内网 IP';

  @override
  String get view => '查看';

  @override
  String get cut => '剪切';

  @override
  String get copy => '复制';

  @override
  String get clipboardWriteFailed => '无法复制到剪贴板，所选内容可能过大';

  @override
  String get paste => '粘贴';

  @override
  String get testUrl => '测速链接';

  @override
  String get delayTestTimeout => '延迟测试超时';

  @override
  String get sync => '同步';

  @override
  String get exclude => '从最近任务中隐藏';

  @override
  String get compact => '紧凑';

  @override
  String get tab => '标签页';

  @override
  String get list => '列表';

  @override
  String get delay => '延迟';

  @override
  String get style => '风格';

  @override
  String get size => '尺寸';

  @override
  String get sort => '排序';

  @override
  String get columns => '列数';

  @override
  String get proxyGroup => '策略组';

  @override
  String get go => '前往';

  @override
  String get externalLink => '外部链接';

  @override
  String get otherContributors => '其他贡献者';

  @override
  String get appIconDesign => '应用图标设计';

  @override
  String get autoCloseConnections => '自动关闭连接';

  @override
  String get onlyStatisticsProxy => '仅统计代理流量';

  @override
  String get showNotificationStopAction => '通知栏显示停止按钮';

  @override
  String get pureBlackMode => '纯黑模式';

  @override
  String get sidebar => '侧边栏';

  @override
  String get backgroundBlur => '背景模糊';

  @override
  String get liquidGlass => '液态玻璃';

  @override
  String get keepAliveIntervalDesc => 'TCP保持活动间隔';

  @override
  String get entries => '个条目';

  @override
  String get local => '本地';

  @override
  String get remote => '远程';

  @override
  String get mode => '模式';

  @override
  String get time => '时间';

  @override
  String get source => '来源';

  @override
  String get action => '操作';

  @override
  String get intelligentSelected => '智能选择';

  @override
  String get clipboardImport => '剪贴板导入';

  @override
  String get clipboardNoPackageNames => '剪贴板中没有有效的包名';

  @override
  String get clipboardExport => '导出剪贴板';

  @override
  String get layout => '布局';

  @override
  String get tight => '紧凑';

  @override
  String get standard => '标准';

  @override
  String get ultra => '极致';

  @override
  String get loose => '宽松';

  @override
  String get profilesSort => '配置排序';

  @override
  String get start => '启动';

  @override
  String get runTime => '运行时长';

  @override
  String get stop => '暂停';

  @override
  String get key => '键';

  @override
  String get value => '值';

  @override
  String get options => '选项';

  @override
  String get enabled => '已开启';

  @override
  String get disabled => '已关闭';

  @override
  String get loopback => 'UWP 回环解锁';

  @override
  String get providers => '外部资源';

  @override
  String get proxyProviders => '代理集';

  @override
  String get ruleProviders => '规则集';

  @override
  String get providerUrlTip => '仅支持远程资源';

  @override
  String get ruleSetEmptyTip => '规则集中没有可用的条目';

  @override
  String get ruleSetMixedTip => '规则集同时包含域名和 IP 段，无法判断类型';

  @override
  String get ruleSetInvalidTip => '无法读取该 mrs 文件';

  @override
  String get subscriptionInfo => '订阅信息';

  @override
  String get server => '服务器';

  @override
  String get ntpInterval => '同步间隔（分钟）';

  @override
  String get dialerProxy => '拨号代理';

  @override
  String get writeToSystem => '写入系统';

  @override
  String get writeToSystemDesc => '写入系统在 Android 上不生效。';

  @override
  String get sniffer => '域名嗅探';

  @override
  String get overrideDestination => '覆盖目标地址';

  @override
  String get forceDnsMapping => '强制DNS映射';

  @override
  String get parsePureIp => '解析纯IP';

  @override
  String get forceDomain => '强制嗅探域名';

  @override
  String get forceDomainDesc => '强制嗅探域名中的域名同样会被嗅探，其余已有域名的连接不嗅探。';

  @override
  String get skipDomain => '跳过域名';

  @override
  String get skipSrcAddress => '跳过来源地址';

  @override
  String get skipDstAddress => '跳过目标地址';

  @override
  String get sniffProtocols => '协议';

  @override
  String get ports => '端口';

  @override
  String get overrideEntries => '覆写项';

  @override
  String get addOverrideEntry => '添加覆写项';

  @override
  String get dnsOverrideDesc => '添加的项覆写 URL 和文件配置的 DNS。';

  @override
  String get settingEntries => '设置项';

  @override
  String get addSettingEntry => '添加设置项';

  @override
  String get profileSettingsDesc => '仅作用于当前配置，未添加的项使用默认值。';

  @override
  String get healthCheck => '健康检查';

  @override
  String get discardChanges => '是否放弃更改？';

  @override
  String get quickEdit => '快速编辑';

  @override
  String get status => '状态';

  @override
  String get statusDesc => '关闭 DNS 后将使用系统 DNS。';

  @override
  String get respectRules => '遵守规则';

  @override
  String get respectRulesDesc => '遵守规则需配置 Proxy Server Nameserver。';

  @override
  String get dnsMode => 'DNS模式';

  @override
  String get fakeipRange => 'Fake-IP范围';

  @override
  String get fakeipFilter => 'Fake-IP过滤';

  @override
  String get useHosts => '使用Hosts';

  @override
  String get useSystemHosts => '使用系统Hosts';

  @override
  String get fallbackFilter => 'Fallback过滤';

  @override
  String get domain => '域名';

  @override
  String get listenRoutingMark => '监听路由标记';

  @override
  String get listenRoutingMarkDesc => '监听路由标记仅在 Linux 生效。';

  @override
  String get ipv6Timeout => 'IPv6超时（毫秒）';

  @override
  String get cacheAlgorithm => '缓存算法';

  @override
  String get cacheMaxSize => '缓存大小';

  @override
  String get fakeipRange6 => 'Fake-IP范围（IPv6）';

  @override
  String get fakeipFilterMode => 'Fake-IP过滤模式';

  @override
  String get fakeipTtl => 'Fake-IP TTL';

  @override
  String get reset => '重置';

  @override
  String get actionView => '显示/隐藏';

  @override
  String get actionStart => '启动/停止';

  @override
  String get actionMode => '切换模式';

  @override
  String get actionProxy => '系统代理';

  @override
  String get actionTun => '虚拟网卡';

  @override
  String get actionRuleMode => '规则模式';

  @override
  String get actionGlobalMode => '全局模式';

  @override
  String get actionDirectMode => '直连模式';

  @override
  String get actionDelayTest => '测试全部延迟';

  @override
  String get actionUpdateProfiles => '更新全部配置';

  @override
  String get disclaimer => '免责声明';

  @override
  String get disclaimerDesc => '在使用 Verstro（以下简称“本软件”）前，请仔细阅读并充分理解本声明。';

  @override
  String get disclaimerSoftwareTitle => '软件性质';

  @override
  String get disclaimerSoftwareContent => 'Verstro 是开源代理客户端，支持配置管理、规则分流与流量转发。';

  @override
  String get disclaimerNoServiceStatement =>
      '你可以使用自己的代理配置，也可以使用 Verstro 的可选订阅。';

  @override
  String get disclaimerUsageTitle => '使用说明';

  @override
  String get disclaimerUsageContent =>
      '任何人基于本软件开展的商业活动，包括付费分发、捆绑销售或作为商业服务的组成部分，均与本软件的开发者无关，开发者不为其提供背书、支持或担保。\n\n你须自行遵守所在国家或地区的法律法规，因违法使用本软件产生的后果由你自行承担。';

  @override
  String get disclaimerResponsibilityTitle => '用户责任';

  @override
  String get disclaimerResponsibilityContent =>
      '你应自行确认使用本软件在你所在国家或地区是合法的，并对使用本软件的全部行为及其后果独立承担法律责任。\n\n你导入的订阅、节点与配置由你自行选择和判断，其来源是否合法、内容是否安全、服务是否稳定，均由你与相关提供者自行负责。';

  @override
  String get disclaimerThirdPartyTitle => '第三方内容';

  @override
  String get disclaimerThirdPartyContent =>
      '订阅链接、配置文件、规则集、脚本、外部资源及外部链接均由第三方提供，开发者无法也不会对其合法性、准确性、安全性和可用性进行审查或担保。\n\n因使用第三方内容导致的数据泄露、财产损失、账号封禁或其他任何损失，由你与第三方自行解决，开发者不承担任何责任。';

  @override
  String get disclaimerWarrantyTitle => '无担保声明';

  @override
  String get disclaimerWarrantyContent =>
      '本软件按“现状”和“可用”的原则提供，不附带任何明示或默示的担保，包括但不限于适销性、特定用途适用性、不侵权以及持续可用、无错误、无安全漏洞的担保。\n\n开发者不保证本软件能满足你的需求，也不保证本软件的运行不会中断或不会出现错误。';

  @override
  String get disclaimerLiabilityTitle => '责任限制';

  @override
  String get disclaimerLiabilityContent =>
      '在适用法律允许的最大范围内，开发者及所有贡献者均不对因使用或无法使用本软件而产生的任何直接、间接、偶然、特殊、惩罚性或后果性损害承担责任，包括但不限于数据丢失、设备损坏、网络异常、业务中断、利润损失或因此引起的任何法律纠纷，即使已被告知发生此类损害的可能性。';

  @override
  String get disclaimerPrivacyTitle => '数据收集与隐私';

  @override
  String get disclaimerPrivacyContent =>
      '应用在本机保存导入的代理配置和连接日志。使用相关功能时，应用会访问配置提供方以及 Verstro 的账号、订阅、支付和更新服务。更多信息见「关于」中的隐私说明。';

  @override
  String get disclaimerLicenseTitle => '开源协议';

  @override
  String get disclaimerLicenseContent =>
      '本软件以 GPL-3.0 协议开源，你可以依该协议运行、研究、修改和分发本软件；分发本软件或其修改版本时，须同样以 GPL-3.0 协议提供源代码并保留原有的版权声明。\n\n本软件包含的第三方组件（包括 Clash.Meta 内核）分别遵循其各自的开源协议。基于本软件修改或分发的版本所产生的任何问题，与原作者无关。';

  @override
  String get disclaimerChangesTitle => '声明变更';

  @override
  String get disclaimerChangesContent => '本声明可能随版本更新而修订，以每个版本附带的内容为准。';

  @override
  String get disclaimerAcceptTitle => '与开源协议的关系';

  @override
  String get disclaimerAcceptContent =>
      '本声明是对软件性质、风险与责任的说明，不是 GPL-3.0 之外的附加条款，也不限制该协议授予你的运行、复制、修改和分发等任何权利；两者不一致时，以 GPL-3.0 为准。';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => '快捷键管理';

  @override
  String get hotkeyDesc => '全局快捷键在窗口隐藏时依然生效，点击操作即可录制组合键。';

  @override
  String get hotkeyNotSet => '未设置';

  @override
  String get pressKeyboard => '请按下组合键';

  @override
  String hotkeyNeedsModifier(Object modifiers) {
    return '至少包含 $modifiers 中的一个';
  }

  @override
  String hotkeyConflictWith(Object action) {
    return '已被“$action”使用，保存后将移到这里';
  }

  @override
  String get hotkeyUnavailable => '未能注册，可能已被其他应用占用';

  @override
  String get remove => '移除';

  @override
  String get noNetwork => '无网络';

  @override
  String get exportLogs => '导出日志';

  @override
  String get exportSuccess => '导出成功';

  @override
  String get iconStyle => '图标样式';

  @override
  String get iconStyleFilled => '色块';

  @override
  String get iconStylePlain => '纯图标';

  @override
  String get iconStyleHidden => '隐藏';

  @override
  String get filter => '筛选';

  @override
  String get hideTimeoutProxies => '隐藏超时代理';

  @override
  String get stackMode => '栈模式';

  @override
  String get network => '网络';

  @override
  String get bypassDomain => '排除域名';

  @override
  String get pacMode => 'PAC 模式';

  @override
  String get pacScript => 'PAC 脚本';

  @override
  String get bypassDomainDesc => '排除域名仅在系统代理启用时生效。';

  @override
  String get bypassLocalWindowsOnly => '仅 Windows：不带点的内网主机名';

  @override
  String get resetTip => '确定要重置吗？';

  @override
  String get icon => '图标';

  @override
  String get noData => '暂无数据';

  @override
  String get fontFamily => '字体';

  @override
  String get installedFonts => '已安装字体';

  @override
  String get toggle => '切换';

  @override
  String get system => '系统';

  @override
  String get routeAddress => '路由地址';

  @override
  String get interfaceNameMode => '出站网卡';

  @override
  String get interfaceNameModeClear => '清空';

  @override
  String get interfaceNameModeFollow => '跟随配置';

  @override
  String get interfaceNameModeCustom => '自定义';

  @override
  String get interfaceName => '网卡名称';

  @override
  String get copyEnvVar => '复制环境变量';

  @override
  String get memoryInfo => '内存信息';

  @override
  String get total => '总计';

  @override
  String get releaseMemory => '释放内存';

  @override
  String get memoryCoreHeapInuse => '堆内存使用中';

  @override
  String get memoryCoreHeapIdle => '堆内存空闲';

  @override
  String get memoryCoreStack => '协程栈';

  @override
  String get memoryCoreRuntime => '运行时开销';

  @override
  String get memoryCoreNotRunning => '内核未运行';

  @override
  String get memoryAppResident => '常驻内存';

  @override
  String get memoryAppShared => '应用及共享';

  @override
  String get memoryEstimateDesc => '基于进程常驻内存估算，可能与系统显示的数值不同。';

  @override
  String get memoryEstimateSharedDesc =>
      '内核与应用运行在同一进程，内核部分按运行时统计估算，其余计入应用及共享内存。';

  @override
  String get memoryReleased => '内存已释放';

  @override
  String memoryReleasedSize(Object size) {
    return '已释放 $size';
  }

  @override
  String get releaseMemoryFailed => '释放内存失败';

  @override
  String get dialog => '对话框';

  @override
  String get cancel => '取消';

  @override
  String get fileIsUpdate => '文件有修改，是否保存修改';

  @override
  String get profileHasUpdate => '配置文件已经修改，是否关闭自动更新？';

  @override
  String get hasCacheChange => '是否缓存修改';

  @override
  String get copySuccess => '复制成功';

  @override
  String get copyLink => '复制链接';

  @override
  String get exportFile => '导出文件';

  @override
  String get cacheCorrupt => '缓存已损坏，是否清空？';

  @override
  String get detectionTip => '依赖第三方api，仅供参考';

  @override
  String get listen => '监听';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get lineWrap => '自动换行';

  @override
  String get none => '无';

  @override
  String get advancedConfig => '进阶配置';

  @override
  String get addRule => '添加规则';

  @override
  String get content => '内容';

  @override
  String get ruleTarget => '规则目标';

  @override
  String get exitDefault => '默认';

  @override
  String get customExit => '自定义出口';

  @override
  String get inputExitName => '输入出口名称';

  @override
  String get scriptFailed => '脚本运行失败';

  @override
  String get sourceIp => '源IP';

  @override
  String get noResolve => '不解析IP';

  @override
  String get saveChanges => '是否保存更改？';

  @override
  String get applyNow => '立即应用';

  @override
  String get applied => '已应用';

  @override
  String get cannotSave => '无法保存';

  @override
  String get navigationBarStyle => '底栏';

  @override
  String get floating => '悬浮';

  @override
  String get docked => '固定';

  @override
  String get slide => '滑动';

  @override
  String get fade => '淡入';

  @override
  String get pureBlack => '纯黑';

  @override
  String get customColor => '自定义颜色';

  @override
  String get colorStyle => '配色风格';

  @override
  String get grid => '网格';

  @override
  String get spectrum => '光谱';

  @override
  String get sliders => '滑块';

  @override
  String get hue => '色相';

  @override
  String get saturation => '饱和度';

  @override
  String get brightness => '亮度';

  @override
  String get hex => '十六进制';

  @override
  String get monochromeScheme => '单色';

  @override
  String get vividStyle => '鲜明';

  @override
  String get tintedStyle => '氛围';

  @override
  String get softStyle => '柔和';

  @override
  String get developerMode => '开发者模式';

  @override
  String get developerModeEnableTip => '开发者模式已启用。';

  @override
  String get messageTest => '消息测试';

  @override
  String get messageTestTip => '这是一条消息。';

  @override
  String get crashTest => '崩溃测试';

  @override
  String get crashDetected => '检测到崩溃';

  @override
  String crashDetectedTip(Object name) {
    return '应用连续两次未能完成启动。为打断崩溃循环，已取消选中配置 $name，并跳过本次自动配置，你可以随时重新选中它。';
  }

  @override
  String get launchInterrupted => '启动未完成';

  @override
  String get launchInterruptedTip => '应用上次在启动过程中意外退出。已跳过本次自动配置，你可以手动启动重试。';

  @override
  String get clearData => '清除数据';

  @override
  String get textScale => '文本缩放';

  @override
  String get textScalePreview => '应用内的文字将以这个大小显示';

  @override
  String get followSystem => '跟随系统';

  @override
  String get internet => '互联网';

  @override
  String get systemApp => '系统应用';

  @override
  String get noNetworkApp => '无网络应用';

  @override
  String get restoreStrategy => '恢复策略';

  @override
  String get restoreStrategyOverride => '覆盖';

  @override
  String get restoreStrategyCompatible => '兼容';

  @override
  String get logsTest => '日志测试';

  @override
  String emptyTip(Object label) {
    return '$label不能为空';
  }

  @override
  String urlTip(Object label) {
    return '$label必须为URL';
  }

  @override
  String get invalidLinkTip => '不是有效的订阅链接或代理分享链接';

  @override
  String numberTip(Object label) {
    return '$label必须为数字';
  }

  @override
  String numberRangeTip(Object label, Object min, Object max) {
    return '$label必须在 $min 到 $max 之间';
  }

  @override
  String get interval => '间隔';

  @override
  String existsTip(Object label) {
    return '$label当前已存在';
  }

  @override
  String maxLengthTip(Object label, Object max) {
    return '$label最多$max个字符';
  }

  @override
  String get singleImport => '单条导入';

  @override
  String get batchImport => '批量导入';

  @override
  String get batchUrlInputTip => '每行一个URL';

  @override
  String get batchLinkInputTip => '每行一个链接';

  @override
  String batchPreviewTip(Object count, Object skipped) {
    return '将添加 $count 项，跳过 $skipped 项已存在';
  }

  @override
  String lineIssueTip(Object line, Object message) {
    return '第 $line 行：$message';
  }

  @override
  String singleValueTip(Object label) {
    return '$label只能是一项';
  }

  @override
  String deleteTip(Object label) {
    return '确定删除当前$label吗？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '确定删除选中的$label吗？';
  }

  @override
  String nullTip(Object label) {
    return '暂无$label';
  }

  @override
  String get script => '脚本';

  @override
  String get color => '颜色';

  @override
  String get unnamed => '未命名';

  @override
  String get pleaseEnterScriptName => '请输入脚本名称';

  @override
  String get mixedPort => '混合端口';

  @override
  String get socksPort => 'Socks端口';

  @override
  String get redirPort => 'Redir端口';

  @override
  String get tproxyPort => 'Tproxy端口';

  @override
  String portTip(Object label) {
    return '$label 必须在 1024 到 49151 之间';
  }

  @override
  String get portConflictTip => '请输入不同的端口';

  @override
  String get import => '导入';

  @override
  String get importFile => '通过文件导入';

  @override
  String get importUrl => '通过URL导入';

  @override
  String get startFromScratch => '从零开始';

  @override
  String details(Object label) {
    return '$label详情';
  }

  @override
  String get creationTime => '创建时间';

  @override
  String get process => '进程';

  @override
  String get host => '主机';

  @override
  String get destination => '目标地址';

  @override
  String get destinationGeoIP => '目标地理定位';

  @override
  String get destinationIPASN => '目标IP ASN';

  @override
  String get specialProxy => '特殊代理';

  @override
  String get specialRules => '特殊规则';

  @override
  String get remoteDestination => '远程目标';

  @override
  String get networkType => '网络类型';

  @override
  String get proxyChains => '代理链';

  @override
  String get log => '日志';

  @override
  String get connection => '连接';

  @override
  String get request => '请求';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '已断开';

  @override
  String get connecting => '连接中…';

  @override
  String get restartCoreTip => '您确定要重启核心吗？';

  @override
  String get forceRestartCoreTip => '您确定要强制重启核心吗？';

  @override
  String get dnsHijacking => 'DNS劫持';

  @override
  String get coreStatus => '核心状态';

  @override
  String get appendSystemDns => '追加系统DNS';

  @override
  String get editRule => '编辑规则';

  @override
  String get addedRules => '附加规则';

  @override
  String get addedRulesAfterScript => '在脚本之后插入，排在配置规则前面';

  @override
  String get controlGlobalAddedRules => '控制全局附加规则';

  @override
  String get quickActions => '快捷操作';

  @override
  String get rulePresetBlockQuic => '屏蔽 QUIC';

  @override
  String get rulePresetBlockStun => '屏蔽 STUN';

  @override
  String get rulePresetBlockDot => '屏蔽 DNS over TLS';

  @override
  String get rulePresetBlockLoopback => '防止代理回环';

  @override
  String get rulePresetSystemServicesDirect => 'Apple 与 Microsoft 直连';

  @override
  String get rulePresetBittorrentDirect => 'BT 下载直连';

  @override
  String get rulePresetLanDirect => '局域网直连';

  @override
  String get extendScript => '扩展脚本';

  @override
  String get goToConfigureScript => '前往配置脚本';

  @override
  String get goToConfigureAddedRules => '前往配置附加规则';

  @override
  String get editGlobalRules => '编辑全局规则';

  @override
  String get confirmForceCrashCore => '确定要强制崩溃核心？';

  @override
  String get confirmClearAllData => '确定要清除所有数据？';

  @override
  String get loading => '加载中…';

  @override
  String yearsAgo(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgo(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgo(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgo(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgo(num count) {
    return '$count 分钟前';
  }

  @override
  String get justNow => '刚刚';

  @override
  String yearsAgoShort(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgoShort(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgoShort(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgoShort(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgoShort(num count) {
    return '$count 分钟前';
  }

  @override
  String get noLongerRemind => '不再提示';

  @override
  String get turnOn => '开启';

  @override
  String get turnOff => '关闭';

  @override
  String get vpnConfigChangeDetected => 'VPN 相关配置已改动，点击重启';

  @override
  String get restart => '重启';

  @override
  String get speedStatistics => '网速统计';

  @override
  String get resetPageChangesTip => '当前页面存在更改，确定重置吗？';

  @override
  String get customProfile => '自定义';

  @override
  String get customResources => '自定义';

  @override
  String get unknownNetworkError => '未知网络错误';

  @override
  String get backupFromNewerVersion => '该备份来自更高版本的应用，请先更新应用再恢复';

  @override
  String get networkTimeoutError => '请求超时，请检查网络或代理后重试';

  @override
  String get networkHostLookupError => '无法解析服务器地址，请确认链接正确且 DNS 可用';

  @override
  String get monochromeIcon => '单色图标';

  @override
  String get networkConnectionError => '无法连接到服务器，请检查网络连接或代理设置';

  @override
  String get networkTlsError => '安全连接失败，服务器证书可能无效，或连接被拦截';

  @override
  String get networkCancelledError => '请求已取消';

  @override
  String networkAccessDeniedError(Object code) {
    return '服务器拒绝访问（HTTP $code），链接可能已过期或凭据有误';
  }

  @override
  String networkNotFoundError(Object code) {
    return '该地址下没有内容（HTTP $code），请确认链接是否正确';
  }

  @override
  String get networkRateLimitedError => '请求过于频繁（HTTP 429），请稍后再试';

  @override
  String networkServerError(Object code) {
    return '服务器出现问题（HTTP $code），请稍后再试';
  }

  @override
  String networkBadResponseError(Object code) {
    return '服务器拒绝了请求（HTTP $code）';
  }

  @override
  String networkRequestFailed(Object detail) {
    return '网络请求失败：$detail';
  }

  @override
  String get invalidBackupFile => '无效备份文件';

  @override
  String get pruneCache => '修剪缓存';

  @override
  String get backupAndRestore => '备份与恢复';

  @override
  String get restore => '恢复';

  @override
  String get restoreSuccess => '恢复成功';

  @override
  String get restoreOnlyConfig => '仅恢复配置文件';

  @override
  String get restoreAllData => '恢复所有数据';

  @override
  String get addProfile => '添加配置';

  @override
  String get delayTest => '延迟测试';

  @override
  String get proxyGroupEmpty => '策略组为空';

  @override
  String get confirmExitWindow => '确定要退出当前窗口吗？';

  @override
  String get optional => '可选';

  @override
  String get maxFailedTimes => '最大失败次数';

  @override
  String get testInterval => '测试间隔';

  @override
  String get excludeFilter => '排除筛选';

  @override
  String get expectedStatus => '预期状态';

  @override
  String get strategy => '策略';

  @override
  String get tolerance => '容差';

  @override
  String get inputProxyGroupName => '输入策略组名称';

  @override
  String get helperCorruptTip => 'Helper 服务不可用，无法启用 TUN 模式，请重新安装 FlClash。';

  @override
  String get tunAuthorizationFailed => '虚拟网卡授权失败，已关闭。';

  @override
  String get sudoPasswordTitle => '输入 sudo 密码';

  @override
  String coreBlockedByPolicyTip(Object code) {
    return 'Windows 拒绝运行 FlClashCore.exe（错误 $code）。智能应用控制、AppLocker 等应用控制策略会拦截未签名程序，请在该策略中放行 FlClash 或关闭策略后重试。';
  }

  @override
  String get coreBlockedBySmartAppControlTip =>
      'Windows 智能应用控制拦截了未签名的 FlClashCore.exe。请打开 Windows 安全中心 → 应用和浏览器控制 → 智能应用控制设置，选择「关闭」后重新启动 FlClash。智能应用控制关闭后无法再开启，除非重装 Windows。';

  @override
  String get hideFromList => '从列表中隐藏';

  @override
  String get testWhenUsed => '使用时测试';

  @override
  String get disableUDP => '禁用UDP';

  @override
  String get confirmDeleteProxyGroup => '确定要删除当前策略组吗？';

  @override
  String get ruleEmpty => '规则为空';

  @override
  String get inputRuleContent => '输入规则内容';

  @override
  String get ruleSet => '规则集';

  @override
  String get selectRuleSet => '请选择规则集';

  @override
  String get splitStrategy => '分流策略';

  @override
  String get selectSplitStrategy => '请选择分流策略';

  @override
  String get noResolveHostname => '不解析主机名';

  @override
  String get matchSourceIp => '匹配来源IP';

  @override
  String get basicInfo => '基础信息';

  @override
  String get additionalParameters => '附加参数';

  @override
  String get proxyType => '代理类型';

  @override
  String get basicStrategy => '基础策略';

  @override
  String get editProxy => '编辑代理';

  @override
  String get addNodes => '添加节点';

  @override
  String get addProxyGroup => '添加策略组';

  @override
  String get editProxyGroup => '编辑策略组';

  @override
  String get iconUrl => '图标链接';

  @override
  String get iconRecords => '图标记录';

  @override
  String get custom => '自定义';

  @override
  String get ruleActionDomainDesc => '匹配完整域名';

  @override
  String get ruleActionDomainSuffixDesc => '匹配域名后缀';

  @override
  String get ruleActionDomainKeywordDesc => '匹配域名关键字';

  @override
  String get ruleActionDomainRegexDesc => '使用域名正则表达式匹配';

  @override
  String get ruleActionDomainWildcardDesc => '通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionGeositeDesc => '匹配 Geosite 内的域名';

  @override
  String get ruleActionIpCidrDesc => '匹配 IP 地址范围';

  @override
  String get ruleActionIpCidr6Desc => '匹配 IP 地址范围，IP-CIDR6 只是一个别名';

  @override
  String get ruleActionIpSuffixDesc => '匹配 IP 后缀范围';

  @override
  String get ruleActionIpAsnDesc => '匹配 IP 所属 ASN';

  @override
  String get ruleActionGeoipDesc => '匹配 IP 所属国家代码';

  @override
  String get ruleActionSrcGeoipDesc => '匹配来源 IP 所属国家代码';

  @override
  String get ruleActionSrcIpAsnDesc => '匹配来源 IP 所属 ASN';

  @override
  String get ruleActionSrcIpCidrDesc => '匹配来源 IP 地址范围';

  @override
  String get ruleActionSrcIpSuffixDesc => '匹配来源 IP 后缀范围';

  @override
  String get ruleActionDstPortDesc => '匹配请求目标端口范围';

  @override
  String get ruleActionSrcPortDesc => '匹配请求来源端口范围';

  @override
  String get ruleActionInPortDesc => '匹配入站端口';

  @override
  String get ruleActionInTypeDesc => '匹配入站类型';

  @override
  String get ruleActionInUserDesc => '匹配入站用户名，支持使用 / 分隔多个用户名';

  @override
  String get ruleActionInNameDesc => '匹配入站名称';

  @override
  String get ruleActionRematchNameDesc => '匹配重匹配名称，多个名称用/分隔';

  @override
  String get ruleActionProcessPathDesc => '使用完整进程路径匹配';

  @override
  String get ruleActionProcessPathRegexDesc => '使用进程路径正则表达式匹配';

  @override
  String get ruleActionProcessPathWildcardDesc => '使用进程路径通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionProcessNameDesc => '使用进程匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameRegexDesc => '使用进程名称正则表达式匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameWildcardDesc => '使用进程名称通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionUidDesc => '匹配 Linux USER ID';

  @override
  String get ruleActionNetworkDesc => '匹配TCP或者UDP';

  @override
  String get ruleActionDscpDesc => '匹配DSCP标记（仅限 tproxy udp 入站）';

  @override
  String get ruleActionRuleSetDesc => '引用规则集合，需配置rule-providers';

  @override
  String get ruleActionAndDesc => '逻辑规则 AND';

  @override
  String get ruleActionOrDesc => '逻辑规则 OR';

  @override
  String get ruleActionNotDesc => '逻辑规则 NOT';

  @override
  String get ruleActionSubRuleDesc => '匹配至子规则，需要注意括号的使用';

  @override
  String get ruleActionMatchDesc => '匹配所有请求，无需条件';

  @override
  String get contentNotEmpty => '内容不能为空';

  @override
  String get splitStrategyNotEmpty => '分流策略不能为空';

  @override
  String get timeout => '超时';

  @override
  String get delayFailed => '失败';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule 是一个无效的SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target 是一个无效的策略';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName 是一个无效的代理集';
  }

  @override
  String invalidRuleSet(Object ruleSet) {
    return '$ruleSet 不是有效的规则集';
  }

  @override
  String get invalidNetworkContent => '仅支持 tcp 或 udp';

  @override
  String get invalidRangeContent => '请输入数字或范围，如 80 或 8000-9000，多个用 / 分隔';

  @override
  String get invalidDscpContent => 'DSCP 标记不能超过 63';

  @override
  String get invalidCidrContent => '请输入 CIDR 格式的 IP 段，如 192.168.0.0/16';

  @override
  String get invalidPortRangeContent => '请输入端口或范围，如 443 或 8000-9000';

  @override
  String get invalidHostContent => '请输入域名或 IP 地址';

  @override
  String get invalidListenContent => '请输入地址和端口，如 0.0.0.0:1053';

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName 是一个无效的代理';
  }

  @override
  String get locationPermissionRequired => '需要位置权限';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 打开 系统设置 > 隐私与安全性\n2. 选择 定位服务\n3. 在右侧列表中找到并勾选 $appName\n\n完成设置后，返回应用即可正常使用。感谢您的配合。';
  }

  @override
  String get prerequisites => '前置条件';

  @override
  String get ignoreBatteryOptimization => '忽略电池优化';

  @override
  String get locationPermission => '位置权限';

  @override
  String get locationPermissionDesc =>
      '根据系统要求，获取Wi-Fi名称需要您授予位置权限。Android 上请选择“始终允许”，否则应用在后台时无法获取 Wi-Fi 名称。';

  @override
  String get excludeSsids => '排除SSIDs';

  @override
  String get excludeSsidsDesc => '连接到被排除 SSID 的 Wi-Fi 时，将会自动切换应用运行状态。';

  @override
  String get ssidsEmpty => 'SSIDs为空';

  @override
  String get onDemand => '按需运行';

  @override
  String get locationPermissionDeniedMessage =>
      '位置权限已被拒绝，无法获取当前 Wi-Fi 名称。请前往系统设置手动开启位置权限。';

  @override
  String get addSsid => '添加SSID';

  @override
  String get editSsid => '编辑SSID';

  @override
  String get authorized => '已授权';

  @override
  String get tapToAuthorize => '点击授权';

  @override
  String get suspended => '挂起中…';

  @override
  String get resourceUpdateInterval => '自动更新间隔';

  @override
  String get resourceUpdateIntervalTip => '自动更新间隔必须大于0';

  @override
  String get hours => '小时';

  @override
  String get minutes => '分钟';

  @override
  String get geoResources => 'Geo';

  @override
  String geoSkipped(Object name) {
    return '$name 已是最新版本';
  }

  @override
  String geoUpdated(Object name) {
    return '$name 已更新';
  }

  @override
  String secondsCount(num count) {
    return '$count 秒';
  }

  @override
  String proxiesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 个代理',
    );
    return '$_temp0';
  }

  @override
  String rulesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 条规则',
    );
    return '$_temp0';
  }

  @override
  String proxyGroupsCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 个策略组',
    );
    return '$_temp0';
  }

  @override
  String get changelogBreaking => '重大变更';

  @override
  String get changelogFeatures => '新功能';

  @override
  String get changelogFixes => '问题修复';

  @override
  String get changelogPerformance => '性能优化';

  @override
  String get changelogReverts => '已回滚';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get minimize => '最小化';

  @override
  String get maximize => '最大化';

  @override
  String get unmaximize => '向下还原';

  @override
  String get pinWindow => '窗口置顶';

  @override
  String get unpinWindow => '取消置顶';

  @override
  String get exitFullScreen => '退出全屏';

  @override
  String get torch => '手电筒';

  @override
  String get pickFromAlbum => '从相册选择';

  @override
  String get scrollToSelected => '滚动到已选';

  @override
  String get showMore => '展开';

  @override
  String get showLess => '收起';

  @override
  String get previousMatch => '上一个匹配';

  @override
  String get nextMatch => '下一个匹配';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get noSearchResults => '没有匹配的结果';

  @override
  String get noActiveConnections => '暂无活动连接';

  @override
  String get noFailedConnections => '暂无失败的连接';

  @override
  String get noFailedDnsQueries => '暂无失败的DNS查询';

  @override
  String get noCachedDnsQueries => '暂无命中缓存的DNS查询';

  @override
  String get noFailedHttpRequests => '暂无失败的 HTTP 请求';

  @override
  String get noRewrittenHttpRequests => '暂无改写过的 HTTP 请求';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get authorize => '授权';

  @override
  String get installedAppsPermissionRequired => '需要读取应用列表权限';

  @override
  String get installedAppsPermissionDesc =>
      '当前系统在授权前不会提供已安装的应用列表，授权后即可配置分应用代理。';

  @override
  String get installedAppsPermissionDeniedMessage =>
      '读取应用列表权限已被拒绝，无法获取已安装的应用。请前往系统设置手动开启。';

  @override
  String get outboundIp => '出站 IP';

  @override
  String get ipAddress => 'IP 地址';

  @override
  String get ipQualityLevel => '等级';

  @override
  String get ipQualityGood => '优';

  @override
  String get ipQualityNormal => '普通';

  @override
  String get ipQualityRisky => '风险';

  @override
  String get ipType => '类型';

  @override
  String get ipTypeResidential => '住宅';

  @override
  String get ipTypeMobile => '移动网络';

  @override
  String get ipTypeBusiness => '商业';

  @override
  String get ipTypeHosting => '机房';

  @override
  String get ipFlags => '命中标记';

  @override
  String get ipFlagProxy => '代理';

  @override
  String get ipFlagVpn => 'VPN';

  @override
  String get ipFlagTor => 'Tor';

  @override
  String get ipFlagAbuser => '滥用记录';

  @override
  String get ipOrganization => '组织';

  @override
  String get ipAsn => 'ASN';

  @override
  String get ipQualitySource => '采用来源';

  @override
  String get ipQualitySources => '各来源';

  @override
  String get ipQualityFailed => '类型查询失败';

  @override
  String get ipQualityRetry => '重新查询';

  @override
  String get ipSourceNoType => '无法判定类型';

  @override
  String get ipSourceRateLimited => '限流';

  @override
  String get ipSourceIpMismatch => '出站 IP 不一致';

  @override
  String get hideIp => '隐藏 IP';

  @override
  String get editorUnavailable => '编辑器不可用';

  @override
  String get replace => '替换';

  @override
  String get replaceAll => '全部替换';

  @override
  String get cameraPermissionRequired => '需要相机权限';

  @override
  String get cameraPermissionDesc => '请在系统设置中允许访问相机以扫描二维码，或从相册选择二维码图片。';

  @override
  String get cameraUnavailable => '相机不可用';

  @override
  String get retry => '重试';

  @override
  String get invalidProfileQrcode => '该二维码不包含配置文件链接';

  @override
  String get dnsQueries => 'DNS查询';

  @override
  String get recordType => '记录类型';

  @override
  String get answers => '应答';

  @override
  String get responseCode => '响应码';

  @override
  String get error => '错误';

  @override
  String get initiator => '发起方';

  @override
  String get cache => '缓存';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get nonTextProviderFile => '该外部资源不是文本文件';

  @override
  String get addCustomProxy => '添加代理';

  @override
  String get definitionNotMap => '配置必须是包含 name 和 type 的 YAML 映射';

  @override
  String get ruleTextInvalid => '规则必须以受支持的类型开头，例如 DOMAIN,example.com,DIRECT';

  @override
  String get ruleListInvalid =>
      '规则必须是 YAML 列表，每项一条规则，例如 - DOMAIN,example.com,DIRECT';

  @override
  String get shareLinksInvalid => '无法从链接中读取代理';

  @override
  String shareLinkUnreadable(Object link) {
    return '无法从 $link 中读取代理';
  }

  @override
  String proxiesProfileLabel(Object name, Object count) {
    return '$name 等 $count 个代理';
  }

  @override
  String get singleShareLinkOnly => '这里只能填写一条链接，多条请在列表的快速编辑中填写';

  @override
  String get username => '用户名';

  @override
  String get emptyFallback => '空组兜底';

  @override
  String get defaultSelected => '默认选中';

  @override
  String get hashByInUser => '按入站用户哈希';

  @override
  String get appProxiesEmpty => '暂无本地代理';

  @override
  String get nodes => '节点';

  @override
  String get localProxies => '本地代理';

  @override
  String get customIssueEmptyName => '名称为空';

  @override
  String customIssueReservedName(Object name) {
    return '$name 是内置策略名，不能在此使用';
  }

  @override
  String customIssueDuplicateName(Object name) {
    return '名称 $name 已被其他代理或策略组使用';
  }

  @override
  String customIssueCoreRejected(Object message) {
    return '内核无法解析该代理：$message';
  }

  @override
  String customIssueMissingProxies(Object names) {
    return '以下代理或策略不存在：$names';
  }

  @override
  String customIssueMissingProviders(Object names) {
    return '以下代理集不存在：$names';
  }

  @override
  String get customIssueNoProxySource => '未选择任何代理或代理集，内核会拒绝该策略组';

  @override
  String customIssueGroupLoop(Object path) {
    return '策略组之间存在循环引用：$path';
  }

  @override
  String customIssueInvalidEmptyFallback(Object name) {
    return '空组兜底只能是代理，$name 不存在或是策略组';
  }

  @override
  String customIssueInvalidFilter(Object name, Object message) {
    return '$name不是有效的正则：$message';
  }

  @override
  String customIssueMissingDialer(Object name) {
    return '拨号代理 $name 不存在';
  }

  @override
  String customIssueDialerLoop(Object proxy, Object target) {
    return '$proxy 经 $target 拨号，而 $target 又会回到 $proxy，形成环路';
  }

  @override
  String dialerProxyLoopStopped(Object name) {
    return '经 $name 拨号会绕回使用它的代理，连接已中止';
  }

  @override
  String customIssuesSummary(Object count) {
    return '$count 项存在问题，应用配置可能失败';
  }

  @override
  String providerInUse(Object label, Object profiles) {
    return '$label 仍被 $profiles 使用，删除后这些配置会异常。确定删除吗？';
  }

  @override
  String proxyGroupInUse(Object label) {
    return '$label 仍被当前配置的规则、策略组、拨号代理、DNS 或 NTP 引用，删除后这些引用会失效。确定删除吗？';
  }

  @override
  String proxiesRemovedTip(Object removed) {
    return '以下代理将被删除：$removed。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？';
  }

  @override
  String proxiesReplacedTip(Object removed, Object added) {
    return '以下代理将被删除：$removed。以下代理将新增：$added。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？';
  }

  @override
  String get fontSize => '大小';

  @override
  String get large => '大';

  @override
  String get extraLarge => '超大';

  @override
  String get switchProfile => '切换配置';

  @override
  String get lastUpdated => '上次更新';

  @override
  String get filters => '筛选';

  @override
  String get label => '标签';

  @override
  String get regex => '正则';

  @override
  String get matchCase => '区分大小写';

  @override
  String get iconSets => '图标集';

  @override
  String get invalidIconSet => '不是有效的图标集';

  @override
  String get recommendedIcons => '推荐';

  @override
  String get localImage => '本地图片';

  @override
  String get iconSetsEmptyTip => '暂无图标集，可在「自定义配置资源 → 图标集」中添加';

  @override
  String get outbound => '出站';

  @override
  String get strictRoute => '严格路由';

  @override
  String get congestionController => 'TCP 拥塞控制';

  @override
  String get congestionControllerDesc => 'TCP 拥塞控制仅在 mips 栈生效。';

  @override
  String get routeExcludeAddress => '排除路由地址';

  @override
  String get keepAliveIdle => 'TCP 保持活动空闲时间';

  @override
  String get disableKeepAlive => '禁用 TCP 保持活动';

  @override
  String get routingMark => '路由标记';

  @override
  String get strictRouteDesc => '关闭 IPv6 时，严格路由会阻断本机的 IPv6 连接。';

  @override
  String get initFailed => '启动失败';

  @override
  String get initFailedTip =>
      'FlClash 启动时出错，无法继续运行。可以复制错误详情用于反馈；如果问题反复出现，清除数据后通常可以重新启动。';

  @override
  String get errorDetails => '错误详情';

  @override
  String get stackTrace => '堆栈信息';

  @override
  String get clearDataAndExitTip => '将删除所有配置、设置和本地数据，随后关闭应用。重新打开即可从头开始。';

  @override
  String clearDataFailed(Object detail) {
    return '清除数据失败：$detail';
  }

  @override
  String get bypassPrivateRoute => '绕过私有路由地址';

  @override
  String get disableIcmpForwarding => '禁用ICMP转发';

  @override
  String get disableIcmpForwardingDesc => '禁用 ICMP 转发后，ping 不再显示真实延迟。';

  @override
  String get excludeInterface => '排除网卡';

  @override
  String get includeInterface => '包含网卡';

  @override
  String get includeInterfaceDesc => '设置后排除网卡不再生效。';

  @override
  String get includeUid => '包含用户 ID';

  @override
  String get excludeUid => '排除用户 ID';

  @override
  String get excludeSrcPort => '排除源端口';

  @override
  String get excludeDstPort => '排除目标端口';

  @override
  String get udpTimeout => 'UDP 超时';

  @override
  String get udpTimeoutDesc => 'UDP 超时以秒为单位，仅在 gvisor、system 和 mixed 栈生效。';

  @override
  String get dnsHijackDesc => '未添加时劫持所有发往 53 端口的 DNS 请求（any:53）。';

  @override
  String get tunOverrideDesc => '添加的项覆写所有配置的设置，自定义配置自己的项优先。';

  @override
  String get generalOverrideDesc => '添加的项覆写所有配置的对应设置。';

  @override
  String get profileTunSettingsDesc => '仅作用于当前配置，优先于网络设置中的覆写项。';

  @override
  String settingsCount(num count) {
    return '$count 项设置';
  }

  @override
  String sectionsInEffect(Object count) {
    return '$count 项生效';
  }

  @override
  String itemsCount(num count) {
    return '$count 项';
  }

  @override
  String get additionalPrefix => '名称前缀';

  @override
  String get additionalSuffix => '名称后缀';

  @override
  String get skipCertVerify => '跳过证书验证';

  @override
  String get ipVersion => 'IP 版本';

  @override
  String get addFilters => '添加筛选';

  @override
  String failedItem(Object label, Object message) {
    return '$label：$message';
  }

  @override
  String failedCount(Object count) {
    return '$count 项失败，点击查看';
  }

  @override
  String get importConfigInvalid => '此文件不是可导入的配置';

  @override
  String get importConfigReplaceTip => '导入会替换此配置现有的策略组、规则和设置';

  @override
  String get networkName => '网络名称';

  @override
  String get networkSecret => '网络密码';

  @override
  String get peers => '初始节点';

  @override
  String get virtualIpv4 => '虚拟 IPv4';

  @override
  String get hostname => '主机名';

  @override
  String get exitNodes => '出口节点';

  @override
  String get cipher => '加密方式';

  @override
  String get protocol => '协议';

  @override
  String get protocolParam => '协议参数';

  @override
  String get obfs => '混淆';

  @override
  String get obfsParam => '混淆参数';

  @override
  String get obfsPassword => '混淆密码';

  @override
  String get obfsMode => '混淆模式';

  @override
  String get obfsHost => '混淆主机';

  @override
  String get plugin => '插件';

  @override
  String get pluginMode => '插件模式';

  @override
  String get pluginHost => '插件主机';

  @override
  String get pluginPath => '插件路径';

  @override
  String get pluginUsername => '插件用户名';

  @override
  String get pluginPassword => '插件密码';

  @override
  String get pluginCipher => '插件加密方式';

  @override
  String get privateKey => '私钥';

  @override
  String get publicKey => '公钥';

  @override
  String get privateKeyPassphrase => '私钥密码';

  @override
  String get preSharedKey => '预共享密钥';

  @override
  String get secretKey => '密钥';

  @override
  String get transport => '传输协议';

  @override
  String get uploadBandwidth => '上行带宽';

  @override
  String get downloadBandwidth => '下行带宽';

  @override
  String get protocolVersion => '协议版本';

  @override
  String get portHopping => '端口跳跃';

  @override
  String get hopInterval => '跳跃间隔';

  @override
  String get congestionControl => '拥塞控制';

  @override
  String get udpRelayMode => 'UDP 中继模式';

  @override
  String get allowedIps => '允许的 IP';

  @override
  String get remoteDnsResolve => '远程 DNS 解析';

  @override
  String get clientFingerprint => '客户端指纹';

  @override
  String get requestHeaders => '请求头';

  @override
  String transportHeaders(Object transport) {
    return '$transport 请求头';
  }

  @override
  String get required => '必填';

  @override
  String get ageSecretKey => 'age 私钥';

  @override
  String get ageEncryptedProfile => '配置已加密';

  @override
  String get ageSecretKeyRequiredTip => '该配置已用 age 加密，需要 age 私钥才能解密';

  @override
  String get currentOutboundDesc => '含启动键，不可移除';

  @override
  String get running => '运行中';

  @override
  String get root => 'Root';

  @override
  String get notRunning => '未运行';

  @override
  String trafficPeak(Object value) {
    return '峰值 $value';
  }

  @override
  String trafficTotal(Object value) {
    return '累计 $value';
  }

  @override
  String get ipQualityShort => '质量';

  @override
  String get ipTypeUnknown => '类型未知';

  @override
  String get tapIconToRetry => '点击图标重试';

  @override
  String get networkTakeover => '网络接管';

  @override
  String portValue(Object port) {
    return '端口 $port';
  }

  @override
  String serviceAbnormalCount(num count) {
    return '$count 项异常';
  }

  @override
  String get serviceAllAvailable => '全部可用';

  @override
  String get serviceShownOnDashboard => '显示在仪表盘';

  @override
  String groupTimeoutCount(Object count) {
    return '$count 超时';
  }

  @override
  String get groupCountUnit => '个';

  @override
  String groupCount(num count) {
    return '$count 个';
  }

  @override
  String get proxyGroupsAfterStart => '启动后在这里显示策略组';

  @override
  String get usedShort => '已用';

  @override
  String profileUpdatedAt(Object time) {
    return '更新于 $time';
  }

  @override
  String profileExpiresIn(Object date, num days) {
    return '$date 到期，剩余 $days 天';
  }

  @override
  String profileDaysLeft(num days) {
    return '剩余 $days 天';
  }

  @override
  String get target => '目标';

  @override
  String get outboundExit => '出口';

  @override
  String get duration => '时长';

  @override
  String get traffic => '流量';

  @override
  String get totalDownload => '下载总量';

  @override
  String get totalUpload => '上传总量';

  @override
  String get initiatorShort => '发起';

  @override
  String get result => '结果';

  @override
  String get elapsed => '耗时';

  @override
  String get connectionStats => '连接统计';

  @override
  String get connectionStatsDesc => '实时连接、最近请求、DNS查询';

  @override
  String get memoryInfoDesc => '应用与内核占用的内存';

  @override
  String get editDashboard => '编辑仪表盘';

  @override
  String get done => '完成';

  @override
  String get dashboardAddableSection => '可添加';

  @override
  String customImportDroppedSubRules(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自定义配置不支持子规则，已丢弃 $label 条 SUB-RULE 规则',
    );
    return '$_temp0';
  }

  @override
  String get autoInclude => '自动包含';

  @override
  String get allReferencedProxies => '全部被引用的代理';

  @override
  String get allReferencedProxyProviders => '全部被引用的代理集';

  @override
  String get clearDnsCache => '清除DNS缓存';

  @override
  String get dnsCacheCleared => 'DNS缓存已清除';

  @override
  String get clearDnsCacheFailed => '清除DNS缓存失败';

  @override
  String get select => '选中';

  @override
  String get preferred => '首选';

  @override
  String get addToLocalProxies => '添加到本地代理';

  @override
  String addedToLocalProxies(Object name) {
    return '已将 $name 添加到本地代理';
  }

  @override
  String alreadyInLocalProxies(Object name) {
    return '本地代理中已有 $name';
  }

  @override
  String get mitm => 'MITM';

  @override
  String get httpsDecryption => 'HTTPS 解密';

  @override
  String get httpCapture => '抓包';

  @override
  String get httpCaptureNoHosts => '在“主机名”中添加主机后才会记录。';

  @override
  String get httpCaptureLimit => '最多记录条数';

  @override
  String get httpCaptureMemoryOnly => '仅保存在内存中';

  @override
  String get httpRequests => 'HTTP 请求';

  @override
  String httpRequestCount(int count) {
    return '$count 个 HTTP 请求';
  }

  @override
  String latestHttpRequest(String request) {
    return '最近一次 $request';
  }

  @override
  String get httpRequestsMissing => '抓包开启前发出或已被清除的请求不在列表中。';

  @override
  String get noHttpRequests => '还没有请求';

  @override
  String get noHttpRequestsHint => '这条连接已经解密，上面的 HTTP 请求会出现在这里';

  @override
  String get httpRequestCleared => '这条请求的记录已清除';

  @override
  String get httpCaptureOff => '抓包未开启';

  @override
  String get inProgress => '进行中';

  @override
  String get method => '方法';

  @override
  String get originalUrl => '原 URL';

  @override
  String get httpTiming => '耗时';

  @override
  String get httpWaiting => '等待响应';

  @override
  String get httpReceiving => '接收';

  @override
  String get requestBody => '请求体';

  @override
  String get response => '响应';

  @override
  String get responseBody => '响应体';

  @override
  String get responseHeaders => '响应头';

  @override
  String get matchedRules => '命中的规则';

  @override
  String get overview => '概览';

  @override
  String get viewAll => '查看全部';

  @override
  String get copyAsBase64 => '复制为 Base64';

  @override
  String get copyAsCurl => '复制为 cURL';

  @override
  String get closeConnection => '关闭连接';

  @override
  String get copyHost => '复制主机';

  @override
  String get copyDestination => '复制目标地址';

  @override
  String get copyRequest => '复制请求';

  @override
  String get copyResponse => '复制响应';

  @override
  String get copyResponseBody => '复制响应体';

  @override
  String get httpBodyProtobufGuess => '按 Protobuf 解析，没有 .proto：只有字段编号，类型是推测的。';

  @override
  String get exportHar => '导出 HAR';

  @override
  String get mitmAddRejectRule => '添加拒绝规则';

  @override
  String get mitmAddMapLocalRule => '添加本地映射规则';

  @override
  String get httpExportPrivateTitle => '包含隐私信息';

  @override
  String get httpExportPrivate => '请求里可能有 Cookie、令牌、密码和表单内容，分享前请确认内容和对象。';

  @override
  String get mitmRuleCopiedForStash => '这个模块是 Stash 覆写，规则已复制，请手动添加。';

  @override
  String get binaryData => '二进制数据';

  @override
  String get httpBodyNotKept => '内存紧张时未记录这段内容。';

  @override
  String get httpBodyTruncated => '只记录了这段内容的开头部分。';

  @override
  String httpBodyUndecoded(Object encoding) {
    return '无法解码 $encoding，显示的是传输时的原始数据。';
  }

  @override
  String get mitmEnableTip =>
      '开启后，FlClash 能读取发往被解密主机的全部内容，包括 Cookie 和密码。请只为需要改写的主机开启。';

  @override
  String get generateCertificate => '生成证书';

  @override
  String get regenerateCertificate => '重新生成证书';

  @override
  String get regenerateCertificateTip =>
      '新证书会替换当前证书，FlClash 会尽量把当前证书从本机信任的根证书中移除。信任当前证书的其他设备都需要安装新证书。';

  @override
  String get exportCertificate => '导出证书';

  @override
  String get installCertificate => '安装到系统';

  @override
  String get installCertificateSuccess => '证书已安装';

  @override
  String validUntil(Object date) {
    return '有效期至 $date';
  }

  @override
  String get mitmCertificateExportTip => '导出后在要解密的设备上信任此证书。';

  @override
  String get mitmTrustReady => '已信任';

  @override
  String get mitmTrustUntrusted => '未完全信任';

  @override
  String get mitmTrustNotInstalled => '未安装';

  @override
  String get mitmTrustChecking => '正在检查…';

  @override
  String get mitmCertificateAndroidReadyTip => '只有信任用户证书的应用（多为浏览器）会被解密。';

  @override
  String get mitmAndroidRootDesc => '未 root 时只解密信任用户证书的应用。';

  @override
  String get mitmCertificateLinuxTip => 'Flatpak 版浏览器需要手动导入导出的证书。';

  @override
  String mitmCertutilMissing(Object command) {
    return 'Chrome 和 Firefox 使用自己的证书库，需要 certutil：$command';
  }

  @override
  String mitmMissingStores(Object stores) {
    return '尚未加入：$stores';
  }

  @override
  String get httpRequestsReadFailed => '无法读取请求';

  @override
  String get requestBodyReadFailed => '无法读取请求体';

  @override
  String get responseBodyReadFailed => '无法读取响应体';

  @override
  String mitmGrpcOverLimit(Object size) {
    return '解压后超过 $size MB，显示压缩数据';
  }

  @override
  String mitmUntrustedStores(Object stores) {
    return '已安装但未信任：$stores';
  }

  @override
  String get mitmSystemStoreFailed => '无法把证书加入系统信任的根证书';

  @override
  String get mitmRootUntilReboot =>
      '未找到可保留证书的 Magisk、KernelSU 或 APatch，重启手机后需要重新安装。';

  @override
  String get mitmRootPendingReboot => '证书将在重启手机后生效。';

  @override
  String get mitmInstallSystemCaTip =>
      '检测到 root，证书将以 Magisk、KernelSU 或 APatch 模块“FlClash MITM CA”加入系统信任的根证书。之后本机所有应用都会信任它，持有其私钥的人可以解密本机的 HTTPS 流量。如需撤销，可重新生成证书，或在 root 管理器中移除该模块并重启。若拒绝 root 授权，将改为安装用户证书。';

  @override
  String get mitmInstallUserCaTip =>
      '未检测到 root，证书只能安装为用户证书。只有信任用户证书的应用（多为浏览器）会被解密，其他应用访问列出的主机会失败，请不要列出它们的主机。Android 11 起需在系统设置中手动完成安装。';

  @override
  String mitmCertificateSavedTip(Object fileName) {
    return '已将 $fileName 保存到“下载”。请在系统设置的“安全 › 加密与凭据 › 安装证书 › CA 证书”中安装。';
  }

  @override
  String get openSettings => '打开设置';

  @override
  String mitmRemoveOldCertificateTip(Object name) {
    return '请在系统设置的“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除旧证书 $name，再安装新证书。';
  }

  @override
  String mitmOldCertificateLeftTip(Object name) {
    return '无法移除旧证书 $name，请自行从信任的根证书中移除。';
  }

  @override
  String mitmOldSystemCertificateLeftTip(Object name) {
    return '旧证书 $name 仍在系统信任的证书中。请在 root 管理器中允许 FlClash 使用 root 后重新生成，或在其中移除“FlClash MITM CA”模块并重启。';
  }

  @override
  String get removeCertificate => '移除证书';

  @override
  String get removeCertificateSuccess => '已移除证书';

  @override
  String get mitmSystemStoreRemoveFailed => '无法把证书从系统信任的根证书中移除';

  @override
  String get mitmRemoveInSettings => '在系统设置中移除';

  @override
  String mitmRemoveUserCertificateTip(Object name) {
    return 'Android 不允许应用移除用户证书。请在“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除 $name。';
  }

  @override
  String get mitmCannotRemove => '无法移除';

  @override
  String get mitmRemoveSystemCertificateTip =>
      '证书由 root 模块“FlClash MITM CA”加入系统。请在 root 管理器中允许 FlClash 使用 root 后再试，或在其中移除该模块并重启手机。';

  @override
  String get mitmDecryptHost => '解密此主机';

  @override
  String mitmDecryptHostTip(Object host) {
    return '要把 $host 加入主机名列表吗？之后 FlClash 能读取发往它的内容，包括 Cookie 和密码。';
  }

  @override
  String get mitmClientRefusedCertificate => '客户端拒绝了证书。请安装证书；如果应用固定了证书，请排除此主机。';

  @override
  String get mitmExcludeHost => '排除解密';

  @override
  String mitmExcludeHostTip(Object host) {
    return '要把 -$host 加到主机名列表顶部吗？之后不再解密该主机。';
  }

  @override
  String get urlRewrite => 'URL 重写';

  @override
  String get headerRewrite => 'Header 重写';

  @override
  String get bodyRewrite => 'Body 重写';

  @override
  String get mapLocal => '本地映射';

  @override
  String get requestBodyMock => '请求体替换';

  @override
  String get clientSourceAddress => '客户端地址';

  @override
  String get skipVerifyHostname => '不校验证书的主机';

  @override
  String get mitmModules => '模块';

  @override
  String get mitmModule => '模块';

  @override
  String get mitmModuleInvalid =>
      '这不是 Surge 模块、Loon 插件、Quantumult X 片段或 Stash 覆写';

  @override
  String get arguments => '参数';

  @override
  String get mitmRoutingRules => '分流规则';

  @override
  String get mitmIgnoredLines => '忽略的行';

  @override
  String get mitmModuleRulesDesc => '先于配置自身的规则匹配。';

  @override
  String get mitmRequestRulesDesc =>
      'URL-REGEX 和 USER-AGENT 规则改作 URL 重写，HTTPS 只对主机名中的主机生效。';

  @override
  String mitmModuleSystemTip(Object system) {
    return '为 $system 编写，部分行可能不适用于本设备。';
  }

  @override
  String mitmModuleRequirementTip(Object requirement) {
    return '模块要求 $requirement，本设备不满足，可能无法按预期工作。';
  }

  @override
  String mitmExitModules(Object modules) {
    return '来自模块：$modules';
  }

  @override
  String get mitmModuleRiskTitle => '启用此模块？';

  @override
  String get mitmNetworkRisk => '启用时会覆盖下列网络设置。';

  @override
  String mitmSkipVerifyRisk(Object hosts) {
    return '开启后，将不再校验下列主机的服务器证书，冒充这些服务器的连接不会被发现：$hosts';
  }

  @override
  String mitmClientSourceRisk(Object addresses) {
    return '它只为这些客户端解密：$addresses。开启 TUN 时，本机应用经 TUN 地址连入 FlClash，可能因此不再解密。';
  }

  @override
  String get mitmClientSourceTunTip => '开启 TUN 时，需包含 TUN 地址才能解密本机应用。';

  @override
  String get mitmNetworkChanges => '网络设置';

  @override
  String mitmChangeReplace(Object values) {
    return '替换为 $values';
  }

  @override
  String mitmChangeInsert(Object values) {
    return '在前面添加 $values';
  }

  @override
  String mitmChangeAppend(Object values) {
    return '添加 $values';
  }

  @override
  String get mitmChangeOverridesYours => '会盖过你的设置';

  @override
  String mitmChangeReplacedBy(Object module) {
    return '已被模块 $module 覆盖';
  }

  @override
  String mitmSkipSection(Object section) {
    return '不支持 [$section] 段';
  }

  @override
  String get mitmSkipSetting => '不支持此设置';

  @override
  String get mitmSkipScriptType => '不支持此类脚本';

  @override
  String get mitmSkipRule => '不支持此规则类型';

  @override
  String get mitmSkipHttpRulePolicy =>
      'URL-REGEX 和 USER-AGENT 规则只能用 REJECT 类策略';

  @override
  String get mitmSkipFinalRule => '模块的规则排在最前面，兜底规则会盖住后面的所有规则';

  @override
  String get mitmSkipDeviceRule => '这类规则依赖 FlClash 读不到的设备或网络信息';

  @override
  String get mitmSkipRequirement => '这一行的使用条件在本设备上不满足';

  @override
  String get mitmSkipManagedCa => 'CA 证书由 FlClash 管理，模块不能更改';

  @override
  String get mitmSkipProxies => '模块不能修改节点和策略组';

  @override
  String get mitmSkipAppOnly => '这是原 App 独有的功能，FlClash 没有对应项';

  @override
  String get mitmSkipReflect => 'FlClash 不能把数据包原路弹回';

  @override
  String get mitmSkipConditional => '不支持条件重写';

  @override
  String get mitmSkipSkipVerifyAll => '不会对全部主机关闭证书校验';

  @override
  String get mitmSkipRelativeData => '此行引用的文件不是附件，请改用 URL 或添加为附件';

  @override
  String get mitmSkipNotDownloaded => '其文件尚未下载';

  @override
  String get mitmSkipUnreadable => '无法识别此行';

  @override
  String get mitmAddLocalFile => '添加本地文件';

  @override
  String get mitmNewModule => '新建模块';

  @override
  String get mitmAttachments => '附件';

  @override
  String get mitmAttachmentsDesc => '行内按文件名引用附件，如 script-path=a.js。';

  @override
  String mitmFileTooLarge(Object size) {
    return '文件大于 $size MB';
  }

  @override
  String get mitmSkipDisabled => '已被参数关闭';

  @override
  String get mitmSkipEvent => '不支持此事件';

  @override
  String get mitmRunScript => '立即运行';

  @override
  String get mitmScriptCron => '定时';

  @override
  String get mitmScriptEvent => '事件';

  @override
  String get mitmScriptGeneric => '通用';

  @override
  String get mitmExcluded => '排除';

  @override
  String get mitmScriptNoOutput => '脚本已运行完毕，没有输出';

  @override
  String get mitmScriptRiskTitle => '运行此模块的脚本？';

  @override
  String get mitmModulesTurnedOff => '模块已关闭';

  @override
  String mitmModuleTurnedOffDesc(Object name) {
    return '$name 的更新带来了你未同意过的脚本或网络改动';
  }

  @override
  String mitmModulesTurnedOffDesc(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模块的更新带来了你未同意过的脚本或网络改动',
    );
    return '$_temp0';
  }

  @override
  String get mitmScriptRisk =>
      '它的脚本能读取并修改所匹配主机的流量，包括 Cookie 和令牌，还能自行发送请求。只在信任其来源时开启。开启后，它之后的更新会直接生效。';

  @override
  String get mitmModuleUnreadableRisk => '无法读取模块文件，不清楚它会改动什么。只在信任其来源时开启。';

  @override
  String get skipServerCertVerify => '跳过服务器证书验证';

  @override
  String get blockQuic => '阻止 QUIC';

  @override
  String get http2 => 'HTTP/2';

  @override
  String get decryptUntrusted => '本机未信任时也解密';

  @override
  String invalidOfCount(Object invalid, Object total) {
    return '$total 条中 $invalid 条无效';
  }

  @override
  String get batchLineInputTip => '每行一项';

  @override
  String get downloadingUpdate => '正在下载更新';

  @override
  String get updateFailed => '更新失败';

  @override
  String get updateDownloadTest => '更新下载测试';

  @override
  String get liveStatusTest => '实时状态卡片测试';

  @override
  String get updateDownloadStarted => '已开始下载更新，可在首页查看进度';

  @override
  String get updateReady => '更新已就绪';

  @override
  String get updateReadyTip => '更新已下载，点击安装';

  @override
  String get stopUpdateDownloadTip => '要停止下载更新吗？';

  @override
  String get forceRestartCoreAsk => '强制重启核心？';

  @override
  String get forceRestartCoreAskDesc => '进行中的连接会断开';

  @override
  String get stopUpdateDownloadDesc => '已下载的部分会被删除';

  @override
  String get stopDownload => '停止';

  @override
  String get updateInstallFailed => '无法安装更新，可以前往发布页手动下载。';

  @override
  String get updateNotVerified => '下载的更新未通过校验。';

  @override
  String get updateRestartTip => 'FlClash 将关闭以安装更新，完成后自动重新打开。';

  @override
  String get updateDownloadFailed => '无法下载更新。';

  @override
  String get updateFileMissing => '未找到更新文件，请在发布页手动下载。';

  @override
  String get defaultNameserverDesc => '用于解析其他 DNS 服务器的域名，只能填写 IP 地址。';

  @override
  String get nameserverDesc =>
      '默认使用的 DNS 服务器，如 223.5.5.5、tls://1.1.1.1、https://dns.google/dns-query。';

  @override
  String get fallbackDesc => 'Nameserver 的结果被 Fallback 过滤判定为污染时，改用这些服务器的结果。';

  @override
  String get proxyServerNameserverDesc => '仅用于解析代理服务器的域名。';

  @override
  String get proxyServerNameserverPolicyDesc =>
      '匹配的代理服务器域名改用此处指定的 DNS 服务器，优先于 Proxy Server Nameserver。';

  @override
  String get directNameserverDesc => '用于解析直连连接的域名。';

  @override
  String get nameserverPolicyDesc =>
      '匹配的域名改用此处指定的 DNS 服务器，优先于 Nameserver 和 Fallback。';

  @override
  String get fakeipFilterDesc =>
      '这些域名不使用 Fake-IP，返回真实 IP；过滤模式为 whitelist 时则只有它们使用 Fake-IP。';

  @override
  String get fallbackFilterGeositeDesc => '属于这些 GeoSite 分类的域名直接使用 Fallback 解析。';

  @override
  String get fallbackFilterIpcidrDesc =>
      'Nameserver 返回这些网段内的 IP 时，改用 Fallback 的结果。';

  @override
  String get fallbackFilterDomainDesc => '这些域名直接使用 Fallback 解析。';

  @override
  String get liveStatus => '实时状态';

  @override
  String get coreStopped => '核心已停止';

  @override
  String get coreStoppedDesc => '应用与核心的连接已断开';

  @override
  String coreStoppedWithReason(Object reason) {
    return '应用与核心的连接已断开：$reason';
  }

  @override
  String mixedPortReset(Object value, Object port) {
    return '混合端口不能是 $value，已恢复为 $port';
  }

  @override
  String get restartCore => '重启核心';

  @override
  String get installUpdate => '安装更新';

  @override
  String liveStatusPosition(Object index, Object count) {
    return '第 $index 项，共 $count 项';
  }

  @override
  String get coreStarting => '正在启动核心';

  @override
  String get coreStartingDesc => '正在连接核心';

  @override
  String get coreRunning => '核心运行中';

  @override
  String get coreRunningDesc => '应用已连接到核心';

  @override
  String get forceRestartCore => '强制重启';

  @override
  String get vpnPermissionNotGranted =>
      '未获得 VPN 权限，VPN 没有启动。其他应用设为始终开启的 VPN 时也会如此。';

  @override
  String get vpnServiceStartFailed => 'VPN 服务无法启动。';

  @override
  String get requestPath => '路径';

  @override
  String get statusCode => '状态码';

  @override
  String get contentKind => '类型';

  @override
  String get httpRewritten => '已改写';

  @override
  String get httpAnswerReject => '拒绝';

  @override
  String get httpAnswerRedirect => '重定向';

  @override
  String get httpAnswerScript => '脚本响应';

  @override
  String get httpBodyText => '文本';

  @override
  String get httpBodyImage => '图片';

  @override
  String get regexReplace => '正则替换';

  @override
  String get owningConnection => '所属连接';

  @override
  String get selectHttpRequest => '选择一个请求';

  @override
  String get selectHttpRequestHint => '这里会显示它的请求、响应和耗时';

  @override
  String httpConditionShows(String count) {
    return '将筛出 $count 个请求';
  }

  @override
  String httpConditionValuesIn(String field) {
    return '当前请求里的$field';
  }

  @override
  String get httpConditionTip => '同一字段的条件满足其一即可，不同字段的都要满足。';

  @override
  String vAboutCannotOpen(Object url) {
    return '无法打开: $url';
  }

  @override
  String get vAboutChecking => '检查中…';

  @override
  String get vAboutContactSection => '联系与支持';

  @override
  String get vAboutCreditsBody =>
      '感谢 FlClash (chen08209)、Mihomo (Clash.Meta) 团队、sing-box 团队, 以及整个开源网络社区. Verstro 的网络能力建立在这些项目之上.';

  @override
  String get vAboutCreditsSection => '致谢';

  @override
  String get vAboutEmail => '邮件';

  @override
  String get vAboutOssBody =>
      'Verstro 客户端基于开源项目 FlClash (GPLv3) 衍生, 内核为 Mihomo / sing-box (均 GPLv3). 依据 GPLv3, 本客户端的完整源代码对外公开.';

  @override
  String get vAboutOssSection => '开源与许可';

  @override
  String get vAboutPrivacyBody =>
      'Verstro 使用邮箱发送账号验证、密码找回和支付通知。已登记设备使用应用专用标识符，以便管理设备。服务用量统计记录流量大小。更多信息见 Verstro 隐私政策。';

  @override
  String get vAboutPrivacySection => '隐私承诺';

  @override
  String get vAboutSlogan => '隐私优先的全球网络';

  @override
  String get vAboutSourceCode => '源代码与许可证';

  @override
  String get vAboutTelegramGroup => 'Telegram 社群';

  @override
  String get vAboutTitle => '关于 Verstro';

  @override
  String get vAboutVisitWebsite => '访问官网';

  @override
  String get vAboutWebsiteSection => '官网';

  @override
  String vAcctActiveDaysAgo(Object days) {
    return '$days 天前活跃';
  }

  @override
  String vAcctActiveHoursAgo(Object hours) {
    return '$hours 小时前活跃';
  }

  @override
  String get vAcctActiveJustNow => '刚刚活跃';

  @override
  String vAcctActiveMinutesAgo(Object minutes) {
    return '$minutes 分钟前活跃';
  }

  @override
  String get vAcctAgentCenter => '推广中心';

  @override
  String vAcctAgentEntrySubtitle(Object count) {
    return '邀请好友赚 30% 佣金 · 已邀请 $count 人';
  }

  @override
  String get vAcctAgentTierAgent => '认证分销伙伴';

  @override
  String get vAcctAgentTierMaster => '战略分销伙伴';

  @override
  String vAcctAgentWithdrawable(Object amount) {
    return '可提现 $amount';
  }

  @override
  String get vAcctBalanceSubtitle => '余额从优惠后应付里抵扣 · 待补款订单已收金额不计入可用余额';

  @override
  String vAcctBalanceTitle(Object amount) {
    return '可用余额  $amount';
  }

  @override
  String get vAcctBootFailed => '启动失败';

  @override
  String vAcctBootFailedWithError(Object error) {
    return '启动失败: $error';
  }

  @override
  String get vAcctBuyPlan => '购买套餐';

  @override
  String get vAcctCheckingSubscription => '查询订阅状态...';

  @override
  String get vAcctCopySubscriptionUrl => '复制订阅链接';

  @override
  String vAcctDaysLater(Object days) {
    return '$days 天后';
  }

  @override
  String get vAcctDevicesEntrySubtitle => '管理已登录的设备';

  @override
  String get vAcctDevicesLimitHint => '超出设备上限时, 登录新设备会自动登出最早活跃的那台';

  @override
  String vAcctDevicesRegistered(Object count, Object max) {
    return '已登记 $count / $max 台';
  }

  @override
  String vAcctDevicesRegisteredNoMax(Object count) {
    return '已登记 $count 台';
  }

  @override
  String get vAcctDevicesUnavailable => '设备列表暂不可用';

  @override
  String get vAcctEmailUnverified => '邮箱未验证 (找回密码用)';

  @override
  String get vAcctEmailVerified => '邮箱已验证';

  @override
  String get vAcctExpired => '已过期';

  @override
  String vAcctExpiresOn(Object date) {
    return '到期 $date';
  }

  @override
  String get vAcctGrantActive => '活跃中';

  @override
  String get vAcctGrantExhausted => '已用尽';

  @override
  String vAcctHoursLater(Object hours) {
    return '$hours 小时后';
  }

  @override
  String get vAcctLogout => '登出';

  @override
  String get vAcctLogoutDevice => '登出此设备';

  @override
  String vAcctLogoutDeviceContent(Object name) {
    return '\"$name\" 将被移除, 需重新登录才能继续使用 Verstro.';
  }

  @override
  String get vAcctLogoutDeviceTitle => '登出此设备?';

  @override
  String vAcctLogoutFailed(Object error) {
    return '登出失败: $error';
  }

  @override
  String vAcctMinutesLater(Object minutes) {
    return '$minutes 分钟后';
  }

  @override
  String get vAcctMultiPlanBadge => '多套餐';

  @override
  String get vAcctMyDevices => '我的设备';

  @override
  String get vAcctNoDevices => '暂无登记设备';

  @override
  String get vAcctNoOrders => '暂无订单';

  @override
  String get vAcctNoSubscription => '暂无订阅';

  @override
  String get vAcctNoSubscriptionDesc => '购买套餐后即可使用 Verstro VPN.';

  @override
  String get vAcctOrderFailed => '失败';

  @override
  String get vAcctOrderHistory => '订单历史';

  @override
  String get vAcctOrderHistorySubtitle => '查看历史订单与付款记录';

  @override
  String get vAcctOrderPaid => '已支付';

  @override
  String get vAcctOrderPayCredit => '余额';

  @override
  String get vAcctOrderPayNew => '新支付';

  @override
  String get vAcctOrderWaiting => '等待付款';

  @override
  String vAcctOrdersQueryFailed(Object error) {
    return '订单查询失败: $error';
  }

  @override
  String get vAcctPageTitle => '我的账号';

  @override
  String get vAcctPlanDetails => '套餐明细';

  @override
  String get vAcctPlanLabel => '套餐';

  @override
  String get vAcctPlanPremiumMonthly => '专业·月付';

  @override
  String get vAcctPlanPremiumQuarterly => '专业·季付';

  @override
  String get vAcctPlanPremiumYearly => '专业·年付';

  @override
  String get vAcctPlanStandardMonthly => '标准·月付';

  @override
  String get vAcctPlanStandardQuarterly => '标准·季付';

  @override
  String get vAcctPlanStandardYearly => '标准·年付';

  @override
  String get vAcctRefresh => '刷新';

  @override
  String vAcctRemainingBytes(Object amount) {
    return '剩余 $amount';
  }

  @override
  String get vAcctRemainingLabel => '剩余';

  @override
  String get vAcctRenewUpgrade => '续费 / 升级套餐';

  @override
  String get vAcctRepurchase => '重新购买';

  @override
  String get vAcctRetry => '重试';

  @override
  String get vAcctSubActive => '订阅有效中';

  @override
  String get vAcctSubExpired => '订阅已过期';

  @override
  String get vAcctSubQueryFailed => '订阅状态查询失败';

  @override
  String get vAcctSubQueryFailedTitle => '订阅查询失败';

  @override
  String get vAcctSubscriptionUrlCopied => '已复制订阅链接';

  @override
  String get vAcctSubscriptionUrlDesc =>
      '可复制到 Shadowrocket 等第三方客户端导入使用 (例如 iOS 设备).';

  @override
  String get vAcctSubscriptionUrlLabel => '订阅链接';

  @override
  String get vAcctTapToContinuePayment => '点击继续付款';

  @override
  String get vAcctTapToReorder => '点击重新下单';

  @override
  String get vAcctThisDevice => '本机';

  @override
  String get vAcctTotalRemainingLabel => '总剩余';

  @override
  String get vAcctTrafficLimitLabel => '流量上限';

  @override
  String get vAcctTrafficNearLimit => '流量即将用尽, 建议升级套餐';

  @override
  String get vAcctTrafficUsage => '流量使用';

  @override
  String get vAcctTryLater => '稍后再试';

  @override
  String get vAcctUnknownDevice => '未知设备';

  @override
  String vAcctVerifyCodeSentDesc(Object email) {
    return '验证码已发送到 $email（含垃圾箱）。输入 6 位验证码完成验证。';
  }

  @override
  String get vAcctVerifyEmailTitle => '验证邮箱';

  @override
  String vAgentAvailable(Object amount) {
    return '可提现 $amount';
  }

  @override
  String get vAgentChangePrice => '改价';

  @override
  String get vAgentCopyInviteCode => '复制邀请码';

  @override
  String get vAgentCopyShareText => '复制分享文案';

  @override
  String get vAgentCopyTxid => '复制 txid';

  @override
  String vAgentDestLine(Object dest) {
    return '到账地址 $dest';
  }

  @override
  String get vAgentInviteCode => '邀请码';

  @override
  String get vAgentInviteCodeCopied => '已复制邀请码';

  @override
  String vAgentInvitedCount(Object count) {
    return '已邀请 $count 人';
  }

  @override
  String get vAgentLoadFailed => '加载失败';

  @override
  String get vAgentNextStep => '下一步';

  @override
  String get vAgentOpenBrowserFailed => '无法打开浏览器, 请手动到 tronscan.org 查询该交易';

  @override
  String vAgentPaid(Object amount) {
    return '已打款 $amount';
  }

  @override
  String get vAgentPanelTitle => '推广中心';

  @override
  String get vAgentPayoutAddrInvalid => '请输入有效 TRC20 地址';

  @override
  String get vAgentPayoutAddrLabel => 'TRC20 地址 (T 开头, 34 位)';

  @override
  String vAgentPayoutBelowMin(Object min) {
    return '可提现余额不足，最低提现额为 $min';
  }

  @override
  String get vAgentPayoutButton => '提现到 TRC20';

  @override
  String get vAgentPayoutConfirm => '确认提现';

  @override
  String vAgentPayoutConfirmContent(Object amount, Object dest) {
    return '提现金额：$amount\n收款地址（TRC20）：\n$dest\n\n提交后由人工打款，通常 24 小时内到账，最迟不超过 3 个工作日。链上手续费由平台承担，到账金额即为申请金额。\n\n请仔细核对地址：提交后不可修改，转入错误地址将无法找回。';
  }

  @override
  String get vAgentPayoutDialogTitle => '提现到 TRC20 地址';

  @override
  String get vAgentPayoutFailed => '提现失败，请重试';

  @override
  String get vAgentPayoutGuardProcessing => '有一笔提现正在处理中，完成后可再次发起';

  @override
  String get vAgentPayoutHistory => '提现记录';

  @override
  String get vAgentPayoutInProgress => '已有一笔提现正在处理中，完成后才能再次发起';

  @override
  String get vAgentPayoutInvalidDest => '收款地址无效，请检查 TRC20 地址';

  @override
  String get vAgentPayoutRefundedDesc => '打款未成功，金额已退回可提现余额';

  @override
  String get vAgentPayoutSubmitted => '提现申请已提交，等待人工打款（通常 24 小时内）';

  @override
  String get vAgentPayoutThinkAgain => '再想想';

  @override
  String vAgentPayoutThreshold(Object min, Object current) {
    return '满 $min 可提现 (当前 $current)';
  }

  @override
  String vAgentPending(Object amount) {
    return '待成熟 $amount（14 天成熟期）';
  }

  @override
  String get vAgentPlanPricing => '套餐定价';

  @override
  String vAgentPlanTitle(Object planId) {
    return '套餐 $planId';
  }

  @override
  String vAgentPlatformFloorLine(Object list, Object floor) {
    return '平台价 $list · 你的拿货价 $floor';
  }

  @override
  String vAgentMinimumSaleLine(Object price) {
    return '最低可售价 $price';
  }

  @override
  String get vAgentPriceLabel => '售价 (USD)';

  @override
  String get vAgentPriceNotNumber => '请输入数字';

  @override
  String vAgentPriceOutOfRange(Object floor, Object list) {
    return '须在 $floor ~ $list 之间';
  }

  @override
  String vAgentPriceRangeHint(Object floor, Object list) {
    return '可用区间 $floor ~ $list (只许折扣)';
  }

  @override
  String get vAgentPriceSetFailed => '设价失败，请重试';

  @override
  String vAgentPriceSetSuccess(Object planId, Object price) {
    return '已设 $planId 售价 $price';
  }

  @override
  String vAgentPriceUnset(Object list) {
    return '未设 (按平台价 $list 收)';
  }

  @override
  String vAgentProcessing(Object amount) {
    return '处理中 $amount（人工打款中）';
  }

  @override
  String get vAgentRetry => '重试';

  @override
  String vAgentSetPriceTitle(Object planId) {
    return '设 $planId 售价';
  }

  @override
  String get vAgentSharePoster => '分享海报';

  @override
  String vAgentShareText(Object code, Object url) {
    return '用我的邀请码 $code 注册 Verstro，首次购买你也有奖励！下载：$url';
  }

  @override
  String get vAgentShareTextCopied => '分享文案已复制';

  @override
  String get vAgentStatusProcessing => '人工打款中';

  @override
  String get vAgentStatusRefunded => '已退回';

  @override
  String get vAgentStatusSent => '已打款';

  @override
  String vAgentSubAgentLine(Object count, Object amount) {
    return '下线 $count 人 · override 可提 $amount';
  }

  @override
  String get vAgentTierMaster => '战略分销伙伴';

  @override
  String get vAgentTierPromoter => '推广员';

  @override
  String get vAgentTierReseller => '认证分销伙伴';

  @override
  String get vPartnerCertifiedAffiliate => '认证联盟伙伴';

  @override
  String get vPartnerCertifiedReseller => '认证分销伙伴';

  @override
  String get vPartnerStrategicDistributor => '战略分销伙伴';

  @override
  String get vPartnerVerified => 'Verstro 平台认证';

  @override
  String vPartnerAuthorizationCode(Object code) {
    return '授权编号 $code';
  }

  @override
  String get vPartnerNonExclusive => '标准合作默认为非独家';

  @override
  String get vAgentTxidCopied => '已复制 txid';

  @override
  String get vAgentViewOnTronScan => '在 TronScan 查看';

  @override
  String get vAgentWalletTitle => '佣金钱包';

  @override
  String vAgentYourPriceLine(Object price, Object earn) {
    return '你的售价 $price · 每单赚 $earn';
  }

  @override
  String get vApiBadRequest => '请求参数错误';

  @override
  String get vApiConflict => '操作冲突';

  @override
  String vApiConnectFailed(Object detail) {
    return '连不上后端：$detail';
  }

  @override
  String get vApiEmailTaken => '该邮箱已注册';

  @override
  String get vApiForbidden => '无权限';

  @override
  String get vApiInvalidCredentials => '邮箱或密码错误';

  @override
  String get vApiNoActiveBackend => '所有备用域名都无法连接，检查网络';

  @override
  String get vApiNotFound => '资源不存在';

  @override
  String get vApiNotLoggedIn => '未登录或会话过期';

  @override
  String get vApiRequestCancelled => '请求已取消';

  @override
  String get vApiRequestTimeout => '请求超时，检查网络或 VPN';

  @override
  String get vApiServerError => '服务端错误，请稍后重试';

  @override
  String vApiServerErrorStatus(Object status) {
    return '服务端错误 ($status)';
  }

  @override
  String vApiTlsCertError(Object detail) {
    return 'TLS 证书错误：$detail';
  }

  @override
  String get vApiTokenExpired => '登录会话已过期，请重新登录';

  @override
  String get vApiTokenInvalid => '登录凭证无效';

  @override
  String get vApiUnauthorized => '未授权';

  @override
  String vApiUnexpectedResponseType(Object type) {
    return '意料外的响应类型：$type';
  }

  @override
  String vApiUnexpectedStatus(Object status) {
    return '意料外状态码 $status';
  }

  @override
  String get vAppCountryAu => '澳大利亚';

  @override
  String get vAppCountryCa => '加拿大';

  @override
  String get vAppCountryCn => '中国';

  @override
  String get vAppCountryDe => '德国';

  @override
  String get vAppCountryFr => '法国';

  @override
  String get vAppCountryGb => '英国';

  @override
  String get vAppCountryHk => '香港';

  @override
  String get vAppCountryId => '印尼';

  @override
  String get vAppCountryIn => '印度';

  @override
  String get vAppCountryJp => '日本';

  @override
  String get vAppCountryKr => '韩国';

  @override
  String get vAppCountryMo => '澳门';

  @override
  String get vAppCountryMy => '马来西亚';

  @override
  String get vAppCountryNl => '荷兰';

  @override
  String get vAppCountryPh => '菲律宾';

  @override
  String get vAppCountryRu => '俄罗斯';

  @override
  String get vAppCountrySg => '新加坡';

  @override
  String get vAppCountryTh => '泰国';

  @override
  String get vAppCountryTr => '土耳其';

  @override
  String get vAppCountryTw => '台湾';

  @override
  String get vAppCountryUs => '美国';

  @override
  String get vAppCountryVn => '越南';

  @override
  String get vAppLogout => '退出登录';

  @override
  String get vAppLogoutConfirm => '确定要退出当前账号吗？';

  @override
  String get vAppModeGlobal => '全局代理';

  @override
  String get vAppModeRule => '智能分流';

  @override
  String get vAppProfilesSyncingTip => '正在同步订阅…若长时间为空，请到「账户」页下拉刷新或重新登录';

  @override
  String get vAppShareSubtitle => '邀请好友，你我都有奖励';

  @override
  String get vAppShareTitle => '分享 Verstro';

  @override
  String get vAuthBackToLogin => '返回登录';

  @override
  String get vAuthCodeHint => '6 位数字';

  @override
  String get vAuthCodeLabel => '验证码';

  @override
  String get vAuthCodeRequired => '请输入验证码';

  @override
  String get vAuthCodeResent => '验证码已重新发送, 请查收邮箱';

  @override
  String get vAuthCodeSent => '验证码已发送, 请查收邮箱';

  @override
  String get vAuthConfirmNewPasswordLabel => '确认新密码';

  @override
  String get vAuthConfirmNewPasswordRequired => '请再次输入新密码';

  @override
  String get vAuthConfirmPasswordLabel => '确认密码';

  @override
  String get vAuthConfirmPasswordRequired => '请再次输入密码';

  @override
  String get vAuthEmailInvalid => '邮箱格式不对';

  @override
  String get vAuthEmailLabel => '邮箱';

  @override
  String get vAuthEmailRequired => '请填邮箱';

  @override
  String get vAuthEmailVerified => '邮箱已验证 ✓';

  @override
  String get vAuthForgotIntro => '输入你的注册邮箱, 我们会发送 6 位验证码（10 分钟内有效）.';

  @override
  String get vAuthForgotPasswordLink => '忘记密码?';

  @override
  String get vAuthForgotPasswordTitle => '忘记密码';

  @override
  String get vAuthGoToLogin => '已有账号? 直接登录';

  @override
  String get vAuthGoToRegister => '没有账号? 立即注册';

  @override
  String get vAuthLoginButton => '登录';

  @override
  String vAuthLoginFailed(Object error) {
    return '登录失败: $error';
  }

  @override
  String get vAuthLoginTitle => '登录 Verstro';

  @override
  String get vAuthNewPasswordLabelMin8 => '新密码 (≥ 8 位)';

  @override
  String get vAuthNewPasswordRequired => '请填新密码';

  @override
  String get vAuthPasswordLabelMin6 => '密码 (≥ 6 位)';

  @override
  String get vAuthPasswordMin6 => '密码至少 6 位';

  @override
  String get vAuthPasswordMin8 => '密码至少 8 位';

  @override
  String get vAuthPasswordMismatch => '两次密码不一致';

  @override
  String get vAuthPasswordRequired => '请填密码';

  @override
  String get vAuthPasswordResetDone => '密码已重置';

  @override
  String get vAuthReferralCodeLabel => '推荐码（可选）';

  @override
  String get vAuthRegisterButton => '注册';

  @override
  String vAuthRegisterFailed(Object error) {
    return '注册失败: $error';
  }

  @override
  String get vAuthRegisterIntro => '免费注册. 邮箱仅用于找回密码 + 支付通知, 不强制验证.';

  @override
  String get vAuthRegisterTitle => '注册 Verstro';

  @override
  String get vAuthResendCodeButton => '重新发送验证码';

  @override
  String get vAuthResendCodeLink => '没收到? 重新发送验证码';

  @override
  String vAuthResendCooldown(Object seconds) {
    return '重新发送（$seconds s）';
  }

  @override
  String get vAuthResetFailedNetwork => '重置失败, 请检查网络后重试';

  @override
  String vAuthResetIntro(Object email) {
    return '验证码已发送到 $email（含垃圾箱）。\n输入 6 位验证码并设置新密码.';
  }

  @override
  String get vAuthResetPasswordTitle => '重置密码';

  @override
  String get vAuthResetSuccessDesc => '即将跳回登录页, 请用新密码登录.';

  @override
  String get vAuthResetSuccessTitle => '重置成功';

  @override
  String get vAuthSendCodeButton => '发送验证码';

  @override
  String get vAuthSendFailedNetwork => '发送失败, 请检查网络或稍后重试';

  @override
  String get vAuthSendFailedRetry => '发送失败, 请稍后重试';

  @override
  String get vAuthVerifyButton => '验证';

  @override
  String get vAuthVerifyFailedNetwork => '验证失败, 请检查网络后重试';

  @override
  String get vClaimActivated => '付款已确认，权益可能已生效、排队或配置处理中，请刷新权益核实。';

  @override
  String vClaimActivatedOverpay(Object amount) {
    return '付款已确认，请刷新权益核实生效状态。多付的 $amount 已存入账户余额。';
  }

  @override
  String get vClaimAlreadyProcessed =>
      '该交易此前已处理，不能重复使用。若需核对，请将订单号和 TXID 私下发送至 feedback@verstro.com；不要发送密码、验证码、私钥或助记词。';

  @override
  String vClaimCreditedExpired(Object amount) {
    return '该订单已过期，但我们收到了这笔转账。$amount 已全额存入账户余额。请重新下单——余额自动抵扣，足额立即开通。';
  }

  @override
  String vClaimCreditedNoShortfall(Object amount) {
    return '$amount 已存入账户余额。请重新下单——余额自动抵扣。';
  }

  @override
  String vClaimCreditedUnderpay(Object amount, Object shortfall) {
    return '到账金额少于应付。$amount 已全额存入账户余额，原订单已作废。请重新下单——余额自动抵扣，只需补付差额 $shortfall。';
  }

  @override
  String get vClaimMatchedOtherOrder =>
      '该交易已匹配到另一笔订单。若你没有其他订单，请将订单号和 TXID 私下发送至 feedback@verstro.com 核对；不要发送密码、验证码、私钥或助记词。';

  @override
  String get vClaimRejectedManual =>
      '该交易需要人工确认。请将订单号、注册邮箱和 TXID 私下发送至 feedback@verstro.com；不要发送密码、验证码、私钥或助记词。';

  @override
  String get vClaimVerifyFailed =>
      '暂时无法验证此交易，请稍后重试；无需重复付款。若持续失败，可在 @verstro_chat 公开群仅提供平台、版本、错误文字和发生时间。';

  @override
  String get vClaimNotFound => '链上尚未找到该交易，请核对 TXID 与网络后重试；无需重复付款。';

  @override
  String vClaimPartiallyPaid(Object amount, Object count, Object remaining) {
    return '已通过 $count 笔付款累计收到 $amount，尚需补付 $remaining。请向本订单收款地址补付差额并继续提交 TXID。';
  }

  @override
  String get vClaimPendingConfirmation => '交易尚未完成链上确认，请等待确认后重试；无需重复付款。';

  @override
  String get vClaimProviderUnavailable => '链上查询服务暂不可用，请稍后重试；无需重复付款。';

  @override
  String vClaimSplitPaymentCompleted(Object count) {
    return '已通过 $count 笔付款完成支付，请刷新权益核实生效状态。';
  }

  @override
  String vClaimSplitPaymentCredit(Object amount) {
    return '超额的 $amount 已存入账户余额，下次购买自动抵扣。';
  }

  @override
  String get vClaimUnsupportedTransfer => '该交易不是可识别的 USDT TRC20 转账，无法用于此订单。';

  @override
  String vClaimWrongRecipient(Object recipient) {
    return '该交易的实际收款地址为 $recipient，与订单不符；请核对转账记录，勿重复付款。';
  }

  @override
  String get vPayAddressCopied => '收款地址已复制';

  @override
  String get vPayAmountCopied => '金额已复制 (注意保留小数位)';

  @override
  String get vPayAmountMismatchNote =>
      '多 0.01 或少 0.01 都无法自动匹配, 请检查钱包「金额」字段是否一致到小数点后 2 位.';

  @override
  String vPayAmountMismatchNoteWithBase(Object basePrice) {
    return '套餐基价 \$$basePrice + 防冲突尾数. 多 0.01 或少 0.01 都无法自动匹配, 请检查钱包「金额」字段是否一致到小数点后 2 位.';
  }

  @override
  String get vPayAntiCollisionSuffixLabel => '防冲突尾数';

  @override
  String get vPayBackToHome => '回到主页';

  @override
  String get vPayBackToReorder => '返回重新下单';

  @override
  String get vPayBasePriceLabel => '原价';

  @override
  String get vPayConversionBasePriceLabel => '折价抵扣后金额（优惠前）';

  @override
  String get vPayClaimInstruction =>
      '从 imToken / TronLink 等钱包复制刚才转账的 tx hash 粘贴到下方:';

  @override
  String get vPayClaimNote =>
      '提交后客户端按链上结构化结果处理：未确认时按提示等待；部分到账可继续补付并提交下一笔 TXID；完成后自动刷新订单和订阅。';

  @override
  String get vPayContactSupport => '用户交流群（公开）';

  @override
  String get vPayContinuePaymentWithHash => '继续提交补款 TXID';

  @override
  String vPayRetryInSeconds(Object seconds) {
    return '$seconds 秒后可重试';
  }

  @override
  String get vPayCopyAddress => '复制地址';

  @override
  String get vPayCopyAmount => '复制金额';

  @override
  String get vPayCountdownExpired => '已过期';

  @override
  String get vPayCouponDiscountLabel => '优惠码';

  @override
  String get vPayCreditAppliedLabel => '余额抵扣';

  @override
  String get vPayExactAmountWarning => '请精确转账以下金额';

  @override
  String get vPayExpiredClaimHint => '已转账但没到账？提交交易号后，到账金额将自动存入你的账户余额。';

  @override
  String get vPayFeeWarningBody =>
      '交易所提币会额外收取网络手续费（TRC20 常见约 1 USDT）并从提币数量中扣除，实际到账会比填写的少，导致无法自动匹配。推荐用自己的钱包直接转账（imToken / TronLink）；必须用交易所时，提币数量 = 应付金额 + 手续费，确保「到账数量」恰好等于应付金额。错额付款请提交 TXID：多付会开通并把多付部分存入账户余额；少付则到账金额全额存入余额，重新下单时自动抵扣。';

  @override
  String get vPayFeeWarningTitle => '用交易所提币付款？注意手续费';

  @override
  String get vPayIHavePaid => '我已付款';

  @override
  String get vPayIHavePaidSubmitTx => '我已付款（提交交易号）';

  @override
  String get vPayIHavePaidWithHash => '我已付款 (输入 tx hash 立即验证)';

  @override
  String vPayOrderExpiredDesc(Object id) {
    return '订单 #$id 在 24 小时内未收到付款, 已自动作废.';
  }

  @override
  String get vPayOrderExpiredTitle => '订单已过期';

  @override
  String get vPayOrderFooterNote =>
      '订单 24h 内未付款自动作废. 24h 内付款后, backend 30s 内自动匹配; 点「我已付款」可立即触发匹配.';

  @override
  String vPayOrderNumber(Object id) {
    return '订单 #$id';
  }

  @override
  String vPayOrderTitle(Object plan, Object id) {
    return '$plan 订单 #$id';
  }

  @override
  String get vPayPaymentConfirmed => '付款已确认';

  @override
  String get vPayPlanMonthly => '月付';

  @override
  String get vPayPlanQuarterly => '季付';

  @override
  String get vPayPlanYearly => '年付';

  @override
  String get vPayReorderWithCredit => '重新下单（余额自动抵扣）';

  @override
  String get vPayStatusChecking => '查询订单状态...';

  @override
  String get vPayStatusQueryFailed => '查询失败, 继续轮询';

  @override
  String get vPayStatusWaiting => '⏳ 等待付款 ... (5 秒自动刷新)';

  @override
  String vPaySubmitFailed(Object error) {
    return '提交失败: $error';
  }

  @override
  String get vPaySubmitVerify => '提交验证';

  @override
  String get vPaySubscriptionActivated => '付款结果';

  @override
  String get vPayTelegramNotInstalled => '无法打开 Telegram；用户交流群：@verstro_chat';

  @override
  String get vPayTronAddressTitle => 'Tron USDT 地址';

  @override
  String get vPayTxHashHint => '64 字符 hex, 形如 abc1234...';

  @override
  String get vPayTxHashLengthError => 'tx hash 长度异常 (应 64 字符)';

  @override
  String vPlanAccountEmail(Object email) {
    return '账号: $email';
  }

  @override
  String get vPlanBadgeBestValue => '最划算';

  @override
  String get vPlanBadgeRecommended => '推荐';

  @override
  String get vPlanCouponLabel => '优惠码（可选）';

  @override
  String vPlanCreateOrderFailed(Object error) {
    return '创建订单失败: $error';
  }

  @override
  String vPlanDurationDays(Object days) {
    return '$days 天有效';
  }

  @override
  String get vPlanFeatureAutoNode => '自动选最快节点';

  @override
  String get vPlanFeaturePremiumNodes => '可手动选国家 / 节点 · 含加速节点';

  @override
  String vPlanLoadFailed(Object error) {
    return '加载套餐失败: $error';
  }

  @override
  String get vPlanLogout => '登出';

  @override
  String vPlanMaxDevices(Object count) {
    return '$count 台设备同时在线';
  }

  @override
  String get vPlanMultiDevices => '多设备同时使用';

  @override
  String get vPlanNameTrial => '试用';

  @override
  String get vPlanPaymentMethodNote =>
      '支付方式: USDT-TRC20\n收款由 Verstro 自建链上接收, 不经过第三方托管';

  @override
  String vPlanPerMonthHint(Object price) {
    return '约 \$$price / 月';
  }

  @override
  String get vPlanPartnerPriceLabel => '合作伙伴专属价';

  @override
  String get vPlanPriceChanged => '套餐价格已更新，请查看新价格并重新确认';

  @override
  String get vPlanPickThis => '选择此套餐';

  @override
  String get vPlanPickTitle => '选择套餐';

  @override
  String get vPlanRetry => '重试';

  @override
  String get vPlanTelegramSupport => 'Telegram 社群支持';

  @override
  String get vPlanTierPremium => '专业套餐';

  @override
  String get vPlanTierPremiumDesc => '可手动选国家 / 节点 · 含低延迟加速节点 · 更多设备';

  @override
  String get vPlanTierStandard => '标准套餐';

  @override
  String get vPlanTierStandardDesc => '自动选最快节点 · 够用够快';

  @override
  String vPlanTraffic(Object amount) {
    return '$amount 流量';
  }

  @override
  String get vShareCodeLoadFailed => '邀请码加载失败';

  @override
  String vShareCopyBrief(Object trial, Object invite, Object url) {
    return 'Verstro 隐私优先的跨平台网络工具：Android 与桌面端提供客户端，iOS 可按教程导入兼容第三方客户端。$trial$invite$url';
  }

  @override
  String get vShareCopyButton => '复制文案';

  @override
  String vShareCopyDev(Object trial, Object invite, Object url) {
    return '终端、Docker、Git 不读取系统代理？Verstro 桌面端开启 TUN 后，可在系统网络层覆盖更多应用；实际覆盖受系统、应用、规则与网络环境影响。客户端 GPLv3 开源可审计。$trial$invite$url';
  }

  @override
  String vShareCopyGeneral(Object trial, Object invite, Object url) {
    return '我在用 Verstro —— 隐私优先的跨平台网络工具。Android 与桌面端提供客户端，iOS 可按教程导入兼容第三方客户端；实际体验受系统和网络环境影响。客户端 GPLv3 开源可审计。$trial$invite下载：$url';
  }

  @override
  String get vShareCopyTitle => '分享文案';

  @override
  String get vShareGenerating => '正在生成…';

  @override
  String vShareInviteBoth(Object prefix, Object amount) {
    return '$prefix，首购后你我各得 $amount 抵扣。';
  }

  @override
  String vShareInvitePlain(Object prefix) {
    return '$prefix。';
  }

  @override
  String vShareInvitePrefix(Object code) {
    return '注册时填我的邀请码 $code';
  }

  @override
  String vShareInvitePrefixBrief(Object code) {
    return '注册填邀请码 $code';
  }

  @override
  String vShareInviteReferee(Object prefix, Object amount) {
    return '$prefix，首购后可得 $amount 抵扣。';
  }

  @override
  String get vSharePageTitle => '分享 Verstro';

  @override
  String get vSharePosterFeat1Desc => '覆盖更多不读系统代理的应用';

  @override
  String get vSharePosterFeat1Label => '系统级 TUN';

  @override
  String get vSharePosterFeat2Desc => '支持自动选择，体验受网络影响';

  @override
  String get vSharePosterFeat2Label => '多地节点';

  @override
  String get vSharePosterFeat3Desc => '不记录连接内容与访问目标';

  @override
  String get vSharePosterFeat3Label => '隐私优先';

  @override
  String get vSharePosterFeat4Label => '多平台';

  @override
  String get vSharePosterFileName => 'Verstro-邀请海报.png';

  @override
  String get vSharePosterFooter => '客户端 GPLv3 开源 · 行为可审计';

  @override
  String get vSharePosterGenFailed => '生成图片失败，请重试';

  @override
  String get vSharePosterGetVerstro => '获取 Verstro';

  @override
  String get vSharePosterHeadline => '跨应用网络连接';

  @override
  String get vSharePosterNotReady => '海报尚未就绪，请稍后再试';

  @override
  String vSharePosterRewardBoth(Object amount) {
    return '填码注册 · 首购后你我各得 $amount';
  }

  @override
  String get vSharePosterRewardNone => '注册时填写此邀请码';

  @override
  String vSharePosterRewardReferee(Object amount) {
    return '填码注册 · 首购得 $amount 抵扣';
  }

  @override
  String get vSharePosterSaved => '海报已保存';

  @override
  String get vSharePosterScanHint => '扫码下载';

  @override
  String get vSharePosterScanSite => '扫码访问官网，下载客户端';

  @override
  String get vSharePosterSubline => '系统级 TUN · 覆盖范围受环境影响';

  @override
  String get vSharePosterTagline => '隐私优先的全球网络';

  @override
  String vSharePosterTrialDays(Object days) {
    return '免费试用 $days 天';
  }

  @override
  String get vSharePosterTrialGeneric => '支持免费试用';

  @override
  String vSharePosterTrialLine(Object trial, Object gb) {
    return '新用户$trial$gb';
  }

  @override
  String get vShareSaveCanceled => '已取消保存';

  @override
  String get vShareSaveFailed => '保存失败，请重试';

  @override
  String get vShareSaveImage => '保存图片';

  @override
  String get vShareStyleBrief => '简洁';

  @override
  String get vShareStyleDeveloper => '开发者向';

  @override
  String get vShareStyleGeneral => '通用';

  @override
  String get vShareTrialGeneral => '新用户可免费试用。';

  @override
  String vShareTrialGeneralDays(Object days) {
    return '新用户可免费试用 $days 天。';
  }

  @override
  String get vShareTrialShort => '可免费试用。';

  @override
  String get vTrialActivated => '试用已开通！';

  @override
  String get vTrialActivating => '试用正在开通，完成后将进入首页。请稍候或点右上角刷新。';

  @override
  String get vTrialClaimFailed => '领取失败，请重试';

  @override
  String get vTrialClaimNow => '立即领取';

  @override
  String vTrialSpec(Object days, Object gb) {
    return '$days 天 · ${gb}GB 流量';
  }

  @override
  String get vTrialTitle => '免费试用';

  @override
  String vTrialVerifyEmailHint(Object days) {
    return '验证邮箱后可领取 $days 天免费试用（输入邮件里的 6 位验证码）';
  }

  @override
  String get vUpdAlreadyLatest => '已是最新版本';

  @override
  String get vUpdChecksumFailed => '完整性校验失败(sha256 不匹配), 已丢弃下载';

  @override
  String vUpdDownloadFailed(Object error) {
    return '下载失败: $error';
  }

  @override
  String vUpdDownloadingProgress(Object percent) {
    return '下载中 $percent%';
  }

  @override
  String get vUpdExitApp => '退出应用';

  @override
  String get vUpdForceDesc => '当前版本已不再受支持, 请更新后继续使用.';

  @override
  String vUpdForceTitle(Object version) {
    return '需要更新到 v$version';
  }

  @override
  String get vUpdIgnoreThisVersion => '忽略此版本';

  @override
  String vUpdInstallLaunchFailed(Object error) {
    return '调起安装失败: $error';
  }

  @override
  String get vUpdLater => '稍后';

  @override
  String vUpdNewVersionTitle(Object version) {
    return '发现新版本 v$version';
  }

  @override
  String get vUpdNoMatchingPackage => '未找到适配当前设备的安装包';

  @override
  String vUpdUpdateFailed(Object error) {
    return '更新失败: $error';
  }

  @override
  String get vUpdUpdateNow => '立即更新';

  @override
  String get vErrCodeExpired => '验证码已过期，请重新获取';

  @override
  String get vErrCodeLocked => '尝试次数过多，请重新获取验证码';

  @override
  String get vErrDuplicateCode => '优惠码已存在';

  @override
  String get vErrEmailUnverified => '请先验证邮箱再领取试用';

  @override
  String get vErrSubExpired => '订阅已过期';

  @override
  String get vErrHasSubscription => '已有订阅，无需试用';

  @override
  String get vErrInvalidCode => '验证码错误或已失效';

  @override
  String get vErrInvalidDest => '收款地址需为有效 TRC20 地址';

  @override
  String get vErrInvalidPlan => '套餐不存在';

  @override
  String get vErrInvalidReferralCode => '推荐码无效，请检查后重试';

  @override
  String get vErrInvalidTxHash => '交易号长度异常';

  @override
  String get vErrMissingCode => '请输入验证码';

  @override
  String get vErrNoSubscription => '无订阅';

  @override
  String get vErrProvisionFailed => '试用开通失败，请重试';

  @override
  String get vErrSubProxyDisabled => '订阅代理未启用，暂无可重置的链接';

  @override
  String get vErrTokenUsed => '链接已使用';

  @override
  String get vErrTrialClaimed => '已领取过试用';

  @override
  String get vErrTrialDisabled => '试用未开放';

  @override
  String get vErrCouponInvalid => '无效优惠码';

  @override
  String get vErrCouponDisabled => '优惠码已停用';

  @override
  String get vErrCouponInactive => '优惠码未开始或已过期';

  @override
  String get vErrCouponPlanMismatch => '优惠码不适用本套餐';

  @override
  String get vErrCouponNewUsersOnly => '仅限新用户';

  @override
  String get vErrCouponLimitReached => '已达每人使用上限';

  @override
  String get vErrCouponSoldOut => '优惠码已抢光';

  @override
  String get vErrCouponPartnerPriceConflict => '合作伙伴专属价不可与平台优惠码叠加';

  @override
  String get vPlanPartnerSalesPaused => '合作伙伴的此套餐新购暂时不可用；历史订单和权益不受影响。';

  @override
  String get vPlanUnavailable => '暂不可购买';

  @override
  String get vCardTitle => '会员卡中心';

  @override
  String get vCardEntryTitle => '会员卡与激活码';

  @override
  String get vCardEntrySubtitle => '购买、分发、查看或兑换会员卡激活码';

  @override
  String get vCardMarketTab => '购卡';

  @override
  String get vCardInventoryTab => '库存';

  @override
  String get vCardRedeemTab => '兑换';

  @override
  String get vCardTimelineTab => '权益时间线';

  @override
  String get vCardMarketDescription =>
      '可混合选择多个套餐。普通用户 1–9 张按原价，10 张起按原价 70%；正式代理直接使用既有成本档位，不叠加批量折扣。最终价格以服务端报价为准。';

  @override
  String vCardPlanMeta(Object days, Object traffic) {
    return '$days 天 · $traffic';
  }

  @override
  String get vCardQuantity => '数量';

  @override
  String get vCardDecrease => '减少数量';

  @override
  String get vCardIncrease => '增加数量';

  @override
  String get vCardNeedQuantity => '请至少选择一张会员卡。';

  @override
  String get vCardUseCashBacked => '使用账户余额（将关闭未完成的普通套餐订单并释放原优惠占用）';

  @override
  String get vCardGetQuote => '获取报价';

  @override
  String get vCardQuoting => '正在获取报价…';

  @override
  String get vCardServerQuote => '服务端报价';

  @override
  String vCardPriceRetail(Object count) {
    return '普通零售礼品卡：$count 张，按目录原价计费。';
  }

  @override
  String vCardPriceBulkRetail(Object count) {
    return '普通用户批量价：$count 张，按服务端确认的 70% 档计费。';
  }

  @override
  String vCardPricePromoter(Object cost) {
    return '推广代理成本档：服务端成本比例 $cost/10000，不叠加批量折扣。';
  }

  @override
  String vCardPriceReseller(Object cost) {
    return '分销代理成本档：服务端成本比例 $cost/10000，不叠加批量折扣。';
  }

  @override
  String vCardPriceMaster(Object cost) {
    return '战略代理成本档：服务端成本比例 $cost/10000，不叠加批量折扣。';
  }

  @override
  String get vCardListTotal => '目录原价';

  @override
  String get vCardGoodsTotal => '会员卡价格';

  @override
  String get vCardCashBackedApplied => '余额抵扣';

  @override
  String get vCardCashDue => '本次应付';

  @override
  String get vCardCreateOrder => '确认并创建订单';

  @override
  String get vCardWarningWholesaleSelf =>
      '本单属于批发库存：购买者本人不能兑换；分发后符合既有归因条件的兑换用户会归属为购买者下线，分润仍遵循原代理规则。';

  @override
  String get vCardWholesaleConfirmTitle => '确认批发库存规则';

  @override
  String get vCardInventoryDescription =>
      '默认只显示掩码。完整码仅在 App 内存中短暂展示，离开页面或进入后台会立即清除。';

  @override
  String get vCardInventoryEmpty => '暂无会员卡库存。付款并发卡成功后会显示在这里。';

  @override
  String get vCardRevealTitle => '查看完整激活码';

  @override
  String get vCardRevealIrreversible =>
      '完整激活码一旦查看，即视为已交付且不再支持退款。请仅在准备安全保存或分发时继续。';

  @override
  String get vCardRevealContinue => '理解风险并继续';

  @override
  String get vCardRevealVerifyTitle => '验证邮箱后查看';

  @override
  String get vCardRevealVerifyHint => '6 位验证码已发送到已验证邮箱';

  @override
  String get vCardEmailCode => '邮箱验证码';

  @override
  String get vCardVerify => '验证';

  @override
  String get vCardRevealAction => '查看完整码';

  @override
  String get vCardShareExplicit => '明确分享';

  @override
  String get vCardShareExplicitDone => '完整激活码已复制，请通过可信渠道分发。';

  @override
  String get vCardRedeemDescription => '先预览套餐和生效时间，再确认兑换；确认步骤不会再次上传完整激活码。';

  @override
  String get vCardActivationCode => '激活码';

  @override
  String get vCardPreviewRedeem => '预览兑换';

  @override
  String vCardRedeemScheduled(Object date) {
    return '该权益将于 $date 按排期生效。';
  }

  @override
  String get vCardRedeemImmediate => '该权益确认后立即生效。';

  @override
  String get vCardConfirmRedeem => '确认兑换';

  @override
  String get vCardRedeemSuccess => '兑换已接受，权益时间线已更新。';

  @override
  String get vCardTimelineCurrent => '当前权益';

  @override
  String get vCardTimelinePending => '后续排期';

  @override
  String get vCardTimelineEmpty => '暂无相关权益。';

  @override
  String vCardTimelinePeriod(Object start, Object end) {
    return '$start 至 $end';
  }

  @override
  String get vCardStatusAvailable => '可用';

  @override
  String get vCardStatusRedeemed => '已兑换';

  @override
  String get vCardStatusRevoked => '已撤销';

  @override
  String get vCardStatusActive => '生效中';

  @override
  String get vCardStatusScheduled => '已排期';

  @override
  String get vCardStatusPaused => '已暂停';

  @override
  String get vCardStatusActivationPending => '待激活';

  @override
  String get vCardStatusWaiting => '待付款';

  @override
  String get vCardStatusPaid => '已付款';

  @override
  String get vCardStatusExpired => '已过期';

  @override
  String get vCardStatusNotStarted => '待发卡';

  @override
  String get vCardStatusProcessing => '处理中';

  @override
  String get vCardStatusSucceeded => '已发卡';

  @override
  String get vCardStatusFailed => '失败';

  @override
  String vCardOrderTitle(Object id) {
    return '会员卡订单 #$id';
  }

  @override
  String vCardOrderState(Object payment, Object issuance) {
    return '付款：$payment · 发卡：$issuance';
  }

  @override
  String get vCardCopyAmount => '复制金额';

  @override
  String get vCardCopyAddress => '复制地址';

  @override
  String get vCardPaymentWarning =>
      '必须使用 USDT-TRC20 并按页面显示的精确金额转账；交易所手续费需另付，实际到账不能少。';

  @override
  String get vCardClaimTitle => '我已付款 / 提交交易哈希';

  @override
  String get vCardTxHash => '交易哈希';

  @override
  String get vCardClaimSubmit => '提交核验';

  @override
  String get vCardIssuing => '付款已确认，正在安全发卡…';

  @override
  String get vCardIssuedTitle => '会员卡已发放';

  @override
  String vCardIssuedDescription(Object count) {
    return '$count 张会员卡已进入你的库存。';
  }

  @override
  String get vCardViewInventory => '查看会员卡库存';

  @override
  String get vCardOrderExpired => '订单已过期，请返回重新下单；迟到款项按现有资金规则处理。';

  @override
  String get vCardOrderPollFailed => '状态查询暂时失败，App 会继续重试。';

  @override
  String get vCardGenericError => '会员卡操作失败，请稍后重试。';

  @override
  String get vCardUnavailableSales => '会员卡功能或销售当前未开放，请稍后再试。';

  @override
  String get vCardUnavailableBulk => '批量购卡当前未开放；可减少数量后重新报价。';

  @override
  String get vCardErrQuoteChanged => '报价已更新，请重新获取报价后确认。';

  @override
  String get vCardErrOpenOrderLimit => '待付款会员卡订单已达上限，请先处理现有订单。';

  @override
  String get vCardErrWholesaleSelf => '批发库存卡不能由购买者本人兑换，请分发给最终用户。';

  @override
  String get vCardErrRedemptionFrozen => '会员卡兑换暂时冻结，请稍后再试。';

  @override
  String get vCardErrPreviewExpired => '兑换预览已过期，请重新输入激活码。';

  @override
  String get vCardErrPreviewConsumed => '该兑换预览已使用，请勿重复提交。';

  @override
  String get vCardErrScheduleChanged => '权益排期已变化，请重新预览后确认。';

  @override
  String get vCardErrRevealAuth => '查看完整激活码前需先验证已绑定邮箱。';

  @override
  String get vCardErrRevealExpired => '本次查看授权已失效，请重新验证。';

  @override
  String get vCardErrUnavailable => '该会员卡当前不可查看或不可操作。';

  @override
  String get vCardErrExportUnavailable => '会员卡导出当前不可用。';

  @override
  String get vHelpTitle => '帮助中心';

  @override
  String get vHelpIntro =>
      '出站模式决定“进入 Verstro 的流量怎么走”；系统代理与虚拟网卡决定“哪些流量会进入 Verstro”。本帮助可离线阅读。';

  @override
  String get vHelpQuickTitle => '快速开始';

  @override
  String get vHelpQuickBody =>
      '在「配置」中点「添加配置」，可通过链接、文件或二维码导入，也可以新建本地配置。使用自己的配置无需登录。使用 Verstro 订阅时，请在「我的账号」登录。选中配置，按需选择节点，再在仪表盘开启连接。';

  @override
  String get vHelpOutboundTitle => '出站模式';

  @override
  String get vHelpOutboundIntro =>
      '出站模式只决定已经进入 Verstro 的流量如何离开设备，不决定哪些应用或系统流量会进入 Verstro。';

  @override
  String get vHelpSmartTitle => '智能分流';

  @override
  String get vHelpSmartBody =>
      '按规则让本地网络、局域网和适合直连的服务保持直连，需要代理的流量走节点。它通常延迟更低、更省流量，也更方便访问打印机和 NAS，推荐日常使用。';

  @override
  String get vHelpGlobalTitle => '全局代理';

  @override
  String get vHelpGlobalBody =>
      '让已经进入 Verstro 的互联网流量统一经当前节点出站，但保留系统地址、局域网和必要绕过项。它不会自动接管整台设备，也不一定更快；用于个别服务无法访问、统一出口 IP、开发测试或临时排障，问题解决后切回智能分流。';

  @override
  String get vHelpDirectBody =>
      '进入 Verstro 的流量会直接前往目标。哪些流量进入 Verstro，仍由系统代理和隧道设置决定。';

  @override
  String get vHelpCoverageTitle => '流量接管范围';

  @override
  String get vHelpSystemProxyTitle => '系统代理';

  @override
  String get vHelpSystemProxyBody =>
      '开启后，Verstro 写入系统代理设置，浏览器等遵循系统代理的软件会进入 Verstro；关闭后它们不再经该路径进入。无需创建虚拟网卡、权限要求较低，但终端工具、Git、Docker、游戏和部分桌面应用可能忽略它。若强制退出后网页打不开，再打开一次 Verstro 会清掉残留系统代理，也可在系统设置里关闭代理。';

  @override
  String get vHelpTunTitle => '虚拟网卡（TUN）';

  @override
  String get vHelpTunBody =>
      '开启后创建虚拟网络接口，从系统网络层接管流量，可覆盖不读取系统代理的软件；关闭后不再做系统级接管，只保留系统代理或应用手动配置的路径。适合终端、Git、brew、Docker、Electron 等场景；首次开启可能需要管理员授权，并可能与其他 VPN、代理或安全软件冲突。虚拟网卡可以配合智能分流，不等于全局代理。';

  @override
  String get vHelpDesktopRecommended => '推荐日常配置：智能分流 + 系统代理开启 + 虚拟网卡开启。';

  @override
  String get vHelpDesktopCombinations =>
      '系统代理开启 / 虚拟网卡开启：浏览器等走系统代理，其余流量由虚拟网卡补充接管，覆盖最完整，推荐日常使用。\n\n系统代理开启 / 虚拟网卡关闭：仅覆盖遵循系统代理的软件，适合无管理员权限或只需浏览器时使用。\n\n系统代理关闭 / 虚拟网卡开启：主要依靠虚拟网卡接管整机流量，适合高级用户或排查系统代理冲突。\n\n系统代理关闭 / 虚拟网卡关闭：Verstro 不主动接管大部分系统流量，通常不建议，仅用于排障。';

  @override
  String get vHelpMobileVpnTitle => '系统 VPN 通道';

  @override
  String get vHelpMobileVpnBody =>
      'Android 和 iOS 的系统 VPN 通道承担流量接管。首次连接时按系统提示授权；移动端主要选择出站模式和节点，不显示桌面端的系统代理与虚拟网卡开关。';

  @override
  String get vHelpNodesTitle => '节点与线路';

  @override
  String get vHelpNodesBody =>
      '优先使用自动选线以平衡延迟与可用性；如某项服务表现异常，可手动切换节点后重新连接。节点可用性会随网络环境变化。';

  @override
  String get vHelpAccountTitle => '账户、订阅和多设备';

  @override
  String get vHelpAccountBody =>
      '桌面端可从侧栏打开「我的账号」，移动端可点仪表盘的账号按钮。登录后可查看 Verstro 订阅、到期时间、订单和设备。遇到订阅或设备问题，请先确认账号和网络状态。';

  @override
  String get vHelpPaymentTitle => '购买与付款';

  @override
  String get vHelpPaymentBody =>
      '下单前核对套餐、金额和网络。付款时仅使用页面显示的网络和准确金额；付款后等待链上确认，异常订单请通过支持渠道并附订单信息咨询。';

  @override
  String get vHelpUpdateTitle => '应用更新与安装帮助';

  @override
  String get vHelpUpdateBody =>
      '从官方渠道下载更新。安装或升级失败时确认存储空间、系统权限和安装包来源；不要使用未知来源的修改版安装包。';

  @override
  String get vHelpFaqTitle => 'FAQ 与故障排查';

  @override
  String get vHelpFaqModeDifferenceQ => '智能分流和全局代理有什么区别？';

  @override
  String get vHelpFaqModeDifferenceA =>
      '智能分流按规则决定直连或走节点；全局代理让已经进入 Verstro 的互联网流量统一经当前节点出站。全局代理不会自行扩大流量接管范围，日常优先使用智能分流。';

  @override
  String get vHelpFaqGlobalCoverageQ => '全局代理是否代表整台设备都会走代理？';

  @override
  String get vHelpFaqGlobalCoverageA =>
      '不代表。全局代理只影响已经进入 Verstro 的流量；系统代理和虚拟网卡决定哪些应用或系统流量会进入。桌面端需要更完整覆盖时开启系统代理和虚拟网卡，移动端由系统 VPN 通道承担接管。';

  @override
  String get vHelpFaqProxyAndTunQ => '系统代理和虚拟网卡需要同时开启吗？';

  @override
  String get vHelpFaqProxyAndTunA =>
      '日常建议两者同时开启：系统代理覆盖遵循系统代理的软件，虚拟网卡补充覆盖其他应用。当虚拟网卡与其他 VPN、代理或安全软件冲突时，暂时关闭虚拟网卡并保留系统代理。无管理员权限或只需要浏览器代理时，也可仅开系统代理。';

  @override
  String get vHelpFaqConnectedNoEffectQ => '显示已连接，但 IP 或部分应用没有变化怎么办？';

  @override
  String get vHelpFaqConnectedNoEffectA =>
      '先检查系统代理和虚拟网卡开关、当前出站模式、节点和其他 VPN，再断开并重新连接。若仍异常，确认应用是否遵循系统代理；桌面端可开启虚拟网卡，或暂时切换全局代理排查，完成后恢复智能分流。';

  @override
  String get vHelpFaqTunPermissionQ => '开启虚拟网卡为什么需要管理员权限？';

  @override
  String get vHelpFaqTunPermissionA =>
      '虚拟网卡需要创建或调整系统网络接口，因此首次启用可能要求管理员授权。请只在确认是 Verstro 的系统提示中授权；Verstro 不会取得用户的账户或管理员密码。无权限时可以先仅使用系统代理。';

  @override
  String get vHelpFaqDisableTunQ => '哪些情况应暂时关闭虚拟网卡？';

  @override
  String get vHelpFaqDisableTunA =>
      '当虚拟网卡与其他 VPN、代理或安全软件冲突、睡眠恢复异常，或只需要浏览器代理时，可暂时关闭虚拟网卡，并保留系统代理。确认问题后重新开启虚拟网卡以恢复完整覆盖。';

  @override
  String get vHelpFaqRestoreRecommendedQ => '如何恢复推荐配置？';

  @override
  String get vHelpFaqRestoreRecommendedA =>
      '桌面端选择智能分流，开启系统代理和虚拟网卡，然后断开并重新连接。移动端选择智能分流和合适节点，确认系统 VPN 权限仍已授权。';

  @override
  String get vHelpFaqMobileTogglesQ => '为什么移动端看不到系统代理和虚拟网卡？';

  @override
  String get vHelpFaqMobileTogglesA =>
      'Android 和 iOS 通过系统 VPN 通道接管流量，不使用桌面端的这两个开关。请按系统提示授予 VPN 权限，并选择出站模式和节点。';

  @override
  String get vHelpContactTitle => '支持与反馈';

  @override
  String get vHelpContactBody =>
      '公开群只用于一般排障；请说明平台、应用版本、错误文字和发生时间。订单等敏感资料请改用私下邮件。';

  @override
  String get vSupportCommunityTitle => 'Telegram 用户交流群';

  @override
  String get vSupportPublicGroupPrivacy =>
      '公开群隐私提醒：不得发送邮箱、订单号、TXID、钱包截图、卡码、订阅链接、密码、验证码、私钥或助记词；可发送平台、版本、错误文字和发生时间。';

  @override
  String get vSupportFeedbackPrivacy =>
      '敏感资料可私下发送至 feedback@verstro.com，但仍不得发送密码、验证码、私钥或助记词。';

  @override
  String get vHelpWebTitle => '查看完整网页版帮助';

  @override
  String get vHelpWebSubtitle => '在系统浏览器中打开官网帮助中心。';

  @override
  String get vHelpReplayTitle => '重播新手引导';

  @override
  String get vHelpReplaySubtitle => '重新查看连接、模式和平台说明，不会修改当前网络设置。';

  @override
  String get vOnboardingConnectTitle => '连接';

  @override
  String get vOnboardingConnectDesktopBody => '点击主界面连接按钮开始或断开；首次可能要求系统权限。';

  @override
  String get vOnboardingConnectMobileBody =>
      '点击主界面连接按钮开始或断开；首次连接可能要求系统 VPN 权限。';

  @override
  String get vOnboardingOutboundBody => '日常推荐智能分流；仅在统一出口或排障时临时使用全局代理。';

  @override
  String get vOnboardingHelpTitle => '帮助';

  @override
  String get vOnboardingHelpBody => '可从「工具 → 帮助中心」重播。';

  @override
  String get vOnboardingSkip => '跳过';

  @override
  String get vOnboardingBack => '上一步';

  @override
  String get vOnboardingNext => '下一步';

  @override
  String get vOnboardingFinish => '完成';

  @override
  String get vOnboardingOpenHelp => '打开帮助中心';

  @override
  String get vHelpOpenLinkFailed => '无法打开链接，请稍后重试。';

  @override
  String get vPromotionTitle => '优惠活动';

  @override
  String get vPromotionMyEntryTitle => '我的优惠';

  @override
  String get vPromotionMyEntrySubtitle => '查看可用、已使用和已过期的优惠';

  @override
  String get vPromotionPublicTitle => '当前优惠活动';

  @override
  String get vPromotionAutomaticBest => '结算时由服务端自动应用当前可用的最佳优惠。';

  @override
  String get vPromotionBadge => '可享优惠';

  @override
  String get vPromotionApply => '应用优惠码';

  @override
  String get vPromotionApplying => '获取报价中…';

  @override
  String get vPromotionCodeHint => '优惠码（可选）';

  @override
  String get vPromotionQuoteBase => '原价';

  @override
  String get vPromotionQuoteDiscount => '优惠';

  @override
  String get vPromotionQuoteAfter => '优惠后';

  @override
  String get vPromotionNoDiscount => '当前套餐没有额外优惠。';

  @override
  String get vPromotionAvailable => '可用';

  @override
  String get vPromotionUnavailable => '不可用';

  @override
  String get vPromotionUsed => '已使用';

  @override
  String get vPromotionReleased => '已释放';

  @override
  String get vPromotionHeld => '处理中';

  @override
  String get vPromotionEmpty => '当前没有可展示的优惠或使用记录。';

  @override
  String get vPromotionUnsupported => '当前服务版本不支持统一优惠。';

  @override
  String vPromotionDiscountRecord(Object amount) {
    return '已减免 $amount';
  }

  @override
  String get vPromotionQuoteExpired => '报价已过期，正在重新获取一次…';

  @override
  String vPromotionQuoteFailed(Object error) {
    return '无法获取优惠报价：$error';
  }

  @override
  String get vPayPromotionDiscountLabel => '促销优惠';

  @override
  String get vAcctPendingTitle => '待补款订单已收金额';

  @override
  String get vAcctPendingSubtitle => '资金用于对应订单补付，暂不可用于其他购买。';

  @override
  String get vAcctPendingReceived => '已收';

  @override
  String get vAcctPendingRemaining => '待补';

  @override
  String get vAcctPendingTransfer => '等待转余额';

  @override
  String get vAcctPendingContinue => '继续补付';

  @override
  String get vAcctCreditError => '余额加载失败，请重试';

  @override
  String get vPayLocalExpiryTitle => '付款时限已到';

  @override
  String get vPayLocalExpiryDesc => '请勿继续转账。正在等待服务器确认最终状态；若已付款，请提交交易号核实已付资金。';

  @override
  String get vAcctPurchaseBalanceSubtitle => '包含未消费的订单资金 · 余额从优惠后应付里抵扣';

  @override
  String get vAcctReusablePendingSubtitle =>
      '上述可用余额已包含这笔资金，请勿重复相加。可继续补付；改买新订单将关闭旧订单并转用资金。';

  @override
  String get vAcctReusablePendingExpired => '已包含在可用余额中，原订单已到期，请勿继续付款。';

  @override
  String get vEntTitle => '我的套餐权益';

  @override
  String get vEntService => '当前有效服务';

  @override
  String get vEntCurrent => '生效权益';

  @override
  String get vEntPending => '排期或暂停';

  @override
  String get vEntHistory => '历史权益';

  @override
  String get vEntEmpty => '暂无记录';

  @override
  String get vEntError => '权益加载失败，请重试';

  @override
  String get vEntMore => '加载更多历史';

  @override
  String get vEntEstimate => '预计顺序与日期可能因提前耗尽或高档插入变化；未来流量不计入当前可用量。';

  @override
  String get vEntSource => '来源';

  @override
  String get vEntOrder => '订单';

  @override
  String get vEntCard => '会员卡';

  @override
  String get vEntRemaining => '剩余流量';

  @override
  String get vEntUsage => '已用 / 总流量';

  @override
  String get vEntSeconds => '剩余服务秒数';

  @override
  String get vEntPeriod => '服务区间';

  @override
  String get vEntEstimated => '预计';

  @override
  String get vEntDevices => '设备上限';

  @override
  String get vEntManual => '手动选节点';

  @override
  String get vEntAutomatic => '自动选节点';

  @override
  String get vEntActive => '已生效';

  @override
  String get vEntScheduled => '已排队';

  @override
  String get vEntPaused => '已暂停';

  @override
  String get vEntExpired => '已到期';

  @override
  String get vEntExhausted => '已耗尽';

  @override
  String get vEntRevoked => '已撤销';

  @override
  String get vEntProcessing => '配置处理中，请刷新核实';

  @override
  String get vEntNone => '暂无已生效服务';

  @override
  String get vEntUpgrade => '折价升级预览';

  @override
  String get vEntIndependent => '独立购买套餐（不折价）';

  @override
  String get vEntTarget => '目标档位';

  @override
  String get vEntQuote => '获取只读报价';

  @override
  String get vEntUnsupported => '暂不支持可靠截止计量，无法执行换购。未占用资金或原权益。';

  @override
  String get vEntAdmissionClosed => '换购入口暂未开放，当前仅可预览。未占用资金或原权益。';

  @override
  String get vEntComparison => '转换前 / 新增周期总量';

  @override
  String get vEntCompareHint => '折价金额覆盖不保证时长或流量不减少。新增各周期独立接续，不一次放行全部流量。';

  @override
  String get vEntPrice => '商品原价 / 优惠 / 优惠后价';

  @override
  String get vEntAmounts => '旧权益折价 / 账户抵扣 / 待付';

  @override
  String get vEntSources => '折价来源与排除原因';

  @override
  String get vEntExcluded => '不参与折价';

  @override
  String get vEntEligible => '参与折价';

  @override
  String get vEntQuoteError => '报价失败，请重试；未创建普通订单';

  @override
  String get vEntNoTarget => '没有可完整覆盖折价的合法套餐';

  @override
  String get vEntQuantity => '套餐版本 / 数量 / 总天数 / 总流量';

  @override
  String get vEntAsOf => '估值时点 / 有效至';

  @override
  String get vEntCredit => '使用账户余额';

  @override
  String get vEntConfirmed => '付款已确认；生效状态以权益快照为准';

  @override
  String get vEntHistoryError => '历史加载失败，请重试。';

  @override
  String get vEntServiceTime => '剩余服务时长';

  @override
  String get vEntOriginal => '商品原价';

  @override
  String get vEntDiscount => '营销优惠';

  @override
  String get vEntNet => '优惠后商品价';

  @override
  String get vEntValue => '旧权益折价合计';

  @override
  String get vEntCreditApplied => '账户余额抵扣';

  @override
  String get vEntDue => '待支付金额';

  @override
  String get vEntPurchaseValue => '可核验购买价值';

  @override
  String get vEntApproxValue => '预计折价（约）';

  @override
  String get vEntDuration => '服务时长';

  @override
  String get vEntTraffic => '总流量';

  @override
  String get vEntBefore => '参与折价的原权益';

  @override
  String get vEntAfter => '新增权益总量（各周期独立接续）';

  @override
  String get vEntDetails => '查看估值依据';

  @override
  String get vEntRetained => '没有创建新权益或配置任务，原权益保持不变。';

  @override
  String get vEntIfImmediate => '若未来可执行，将立即开始新周期；本次仅预览。';

  @override
  String get vEntIfQueued => '若未来可执行，将排在当前服务之后；不会重置当前专业套餐。';

  @override
  String get vEntExcludedUnknown => '无法可靠核验历史资金或购买快照，保留原权益。';

  @override
  String get vEntExcludedAdjusted => '存在退款或权益调整，无法可靠重建估值基数，保留原权益。';

  @override
  String get vEntExcludedTier => '不是可折价的低档权益，保持现有服务。';

  @override
  String get vEntExcludedState => '当前状态不支持转换，保留原记录。';

  @override
  String get vEntExcludedTrial => '试用或赠送资金不参与现金折价。';

  @override
  String get vEntExcludedEmpty => '没有可转换的剩余服务价值。';

  @override
  String get vEntExcludedUnpaid => '卡片未形成可核验的已支付资金，不参与折价。';

  @override
  String get vEntRefresh => '刷新全部权益';

  @override
  String get vEntHistoryChanged => '历史已变化，请刷新全部权益；已加载记录暂时保留。';

  @override
  String get vEntNoEligible => '没有可折价的低档权益，请查看各来源排除原因。';

  @override
  String get vEntUnverified => '现有服务尚未通过权益核验';

  @override
  String get vEntReview => '权益需要人工核验，当前权限不作保证';

  @override
  String get vEntRefunded => '退款收回';

  @override
  String get vEntRefundNote => '表示该笔剩余权益已收回，不代表全部现金已退款。';

  @override
  String get vEntNoAvailable => '当前没有可购买的目标套餐，请稍后重试。';

  @override
  String get vConvCreate => '确认此报价并创建换购';

  @override
  String get vConvRetryCreate => '重试创建（使用原幂等请求）';

  @override
  String get vConvConfirm => '确认并继续换购';

  @override
  String get vConvAcceptQuote => '接受新报价并生成付款单';

  @override
  String get vConvRequote => '重新报价（不扣款）';

  @override
  String get vConvRefresh => '刷新换购状态';

  @override
  String get vConvCancel => '取消换购并释放占用资金';

  @override
  String get vConvOpenPayment => '查看付款单 / 核验已付款';

  @override
  String get vConvUnknown => '请求结果尚未确认。已有换购请刷新状态；创建请求重试会沿用原幂等键，不另建订单。';

  @override
  String get vConvHeld => '换购占用资金（不计入可用余额）';

  @override
  String get vConvRecoverySource => '已过期付款来源';

  @override
  String get vConvRecoveryNone => '不使用原付款';

  @override
  String get vConvRecoveryHint =>
      '请选择已过期换购的实际到账款，然后重新获取报价。仅抵扣升级补差，多余留在余额；余额开关只控制其他钱包资金。';

  @override
  String get vConvCarry => '原付款单转用资金';

  @override
  String get vConvAwaiting => '待补款：原权益继续正常使用';

  @override
  String get vConvReconfirm => '待确认：请核对当前报价及资金明细';

  @override
  String get vConvSettling => '正在核验最终用量，请勿重复操作';

  @override
  String get vConvSync => '权益已转换，正在同步实际服务配置';

  @override
  String get vConvCompleted => '换购已完成';

  @override
  String get vConvCancelled => '换购已取消，已到账款项按规则释放为可购买资金';

  @override
  String get vConvExpired => '换购已超时，请勿向旧付款单继续付款';

  @override
  String get vConvRecovery => '安全恢复处理中：资金和权益保留，请刷新状态或联系客服';

  @override
  String get vConvQuoteExpired => '报价已过期，请先重新报价';

  @override
  String get vConvNew => '开始新的预览';

  @override
  String get vConvEndHint => '仅参与折价的旧权益会在结算成功后结束，其余保留。付款成功不等于服务已生效。';

  @override
  String get vConvLogin => '请先登录后查看换购';

  @override
  String get vConvOpen => '查看换购状态';

  @override
  String get vConvIdentity => '换购编号';

  @override
  String get vConvConverted => '已折价转换';

  @override
  String get vConvSource => '换购周期';

  @override
  String get vPurchaseIndependentTitle => '独立购买套餐';

  @override
  String get vPurchaseReviewTitle => '核对套餐与金额';

  @override
  String get vPurchaseRenewalTiming => '新套餐将排在现有同档权益之后生效。';

  @override
  String get vPurchaseQueueTiming => '此套餐将在更高档权益结束后生效。';

  @override
  String get vPurchaseUpgradeTiming => '确认升级前可预览现有权益的折价金额。';

  @override
  String get vPurchaseFirstTiming => '新套餐激活后即可使用。';

  @override
  String get vPurchaseQuoteRefresh => '暂未获取到有效报价，请重试。';

  @override
  String get vPurchaseReviewChanged => '你的权益已变化，请重新核对套餐。';

  @override
  String get vPurchaseLoadRetry => '暂时无法加载账户或订阅，请重试。';

  @override
  String get vPurchaseSignInAgain => '请重新登录后再购买套餐。';

  @override
  String get vPurchaseNoPlans => '目前暂无可选套餐。';

  @override
  String get vPurchasePaymentEstimate =>
      '使用 USDT（TRC20）付款。优惠及余额抵扣后的精确金额以付款页为准。';

  @override
  String get vPurchasePreviewUpgrade => '预览折价升级';

  @override
  String get vPurchaseConfirmOrder => '确认下单';

  @override
  String get vPurchaseAutomaticHint => '同档续购顺延，升级前可预览折价。';

  @override
  String get vPurchaseIndependentHint => '单独创建订单，现有套餐不参与折价。';

  @override
  String get vPurchaseUpgradeRequired => '当前权益需要先预览折价升级，请刷新后重新选择套餐。本次未创建订单。';

  @override
  String get vPurchaseEntitlementsUnverified =>
      '暂时无法核实当前权益，请刷新后重新选择套餐，不要为本次请求付款。';

  @override
  String get vPurchaseHistoryReview => '历史服务状态待核验。如需以新付款开通新服务、不折算旧权益，请确认后继续。';

  @override
  String get vPurchaseHistoryReviewTitle => '确认独立复购';

  @override
  String get vPurchaseHistoryReviewBody =>
      '将以新付款开通新服务，不折算旧权益。本次不会自动改成独立购买，需你明确确认。';

  @override
  String get vPurchaseHistoryReviewOk => '确认以新付款开通';

  @override
  String get vPlanRenewalExpired => '当前套餐已过期，可在下方重新购买。VPN 需开通后才能连接。';

  @override
  String get vPlanRenewalExhausted => '当前套餐流量已用尽，可在下方重新购买。VPN 需开通后才能连接。';

  @override
  String get vPlanRenewalNone => '当前没有有效套餐。选择套餐付款后即可使用。';

  @override
  String get vPromotionCreditBlocked => '本次优惠不可叠加余额，应付为优惠后价格。';

  @override
  String get vPromotionCreditPreview => '预计应付';

  @override
  String get vEntRenewPremium => '续购专业';

  @override
  String get vEntRenewStandard => '续购标准';

  @override
  String get vEntBuyPaidPlan => '购买正式套餐';

  @override
  String get vAcctOrdersEntitlements => '订单与权益记录';

  @override
  String get vAcctEntitlementTab => '权益记录';

  @override
  String get vAcctOrderTab => '订单';

  @override
  String get vPlanOtherPlans => '其他套餐';

  @override
  String get vPlanStandardAfterPremium => '仅在所有专业权益结束后生效，不会立即降低当前服务档位。';

  @override
  String get vEntResumeConversion => '继续待处理升级';

  @override
  String get vEntUpgradePremium => '升级专业';

  @override
  String get vEntConvertStandardToPremium => '标准权益转为专业续期';

  @override
  String get vPlanTierUnknown => '套餐能力待确认';

  @override
  String get vPlanTierUnknownDesc => '无法识别此套餐档位，购买前请核对服务端当前说明。';

  @override
  String get vProxySelectionFailed => '线路切换未生效，请重试。';

  @override
  String get vConnectionStatusTitle => '连接状态';
}
