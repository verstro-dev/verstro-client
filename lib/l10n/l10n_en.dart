// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get rule => 'Rule';

  @override
  String get rules => 'Rules';

  @override
  String get global => 'Global';

  @override
  String get direct => 'Direct';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get proxies => 'Proxies';

  @override
  String get profile => 'Profile';

  @override
  String get profiles => 'Profiles';

  @override
  String get tools => 'Tools';

  @override
  String get logs => 'Logs';

  @override
  String get resources => 'Resources';

  @override
  String get trafficUsage => 'Traffic usage';

  @override
  String get networkSpeed => 'Network speed';

  @override
  String get outboundMode => 'Outbound mode';

  @override
  String get serviceStatus => 'Service status';

  @override
  String get serviceRestricted => 'Access restricted';

  @override
  String get serviceAvailable => 'Available';

  @override
  String get serviceUnavailable => 'Unavailable';

  @override
  String get serviceFailed => 'Check failed';

  @override
  String get serviceDisallowedIsp => 'Disallowed ISP';

  @override
  String get serviceBlocked => 'Blocked';

  @override
  String get serviceUnsupportedRegion => 'Region not supported';

  @override
  String get serviceOriginalsOnly => 'Originals only';

  @override
  String get serviceComingSoon => 'Coming soon';

  @override
  String get servicePending => 'Not checked';

  @override
  String get serviceManage => 'Manage services';

  @override
  String get serviceCheckAll => 'Check all';

  @override
  String get upload => 'Upload';

  @override
  String get download => 'Download';

  @override
  String get usedTraffic => 'Used traffic';

  @override
  String get totalTraffic => 'Total traffic';

  @override
  String get expireTime => 'Expiration time';

  @override
  String get nullProfileDesc => 'Add a profile to get started';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get defaultText => 'Default';

  @override
  String get more => 'More';

  @override
  String get other => 'Other';

  @override
  String get about => 'About';

  @override
  String get en => 'English';

  @override
  String get es => 'Spanish';

  @override
  String get fr => 'French';

  @override
  String get ja => 'Japanese';

  @override
  String get ko => 'Korean';

  @override
  String get ru => 'Russian';

  @override
  String get zhCN => 'Simplified Chinese';

  @override
  String get theme => 'Theme';

  @override
  String get extend => 'Extend';

  @override
  String get runtimeConfig => 'Runtime config';

  @override
  String get allowLan => 'Allow LAN';

  @override
  String get tun => 'TUN';

  @override
  String get tunDesc => 'TUN works only in administrator mode.';

  @override
  String get minimizeOnExit => 'Minimize on exit';

  @override
  String get autoLaunch => 'Auto launch';

  @override
  String get silentLaunch => 'Silent launch';

  @override
  String get autoRun => 'Auto run';

  @override
  String get autoRunDesc => 'Auto run starts the proxy when the app opens.';

  @override
  String get logcat => 'Logcat';

  @override
  String get logcatDesc => 'Turning off Logcat hides the logs entry.';

  @override
  String get autoCheckUpdate => 'Auto check for updates';

  @override
  String get updateChannel => 'Update channel';

  @override
  String get updateChannelStable => 'Stable';

  @override
  String get updateChannelPre => 'Prerelease';

  @override
  String get checkCertificate => 'Verify TLS certificates';

  @override
  String get checkCertificateDesc =>
      'With TLS verification off, subscriptions and backups are open to man-in-the-middle attacks.';

  @override
  String get accessControl => 'Access control';

  @override
  String get edit => 'Edit';

  @override
  String get confirm => 'Confirm';

  @override
  String get update => 'Update';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get seconds => 'seconds';

  @override
  String get qrcode => 'QR code';

  @override
  String get qrcodeDesc => 'Scan a QR code to obtain a profile';

  @override
  String get url => 'URL';

  @override
  String get link => 'Link';

  @override
  String get file => 'File';

  @override
  String get name => 'Name';

  @override
  String get profileNameNullValidationDesc => 'Please enter the profile name';

  @override
  String get rename => 'Rename';

  @override
  String get profileUrlNullValidationDesc => 'Please enter the profile URL';

  @override
  String get profileUrlInvalidValidationDesc =>
      'Please enter a valid profile URL';

  @override
  String get autoUpdate => 'Auto update';

  @override
  String get autoUpdateInterval => 'Auto-update interval';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc =>
      'Please enter the auto-update interval';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc =>
      'Please enter a valid interval';

  @override
  String get themeMode => 'Theme mode';

  @override
  String get themeColor => 'Theme color';

  @override
  String get preview => 'Preview';

  @override
  String get auto => 'Auto';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get importFromLink => 'Import from link';

  @override
  String get sendFromPhone => 'Send from phone';

  @override
  String get sendFromPhoneTip =>
      'Scan the code with your phone\'s camera and paste the link on the page that opens. Both devices need to be on the same network.';

  @override
  String get sendFromPhoneNoNetwork =>
      'This device is not connected to a local network';

  @override
  String get sendFromPhonePermissionDenied =>
      'Receiving a link from your phone needs the Nearby devices permission, which lets FlClash reach the local network. Turn it on in the app\'s settings.';

  @override
  String get sendFromPhonePageTitle => 'Send a link to FlClash';

  @override
  String get sendFromPhonePageHint => 'Subscription link or proxy share link';

  @override
  String get send => 'Send';

  @override
  String get sendFromPhonePageSent =>
      'Sent. Confirm the import on the other device.';

  @override
  String get sendFromPhoneConfirmTitle => 'Import the link from your phone?';

  @override
  String get shareQrcodeTip =>
      'Scan with FlClash on another device to import this profile.';

  @override
  String get qrcodeTooLongTip =>
      'This link is too long for a QR code. Use Copy link instead.';

  @override
  String get submit => 'Submit';

  @override
  String createProfileFromUrlTip(Object url) {
    return 'Do you want to create a profile from $url?';
  }

  @override
  String get create => 'Create';

  @override
  String get pleaseUploadValidQrcode => 'Please upload a valid QR code';

  @override
  String get blacklistMode => 'Blacklist mode';

  @override
  String get whitelistMode => 'Whitelist mode';

  @override
  String get selectAll => 'Select all';

  @override
  String get cancelSelectAll => 'Deselect all';

  @override
  String get appAccessControl => 'App access control';

  @override
  String get accessControlAllowDesc => 'Only selected apps go through the VPN';

  @override
  String get accessControlNotAllowDesc =>
      'Selected apps are excluded from the VPN';

  @override
  String get accessControlDisabledDesc => 'App access control is disabled';

  @override
  String accessControlSelectedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get port => 'Port';

  @override
  String get logLevel => 'Log level';

  @override
  String get show => 'Show';

  @override
  String get exit => 'Exit';

  @override
  String get systemProxy => 'System proxy';

  @override
  String get safeMode => 'Safe mode';

  @override
  String safeModeAppTitle(Object appName) {
    return '$appName (Safe mode)';
  }

  @override
  String get project => 'Project';

  @override
  String get core => 'Core';

  @override
  String get tabAnimation => 'Tab animation';

  @override
  String get desc =>
      'A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.';

  @override
  String get startVpn => 'Starting VPN…';

  @override
  String get stopVpn => 'Stopping VPN…';

  @override
  String get localNetworkDeniedTip =>
      'Local network permission denied: using the gvisor stack, LAN is unreachable.';

  @override
  String get compatible => 'Compatibility mode';

  @override
  String get notSelectedTip => 'The current proxy group cannot be selected';

  @override
  String get changeProxyFailedTip =>
      'Failed to switch proxy; the previous selection has been restored';

  @override
  String get databaseWriteFailedTip =>
      'Failed to save the change; it has been rolled back';

  @override
  String get tip => 'Tip';

  @override
  String get account => 'Account';

  @override
  String get backup => 'Backup';

  @override
  String get backupSuccess => 'Backup successful';

  @override
  String get noInfo => 'No info';

  @override
  String get pleaseBindWebDAV => 'Please bind WebDAV';

  @override
  String get bind => 'Bind';

  @override
  String get connectivity => 'Connectivity: ';

  @override
  String get webDAVConfiguration => 'WebDAV configuration';

  @override
  String get address => 'Address';

  @override
  String get addressTip => 'Please enter a valid WebDAV address';

  @override
  String get password => 'Password';

  @override
  String get authentication => 'Authentication';

  @override
  String get authenticationSystemProxyDesc =>
      'The system proxy is not applied while authentication is on.';

  @override
  String get checkUpdate => 'Check for updates';

  @override
  String get discoverNewVersion => 'New version found';

  @override
  String get checkUpdateError => 'The app is already up to date';

  @override
  String get goDownload => 'Download';

  @override
  String get unknown => 'Unknown';

  @override
  String get country => 'Region';

  @override
  String get search => 'Search';

  @override
  String get allowBypass => 'Allow apps to bypass VPN';

  @override
  String get externalController => 'External controller';

  @override
  String get externalControllerDesc =>
      'The external controller listens on port 9090.';

  @override
  String get externalControllerSecret => 'External controller secret';

  @override
  String get ipv6Desc => 'IPv6 traffic is received only while IPv6 is on.';

  @override
  String get app => 'App';

  @override
  String get general => 'General';

  @override
  String get startupAndBackground => 'Startup and background';

  @override
  String get logsAndDiagnostics => 'Logs and diagnostics';

  @override
  String get userAgent => 'User-Agent';

  @override
  String get unifiedDelay => 'Unified delay';

  @override
  String get tcpConcurrent => 'TCP concurrent';

  @override
  String get geodataLoader => 'Geo low-memory mode';

  @override
  String get requests => 'Requests';

  @override
  String get recentRequests => 'Recent requests';

  @override
  String get alwaysFindProcess => 'Always find process';

  @override
  String get init => 'Init';

  @override
  String get infiniteTime => 'Never expires';

  @override
  String get connections => 'Connections';

  @override
  String get liveConnections => 'Live connections';

  @override
  String get speed => 'Speed';

  @override
  String get closeActiveConnections => 'Close all active connections';

  @override
  String closeActiveConnectionsTip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active connections will close.',
      one: '1 active connection will close.',
    );
    return '$_temp0 Apps using them reconnect on their own, though downloads and calls in progress may drop.';
  }

  @override
  String get connectionsAll => 'All';

  @override
  String get connectionsActive => 'Active';

  @override
  String get connectionsFailed => 'Failed';

  @override
  String get connectionsDecrypted => 'Decrypted';

  @override
  String get connectionRuleGlobal => 'Global mode';

  @override
  String get connectionRuleNone => 'No rule';

  @override
  String get failureRefused => 'Refused';

  @override
  String get failureUnreachable => 'Unreachable';

  @override
  String get failureDns => 'DNS failed';

  @override
  String get dnsNoSuchDomain => 'No such domain';

  @override
  String get dnsServerFailure => 'The upstream failed';

  @override
  String get dnsRefused => 'Refused by the upstream';

  @override
  String get dnsTimedOut => 'Query timed out';

  @override
  String get dnsBlockedByRule => 'Blocked by a rule';

  @override
  String get failureHandshake => 'Handshake failed';

  @override
  String get failureOther => 'Other error';

  @override
  String get connectionClosed => 'Closed';

  @override
  String get timeline => 'Timeline';

  @override
  String get connectionInfo => 'Info';

  @override
  String get decryption => 'Decryption';

  @override
  String connectionRuleIndex(Object number) {
    return '#$number';
  }

  @override
  String get handshake => 'Handshake';

  @override
  String get now => 'Now';

  @override
  String get mitmCertificateRefused => 'Certificate refused';

  @override
  String get connectionEndLocal => 'Closed locally';

  @override
  String get connectionEndRemote => 'Closed by the remote';

  @override
  String get connectionEndFinished => 'Finished';

  @override
  String get connectionEndReset => 'Reset';

  @override
  String get connectionEndCore => 'Closed by the Core';

  @override
  String get fakeIpMapping => 'fake-ip mapping';

  @override
  String get dnsFromHosts => 'From hosts';

  @override
  String get condition => 'Condition';

  @override
  String get addCondition => 'Add condition';

  @override
  String get conditionField => 'Field';

  @override
  String get conditionContains => 'Contains';

  @override
  String get conditionEquals => 'Equals';

  @override
  String get conditionTip =>
      'Conditions on one field match any of them, on different fields all. Search takes the same form, as in host:github.com -app:chrome.';

  @override
  String get conditionNotContains => 'Excludes';

  @override
  String get conditionNotEquals => 'Not equal';

  @override
  String get editCondition => 'Edit condition';

  @override
  String conditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String conditionShows(String count) {
    return 'Connections shown: $count';
  }

  @override
  String get conditionRows => 'Any in a row, every row';

  @override
  String get clearAll => 'Clear all';

  @override
  String get conditionOr => 'or';

  @override
  String get selectConnection => 'Select a connection';

  @override
  String get selectConnectionHint =>
      'Its timeline, HTTP requests and connection details appear here';

  @override
  String get selectDnsQuery => 'Select a query';

  @override
  String get selectDnsQueryHint =>
      'Its answers, upstream and related connections appear here';

  @override
  String get relatedConnections => 'Related connections';

  @override
  String get upstream => 'Upstream';

  @override
  String get dnsQueryFields => 'Query';

  @override
  String dnsQueryAskedBy(String initiator) {
    return 'Asked by $initiator';
  }

  @override
  String get dnsConditionTip =>
      'Conditions on one field match any of them, on different fields all.';

  @override
  String dnsConditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String dnsConditionShows(String count) {
    return 'Queries shown: $count';
  }

  @override
  String get connectionPath => 'Path';

  @override
  String get processPath => 'Process path';

  @override
  String get proxyNode => 'Node';

  @override
  String get closingTime => 'Closed at';

  @override
  String processUid(int uid) {
    return 'UID $uid';
  }

  @override
  String get onlyThisApp => 'Only this app';

  @override
  String get onlyThisDomain => 'Only this domain';

  @override
  String get hideThisHost => 'Hide this host';

  @override
  String get copySummary => 'Copy summary';

  @override
  String get copyDomain => 'Copy domain';

  @override
  String get copyAnswers => 'Copy answers';

  @override
  String get viewHttp => 'View HTTP';

  @override
  String get inbound => 'Inbound';

  @override
  String get intranetIP => 'Intranet IP';

  @override
  String get view => 'View';

  @override
  String get cut => 'Cut';

  @override
  String get copy => 'Copy';

  @override
  String get clipboardWriteFailed =>
      'Couldn\'t copy to the clipboard. The selection may be too large';

  @override
  String get paste => 'Paste';

  @override
  String get testUrl => 'Test URL';

  @override
  String get delayTestTimeout => 'Delay test timeout';

  @override
  String get sync => 'Sync';

  @override
  String get exclude => 'Hide from recent tasks';

  @override
  String get compact => 'Compact';

  @override
  String get tab => 'Tab';

  @override
  String get list => 'List';

  @override
  String get delay => 'Delay';

  @override
  String get style => 'Style';

  @override
  String get size => 'Size';

  @override
  String get sort => 'Sort';

  @override
  String get columns => 'Columns';

  @override
  String get proxyGroup => 'Proxy group';

  @override
  String get go => 'Go';

  @override
  String get externalLink => 'External link';

  @override
  String get otherContributors => 'Other contributors';

  @override
  String get appIconDesign => 'App icon design';

  @override
  String get autoCloseConnections => 'Auto close connections';

  @override
  String get onlyStatisticsProxy => 'Only count proxy traffic';

  @override
  String get showNotificationStopAction => 'Stop button in notification';

  @override
  String get pureBlackMode => 'Pure black mode';

  @override
  String get sidebar => 'Sidebar';

  @override
  String get backgroundBlur => 'Background blur';

  @override
  String get liquidGlass => 'Liquid Glass';

  @override
  String get keepAliveIntervalDesc => 'TCP keep-alive interval';

  @override
  String get entries => ' entries';

  @override
  String get local => 'Local';

  @override
  String get remote => 'Remote';

  @override
  String get mode => 'Mode';

  @override
  String get time => 'Time';

  @override
  String get source => 'Source';

  @override
  String get action => 'Action';

  @override
  String get intelligentSelected => 'Smart selection';

  @override
  String get clipboardImport => 'Import from clipboard';

  @override
  String get clipboardNoPackageNames =>
      'No package names found in the clipboard';

  @override
  String get clipboardExport => 'Export to clipboard';

  @override
  String get layout => 'Layout';

  @override
  String get tight => 'Tight';

  @override
  String get standard => 'Standard';

  @override
  String get ultra => 'Ultra';

  @override
  String get loose => 'Loose';

  @override
  String get profilesSort => 'Sort profiles';

  @override
  String get start => 'Start';

  @override
  String get runTime => 'Run time';

  @override
  String get stop => 'Stop';

  @override
  String get key => 'Key';

  @override
  String get value => 'Value';

  @override
  String get options => 'Options';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get loopback => 'UWP loopback exemption';

  @override
  String get providers => 'External resources';

  @override
  String get proxyProviders => 'Proxy providers';

  @override
  String get ruleProviders => 'Rule providers';

  @override
  String get providerUrlTip => 'Only remote providers are supported';

  @override
  String get ruleSetEmptyTip => 'The rule set has no usable entries';

  @override
  String get ruleSetMixedTip =>
      'The rule set mixes domains and IP ranges, so its type cannot be told';

  @override
  String get ruleSetInvalidTip => 'This mrs file cannot be read';

  @override
  String get subscriptionInfo => 'Subscription info';

  @override
  String get server => 'Server';

  @override
  String get ntpInterval => 'Sync interval (minutes)';

  @override
  String get dialerProxy => 'Dialer proxy';

  @override
  String get writeToSystem => 'Write to system';

  @override
  String get writeToSystemDesc => 'Write to system has no effect on Android.';

  @override
  String get sniffer => 'Sniffer';

  @override
  String get overrideDestination => 'Override destination';

  @override
  String get forceDnsMapping => 'Force DNS mapping';

  @override
  String get parsePureIp => 'Parse pure IP';

  @override
  String get forceDomain => 'Force domains';

  @override
  String get forceDomainDesc =>
      'Force domains are sniffed too; other connections that already have a domain are left alone.';

  @override
  String get skipDomain => 'Skip domains';

  @override
  String get skipSrcAddress => 'Skip source addresses';

  @override
  String get skipDstAddress => 'Skip destination addresses';

  @override
  String get sniffProtocols => 'Protocols';

  @override
  String get ports => 'Ports';

  @override
  String get overrideEntries => 'Override entries';

  @override
  String get addOverrideEntry => 'Add override entry';

  @override
  String get dnsOverrideDesc =>
      'Added entries replace the DNS of URL and file profiles.';

  @override
  String get settingEntries => 'settings';

  @override
  String get addSettingEntry => 'Add setting';

  @override
  String get profileSettingsDesc =>
      'Applies to this profile only; anything not added uses its default.';

  @override
  String get healthCheck => 'Health check';

  @override
  String get discardChanges => 'Discard the changes?';

  @override
  String get quickEdit => 'Quick edit';

  @override
  String get status => 'Status';

  @override
  String get statusDesc => 'With DNS off, the system DNS is used.';

  @override
  String get respectRules => 'Respect rules';

  @override
  String get respectRulesDesc =>
      'Respect rules needs a Proxy Server Nameserver.';

  @override
  String get dnsMode => 'DNS mode';

  @override
  String get fakeipRange => 'Fake-IP range';

  @override
  String get fakeipFilter => 'Fake-IP filter';

  @override
  String get useHosts => 'Use hosts';

  @override
  String get useSystemHosts => 'Use system hosts';

  @override
  String get fallbackFilter => 'Fallback filter';

  @override
  String get domain => 'Domain';

  @override
  String get listenRoutingMark => 'Listen routing mark';

  @override
  String get listenRoutingMarkDesc =>
      'Listen routing mark works only on Linux.';

  @override
  String get ipv6Timeout => 'IPv6 timeout (ms)';

  @override
  String get cacheAlgorithm => 'Cache algorithm';

  @override
  String get cacheMaxSize => 'Cache size';

  @override
  String get fakeipRange6 => 'Fake-IP range (IPv6)';

  @override
  String get fakeipFilterMode => 'Fake-IP filter mode';

  @override
  String get fakeipTtl => 'Fake-IP TTL';

  @override
  String get reset => 'Reset';

  @override
  String get actionView => 'Show/Hide';

  @override
  String get actionStart => 'Start/Stop';

  @override
  String get actionMode => 'Switch mode';

  @override
  String get actionProxy => 'System proxy';

  @override
  String get actionTun => 'TUN';

  @override
  String get actionRuleMode => 'Rule mode';

  @override
  String get actionGlobalMode => 'Global mode';

  @override
  String get actionDirectMode => 'Direct mode';

  @override
  String get actionDelayTest => 'Test all delays';

  @override
  String get actionUpdateProfiles => 'Update profiles';

  @override
  String get disclaimer => 'Disclaimer';

  @override
  String get disclaimerDesc =>
      'Before using Verstro (\"the Software\"), please read this statement carefully and make sure you understand it.';

  @override
  String get disclaimerSoftwareTitle => 'Nature of the software';

  @override
  String get disclaimerSoftwareContent =>
      'Verstro is an open-source client for managing proxy configurations, routing by rule, and forwarding connections.';

  @override
  String get disclaimerNoServiceStatement =>
      'Use your own proxy configuration. Verstro also offers optional subscriptions.';

  @override
  String get disclaimerUsageTitle => 'About use';

  @override
  String get disclaimerUsageContent =>
      'Any commercial activity anyone carries out with the Software, including paid distribution, bundled sales, or use as part of a commercial service, is unrelated to the Software\'s developers, who do not endorse, support, or guarantee it.\n\nYou are responsible for complying with the laws where you live, and you bear the consequences of any unlawful use of the Software.';

  @override
  String get disclaimerResponsibilityTitle => 'Your responsibility';

  @override
  String get disclaimerResponsibilityContent =>
      'You are responsible for making sure that using the Software is lawful where you live, and you alone bear the legal responsibility for everything you do with it and its consequences.\n\nThe subscriptions, nodes, and configurations you import are your own choice. Whether their source is lawful, their content is safe, and their service is reliable is a matter between you and their providers.';

  @override
  String get disclaimerThirdPartyTitle => 'Third-party content';

  @override
  String get disclaimerThirdPartyContent =>
      'Subscription links, configuration files, rule sets, scripts, external resources, and external links are all provided by third parties. The developers cannot and do not review or guarantee their legality, accuracy, security, or availability.\n\nAny data leak, financial loss, account ban, or other loss caused by third-party content is to be settled between you and the third party; the developers bear no responsibility for it.';

  @override
  String get disclaimerWarrantyTitle => 'No warranty';

  @override
  String get disclaimerWarrantyContent =>
      'The Software is provided \"as is\" and \"as available\", without warranty of any kind, express or implied, including but not limited to warranties of merchantability, fitness for a particular purpose, non-infringement, uninterrupted availability, freedom from errors, or freedom from security vulnerabilities.\n\nThe developers do not guarantee that the Software will meet your needs or that it will run without interruption or error.';

  @override
  String get disclaimerLiabilityTitle => 'Limitation of liability';

  @override
  String get disclaimerLiabilityContent =>
      'To the maximum extent permitted by applicable law, neither the developers nor any contributor shall be liable for any direct, indirect, incidental, special, punitive, or consequential damages arising from the use of or inability to use the Software, including but not limited to data loss, device damage, network failures, business interruption, lost profits, or any resulting legal dispute, even if advised of the possibility of such damages.';

  @override
  String get disclaimerPrivacyTitle => 'Data collection and privacy';

  @override
  String get disclaimerPrivacyContent =>
      'The app stores imported proxy configurations and connection logs on your device. It contacts the services needed for the features you use, including profile providers and Verstro account, subscription, payment, and update services. See the privacy notice in About.';

  @override
  String get disclaimerLicenseTitle => 'Open-source license';

  @override
  String get disclaimerLicenseContent =>
      'The Software is open source under the GPL-3.0 license. Under that license you may run, study, modify, and distribute it; when you distribute the Software or a modified version, you must provide its source code under GPL-3.0 as well and keep the original copyright notices.\n\nThird-party components in the Software, including the Clash.Meta core, follow their own licenses. The original authors are not responsible for any problem arising from versions modified or distributed by others.';

  @override
  String get disclaimerChangesTitle => 'Changes to this statement';

  @override
  String get disclaimerChangesContent =>
      'This statement may be revised in later releases; each release carries the version that applies to it.';

  @override
  String get disclaimerAcceptTitle => 'Relation to the open-source license';

  @override
  String get disclaimerAcceptContent =>
      'This statement explains the nature, risks, and responsibilities of using the Software. It is not an additional term beyond GPL-3.0 and does not limit any right that license grants you, including to run, copy, modify, and distribute the Software. Where the two differ, GPL-3.0 prevails.';

  @override
  String get agree => 'Agree';

  @override
  String get hotkeyManagement => 'Hotkey management';

  @override
  String get hotkeyDesc =>
      'Global hotkeys work even while the window is hidden. Tap an action to record its key combination.';

  @override
  String get hotkeyNotSet => 'Not set';

  @override
  String get pressKeyboard => 'Press a key combination';

  @override
  String hotkeyNeedsModifier(Object modifiers) {
    return 'Include at least one of $modifiers';
  }

  @override
  String hotkeyConflictWith(Object action) {
    return 'Already used by “$action”. Saving moves it here.';
  }

  @override
  String get hotkeyUnavailable =>
      'Not registered, it may be taken by another app';

  @override
  String get remove => 'Remove';

  @override
  String get noNetwork => 'No network';

  @override
  String get exportLogs => 'Export logs';

  @override
  String get exportSuccess => 'Export successful';

  @override
  String get iconStyle => 'Icon style';

  @override
  String get iconStyleFilled => 'Filled';

  @override
  String get iconStylePlain => 'Plain';

  @override
  String get iconStyleHidden => 'Hidden';

  @override
  String get filter => 'Filter';

  @override
  String get hideTimeoutProxies => 'Hide timed-out proxies';

  @override
  String get stackMode => 'Stack mode';

  @override
  String get network => 'Network';

  @override
  String get bypassDomain => 'Bypass domains';

  @override
  String get pacMode => 'PAC mode';

  @override
  String get pacScript => 'PAC script';

  @override
  String get bypassDomainDesc =>
      'Bypass domains apply only while the system proxy is on.';

  @override
  String get bypassLocalWindowsOnly => 'Windows only: host names without a dot';

  @override
  String get resetTip => 'Are you sure you want to reset?';

  @override
  String get icon => 'Icon';

  @override
  String get noData => 'No data';

  @override
  String get fontFamily => 'Font family';

  @override
  String get installedFonts => 'Installed fonts';

  @override
  String get toggle => 'Toggle';

  @override
  String get system => 'System';

  @override
  String get routeAddress => 'Route addresses';

  @override
  String get interfaceNameMode => 'Outbound interface';

  @override
  String get interfaceNameModeClear => 'Clear';

  @override
  String get interfaceNameModeFollow => 'Follow config';

  @override
  String get interfaceNameModeCustom => 'Custom';

  @override
  String get interfaceName => 'Interface name';

  @override
  String get copyEnvVar => 'Copy environment variables';

  @override
  String get memoryInfo => 'Memory info';

  @override
  String get total => 'Total';

  @override
  String get releaseMemory => 'Release memory';

  @override
  String get memoryCoreHeapInuse => 'Heap in use';

  @override
  String get memoryCoreHeapIdle => 'Heap idle';

  @override
  String get memoryCoreStack => 'Goroutine stacks';

  @override
  String get memoryCoreRuntime => 'Runtime overhead';

  @override
  String get memoryCoreNotRunning => 'Core is not running';

  @override
  String get memoryAppResident => 'Resident memory';

  @override
  String get memoryAppShared => 'App & shared';

  @override
  String get memoryEstimateDesc =>
      'Estimated from process resident memory; it may differ from what the system reports.';

  @override
  String get memoryEstimateSharedDesc =>
      'The Core runs inside the app process. Its share is estimated from runtime stats, and the rest counts as app and shared memory.';

  @override
  String get memoryReleased => 'Memory released';

  @override
  String memoryReleasedSize(Object size) {
    return 'Released $size';
  }

  @override
  String get releaseMemoryFailed => 'Failed to release memory';

  @override
  String get dialog => 'Dialog';

  @override
  String get cancel => 'Cancel';

  @override
  String get fileIsUpdate => 'The file has been modified. Save the changes?';

  @override
  String get profileHasUpdate =>
      'The profile has been modified. Turn off auto update?';

  @override
  String get hasCacheChange => 'Cache the changes?';

  @override
  String get copySuccess => 'Copied successfully';

  @override
  String get copyLink => 'Copy link';

  @override
  String get exportFile => 'Export file';

  @override
  String get cacheCorrupt => 'The cache is corrupted. Clear it?';

  @override
  String get detectionTip => 'Relies on a third-party API; for reference only';

  @override
  String get listen => 'Listen';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get lineWrap => 'Word wrap';

  @override
  String get none => 'None';

  @override
  String get advancedConfig => 'Advanced configuration';

  @override
  String get addRule => 'Add rule';

  @override
  String get content => 'Content';

  @override
  String get ruleTarget => 'Rule target';

  @override
  String get exitDefault => 'Default';

  @override
  String get customExit => 'Custom exit';

  @override
  String get inputExitName => 'Enter the exit name';

  @override
  String get scriptFailed => 'The script failed';

  @override
  String get sourceIp => 'Source IP';

  @override
  String get noResolve => 'Don\'t resolve IP';

  @override
  String get saveChanges => 'Save the changes?';

  @override
  String get applyNow => 'Apply now';

  @override
  String get applied => 'Applied';

  @override
  String get cannotSave => 'Can\'t save';

  @override
  String get navigationBarStyle => 'Bottom bar';

  @override
  String get floating => 'Floating';

  @override
  String get docked => 'Docked';

  @override
  String get slide => 'Slide';

  @override
  String get fade => 'Fade';

  @override
  String get pureBlack => 'Pure black';

  @override
  String get customColor => 'Custom color';

  @override
  String get colorStyle => 'Color style';

  @override
  String get grid => 'Grid';

  @override
  String get spectrum => 'Spectrum';

  @override
  String get sliders => 'Sliders';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

  @override
  String get brightness => 'Brightness';

  @override
  String get hex => 'Hex';

  @override
  String get monochromeScheme => 'Monochrome';

  @override
  String get vividStyle => 'Vivid';

  @override
  String get tintedStyle => 'Tinted';

  @override
  String get softStyle => 'Soft';

  @override
  String get developerMode => 'Developer mode';

  @override
  String get developerModeEnableTip => 'Developer mode is enabled.';

  @override
  String get messageTest => 'Message test';

  @override
  String get messageTestTip => 'This is a message.';

  @override
  String get crashTest => 'Crash test';

  @override
  String get crashDetected => 'Crash detected';

  @override
  String crashDetectedTip(Object name) {
    return 'The app failed to finish launching twice in a row. To break the loop, the profile $name has been deselected and automatic setup was skipped. You can select it again at any time.';
  }

  @override
  String get launchInterrupted => 'Launch did not finish';

  @override
  String get launchInterruptedTip =>
      'The app exited unexpectedly while it was starting up last time. Automatic setup was skipped for this launch; you can start it manually to retry.';

  @override
  String get clearData => 'Clear data';

  @override
  String get textScale => 'Text scaling';

  @override
  String get textScalePreview => 'Text in the app will look like this';

  @override
  String get followSystem => 'Follow system';

  @override
  String get internet => 'Internet';

  @override
  String get systemApp => 'System apps';

  @override
  String get noNetworkApp => 'No-network apps';

  @override
  String get restoreStrategy => 'Restore strategy';

  @override
  String get restoreStrategyOverride => 'Override';

  @override
  String get restoreStrategyCompatible => 'Compatible';

  @override
  String get logsTest => 'Logs test';

  @override
  String emptyTip(Object label) {
    return '$label cannot be empty';
  }

  @override
  String urlTip(Object label) {
    return '$label must be a URL';
  }

  @override
  String get invalidLinkTip => 'Not a subscription link or a proxy share link';

  @override
  String numberTip(Object label) {
    return '$label must be a number';
  }

  @override
  String numberRangeTip(Object label, Object min, Object max) {
    return '$label must be between $min and $max';
  }

  @override
  String get interval => 'Interval';

  @override
  String existsTip(Object label) {
    return '$label already exists';
  }

  @override
  String maxLengthTip(Object label, Object max) {
    return '$label must be at most $max characters';
  }

  @override
  String get singleImport => 'Single import';

  @override
  String get batchImport => 'Batch import';

  @override
  String get batchUrlInputTip => 'One URL per line';

  @override
  String get batchLinkInputTip => 'One link per line';

  @override
  String batchPreviewTip(Object count, Object skipped) {
    return '$count to add, $skipped skipped as existing';
  }

  @override
  String lineIssueTip(Object line, Object message) {
    return 'Line $line: $message';
  }

  @override
  String singleValueTip(Object label) {
    return '$label must be a single item';
  }

  @override
  String deleteTip(Object label) {
    return 'Are you sure you want to delete this $label?';
  }

  @override
  String deleteMultipTip(Object label) {
    return 'Are you sure you want to delete the selected $label?';
  }

  @override
  String nullTip(Object label) {
    return 'No $label yet';
  }

  @override
  String get script => 'Script';

  @override
  String get color => 'Color';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get pleaseEnterScriptName => 'Please enter a script name';

  @override
  String get mixedPort => 'Mixed port';

  @override
  String get socksPort => 'SOCKS port';

  @override
  String get redirPort => 'Redir port';

  @override
  String get tproxyPort => 'TProxy port';

  @override
  String portTip(Object label) {
    return '$label must be between 1024 and 49151';
  }

  @override
  String get portConflictTip => 'Please enter a different port';

  @override
  String get import => 'Import';

  @override
  String get importFile => 'Import from file';

  @override
  String get importUrl => 'Import from URL';

  @override
  String get startFromScratch => 'Start from scratch';

  @override
  String details(Object label) {
    return '$label details';
  }

  @override
  String get creationTime => 'Creation time';

  @override
  String get process => 'Process';

  @override
  String get host => 'Host';

  @override
  String get destination => 'Destination';

  @override
  String get destinationGeoIP => 'Destination GeoIP';

  @override
  String get destinationIPASN => 'Destination IP ASN';

  @override
  String get specialProxy => 'Special proxy';

  @override
  String get specialRules => 'Special rules';

  @override
  String get remoteDestination => 'Remote destination';

  @override
  String get networkType => 'Network type';

  @override
  String get proxyChains => 'Proxy chain';

  @override
  String get log => 'Log';

  @override
  String get connection => 'Connection';

  @override
  String get request => 'Request';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting…';

  @override
  String get restartCoreTip => 'Are you sure you want to restart the core?';

  @override
  String get forceRestartCoreTip =>
      'Are you sure you want to force restart the core?';

  @override
  String get dnsHijacking => 'DNS hijacking';

  @override
  String get coreStatus => 'Core status';

  @override
  String get appendSystemDns => 'Append system DNS';

  @override
  String get editRule => 'Edit rule';

  @override
  String get addedRules => 'Added rules';

  @override
  String get addedRulesAfterScript =>
      'Inserted after the script runs, ahead of the profile\'s rules';

  @override
  String get controlGlobalAddedRules => 'Control global added rules';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get rulePresetBlockQuic => 'Block QUIC';

  @override
  String get rulePresetBlockStun => 'Block STUN';

  @override
  String get rulePresetBlockDot => 'Block DNS over TLS';

  @override
  String get rulePresetBlockLoopback => 'Block proxy loopback';

  @override
  String get rulePresetSystemServicesDirect => 'Apple and Microsoft direct';

  @override
  String get rulePresetBittorrentDirect => 'BitTorrent direct';

  @override
  String get rulePresetLanDirect => 'LAN direct';

  @override
  String get extendScript => 'Extend script';

  @override
  String get goToConfigureScript => 'Go to script configuration';

  @override
  String get goToConfigureAddedRules => 'Go to added rules configuration';

  @override
  String get editGlobalRules => 'Edit global rules';

  @override
  String get confirmForceCrashCore =>
      'Are you sure you want to force crash the core?';

  @override
  String get confirmClearAllData => 'Are you sure you want to clear all data?';

  @override
  String get loading => 'Loading…';

  @override
  String yearsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get justNow => 'Just now';

  @override
  String yearsAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}y ago',
    );
    return '$_temp0';
  }

  @override
  String monthsAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}mo ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}d ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}h ago',
    );
    return '$_temp0';
  }

  @override
  String minutesAgoShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}m ago',
    );
    return '$_temp0';
  }

  @override
  String get noLongerRemind => 'Don\'t remind me again';

  @override
  String get turnOn => 'Turn on';

  @override
  String get turnOff => 'Turn off';

  @override
  String get vpnConfigChangeDetected => 'VPN settings changed. Tap to restart';

  @override
  String get restart => 'Restart';

  @override
  String get speedStatistics => 'Speed statistics';

  @override
  String get resetPageChangesTip =>
      'This page has changes. Are you sure you want to reset?';

  @override
  String get customProfile => 'Custom';

  @override
  String get customResources => 'Custom';

  @override
  String get unknownNetworkError => 'Unknown network error';

  @override
  String get backupFromNewerVersion =>
      'This backup comes from a newer version of the app. Update the app before restoring it';

  @override
  String get networkTimeoutError =>
      'The request timed out. Check your network or proxy, then try again';

  @override
  String get networkHostLookupError =>
      'Couldn\'t resolve the server address. Check that the URL is correct and DNS is working';

  @override
  String get monochromeIcon => 'Monochrome icon';

  @override
  String get networkConnectionError =>
      'Couldn\'t connect to the server. Check your network connection or proxy settings';

  @override
  String get networkTlsError =>
      'Secure connection failed. The server\'s certificate may be invalid, or the connection is being intercepted';

  @override
  String get networkCancelledError => 'The request was cancelled';

  @override
  String networkAccessDeniedError(Object code) {
    return 'The server denied access (HTTP $code). The link may have expired, or the credentials are wrong';
  }

  @override
  String networkNotFoundError(Object code) {
    return 'Nothing was found at this address (HTTP $code). Check that the URL is correct';
  }

  @override
  String get networkRateLimitedError =>
      'Too many requests (HTTP 429). Wait a moment and try again';

  @override
  String networkServerError(Object code) {
    return 'The server ran into a problem (HTTP $code). Try again later';
  }

  @override
  String networkBadResponseError(Object code) {
    return 'The server rejected the request (HTTP $code)';
  }

  @override
  String networkRequestFailed(Object detail) {
    return 'Network request failed: $detail';
  }

  @override
  String get invalidBackupFile => 'Invalid backup file';

  @override
  String get pruneCache => 'Prune cache';

  @override
  String get backupAndRestore => 'Backup and restore';

  @override
  String get restore => 'Restore';

  @override
  String get restoreSuccess => 'Restore successful';

  @override
  String get restoreOnlyConfig => 'Restore profiles only';

  @override
  String get restoreAllData => 'Restore all data';

  @override
  String get addProfile => 'Add profile';

  @override
  String get delayTest => 'Delay test';

  @override
  String get proxyGroupEmpty => 'Proxy group is empty';

  @override
  String get confirmExitWindow =>
      'Are you sure you want to exit the current window?';

  @override
  String get optional => 'Optional';

  @override
  String get maxFailedTimes => 'Max failures';

  @override
  String get testInterval => 'Test interval';

  @override
  String get excludeFilter => 'Exclude filter';

  @override
  String get expectedStatus => 'Expected status';

  @override
  String get strategy => 'Strategy';

  @override
  String get tolerance => 'Tolerance';

  @override
  String get inputProxyGroupName => 'Enter the proxy group name';

  @override
  String get helperCorruptTip =>
      'Helper service unavailable; TUN mode cannot be enabled. Reinstall FlClash to restore it.';

  @override
  String get tunAuthorizationFailed =>
      'TUN could not be authorized, so it was turned off.';

  @override
  String get sudoPasswordTitle => 'Enter your password for sudo';

  @override
  String coreBlockedByPolicyTip(Object code) {
    return 'Windows refused to run FlClashCore.exe (error $code). An app control policy such as Smart App Control or AppLocker blocks unsigned programs; allow FlClash in that policy or turn it off, then try again.';
  }

  @override
  String get coreBlockedBySmartAppControlTip =>
      'Windows Smart App Control blocked FlClashCore.exe because it is not signed. Open Windows Security → App & browser control → Smart App Control settings, choose Off, then start FlClash again. Smart App Control cannot be turned back on without reinstalling Windows.';

  @override
  String get hideFromList => 'Hide from list';

  @override
  String get testWhenUsed => 'Test when used';

  @override
  String get disableUDP => 'Disable UDP';

  @override
  String get confirmDeleteProxyGroup =>
      'Are you sure you want to delete this proxy group?';

  @override
  String get ruleEmpty => 'Rule is empty';

  @override
  String get inputRuleContent => 'Enter the rule content';

  @override
  String get ruleSet => 'Rule set';

  @override
  String get selectRuleSet => 'Please select a rule set';

  @override
  String get splitStrategy => 'Split strategy';

  @override
  String get selectSplitStrategy => 'Please select a split strategy';

  @override
  String get noResolveHostname => 'Don\'t resolve hostname';

  @override
  String get matchSourceIp => 'Match source IP';

  @override
  String get basicInfo => 'Basic info';

  @override
  String get additionalParameters => 'Additional parameters';

  @override
  String get proxyType => 'Proxy type';

  @override
  String get basicStrategy => 'Basic strategies';

  @override
  String get editProxy => 'Edit proxy';

  @override
  String get addNodes => 'Add nodes';

  @override
  String get addProxyGroup => 'Add proxy group';

  @override
  String get editProxyGroup => 'Edit proxy group';

  @override
  String get iconUrl => 'Icon URL';

  @override
  String get iconRecords => 'Icon records';

  @override
  String get custom => 'Custom';

  @override
  String get ruleActionDomainDesc => 'Match the full domain';

  @override
  String get ruleActionDomainSuffixDesc => 'Match a domain suffix';

  @override
  String get ruleActionDomainKeywordDesc => 'Match a domain keyword';

  @override
  String get ruleActionDomainRegexDesc => 'Match a domain regex';

  @override
  String get ruleActionDomainWildcardDesc =>
      'Wildcard match; only * and ? are supported';

  @override
  String get ruleActionGeositeDesc => 'Match domains in Geosite';

  @override
  String get ruleActionIpCidrDesc => 'Match an IP address range';

  @override
  String get ruleActionIpCidr6Desc =>
      'Match an IP address range; IP-CIDR6 is just an alias';

  @override
  String get ruleActionIpSuffixDesc => 'Match an IP suffix range';

  @override
  String get ruleActionIpAsnDesc => 'Match the IP\'s ASN';

  @override
  String get ruleActionGeoipDesc => 'Match the IP\'s country code';

  @override
  String get ruleActionSrcGeoipDesc => 'Match the source IP\'s country code';

  @override
  String get ruleActionSrcIpAsnDesc => 'Match the source IP\'s ASN';

  @override
  String get ruleActionSrcIpCidrDesc => 'Match a source IP address range';

  @override
  String get ruleActionSrcIpSuffixDesc => 'Match a source IP suffix range';

  @override
  String get ruleActionDstPortDesc => 'Match the destination port range';

  @override
  String get ruleActionSrcPortDesc => 'Match the source port range';

  @override
  String get ruleActionInPortDesc => 'Match the inbound port';

  @override
  String get ruleActionInTypeDesc => 'Match the inbound type';

  @override
  String get ruleActionInUserDesc =>
      'Match the inbound username; separate multiple usernames with /';

  @override
  String get ruleActionInNameDesc => 'Match the inbound name';

  @override
  String get ruleActionRematchNameDesc =>
      'Match the rematch name; separate multiple names with /';

  @override
  String get ruleActionProcessPathDesc => 'Match by the full process path';

  @override
  String get ruleActionProcessPathRegexDesc => 'Match by process path regex';

  @override
  String get ruleActionProcessPathWildcardDesc =>
      'Match by process path wildcard; only * and ? are supported';

  @override
  String get ruleActionProcessNameDesc =>
      'Match by process name; matches the package name on Android';

  @override
  String get ruleActionProcessNameRegexDesc =>
      'Match by process name regex; matches the package name on Android';

  @override
  String get ruleActionProcessNameWildcardDesc =>
      'Match by process name wildcard; only * and ? are supported';

  @override
  String get ruleActionUidDesc => 'Match the Linux user ID';

  @override
  String get ruleActionNetworkDesc => 'Match TCP or UDP';

  @override
  String get ruleActionDscpDesc =>
      'Match the DSCP mark (tproxy UDP inbound only)';

  @override
  String get ruleActionRuleSetDesc =>
      'Reference a rule set; requires rule-providers';

  @override
  String get ruleActionAndDesc => 'Logical rule AND';

  @override
  String get ruleActionOrDesc => 'Logical rule OR';

  @override
  String get ruleActionNotDesc => 'Logical rule NOT';

  @override
  String get ruleActionSubRuleDesc =>
      'Match into a sub-rule; mind the parentheses';

  @override
  String get ruleActionMatchDesc => 'Match all requests, no conditions needed';

  @override
  String get contentNotEmpty => 'Content cannot be empty';

  @override
  String get splitStrategyNotEmpty => 'Split strategy cannot be empty';

  @override
  String get timeout => 'Timeout';

  @override
  String get delayFailed => 'Failed';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule is an invalid SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target is an invalid policy';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName is an invalid proxy provider';
  }

  @override
  String invalidRuleSet(Object ruleSet) {
    return '$ruleSet is an invalid rule set';
  }

  @override
  String get invalidNetworkContent => 'Only tcp or udp is supported';

  @override
  String get invalidRangeContent =>
      'Enter numbers or ranges such as 80 or 8000-9000, separated by /';

  @override
  String get invalidDscpContent => 'A DSCP mark cannot exceed 63';

  @override
  String get invalidCidrContent =>
      'Enter an IP range in CIDR form such as 192.168.0.0/16';

  @override
  String get invalidPortRangeContent =>
      'Enter a port or a range such as 443 or 8000-9000';

  @override
  String get invalidHostContent => 'Enter a domain or an IP address';

  @override
  String get invalidListenContent =>
      'Enter an address and port such as 0.0.0.0:1053';

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName is an invalid proxy';
  }

  @override
  String get locationPermissionRequired => 'Location permission required';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. Open System Settings > Privacy & Security\n2. Choose Location Services\n3. Find and check $appName in the list\n\nWhen you are done, return to the app to continue. Thank you for your cooperation.';
  }

  @override
  String get prerequisites => 'Prerequisites';

  @override
  String get ignoreBatteryOptimization => 'Ignore battery optimization';

  @override
  String get locationPermission => 'Location permission';

  @override
  String get locationPermissionDesc =>
      'The system requires location permission to read the Wi-Fi name. On Android choose \"Allow all the time\", otherwise the Wi-Fi name cannot be read while the app is in the background.';

  @override
  String get excludeSsids => 'Exclude SSIDs';

  @override
  String get excludeSsidsDesc =>
      'When connected to Wi-Fi with an excluded SSID, the app\'s running state switches automatically.';

  @override
  String get ssidsEmpty => 'SSIDs are empty';

  @override
  String get onDemand => 'On demand';

  @override
  String get locationPermissionDeniedMessage =>
      'Location permission was denied, so the current Wi-Fi name cannot be read. Please enable location permission manually in system settings.';

  @override
  String get addSsid => 'Add SSID';

  @override
  String get editSsid => 'Edit SSID';

  @override
  String get authorized => 'Authorized';

  @override
  String get tapToAuthorize => 'Tap to authorize';

  @override
  String get suspended => 'Suspended…';

  @override
  String get resourceUpdateInterval => 'Auto-update interval';

  @override
  String get resourceUpdateIntervalTip =>
      'The auto-update interval must be greater than 0';

  @override
  String get hours => 'hours';

  @override
  String get minutes => 'minutes';

  @override
  String get geoResources => 'Geo';

  @override
  String geoSkipped(Object name) {
    return '$name is already up to date';
  }

  @override
  String geoUpdated(Object name) {
    return '$name updated';
  }

  @override
  String secondsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String proxiesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label proxies',
      one: '1 proxy',
    );
    return '$_temp0';
  }

  @override
  String rulesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label rules',
      one: '1 rule',
    );
    return '$_temp0';
  }

  @override
  String proxyGroupsCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label proxy groups',
      one: '1 proxy group',
    );
    return '$_temp0';
  }

  @override
  String get changelogBreaking => 'Breaking changes';

  @override
  String get changelogFeatures => 'New features';

  @override
  String get changelogFixes => 'Bug fixes';

  @override
  String get changelogPerformance => 'Performance';

  @override
  String get changelogReverts => 'Reverts';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get minimize => 'Minimize';

  @override
  String get maximize => 'Maximize';

  @override
  String get unmaximize => 'Restore down';

  @override
  String get pinWindow => 'Pin window';

  @override
  String get unpinWindow => 'Unpin window';

  @override
  String get exitFullScreen => 'Exit full screen';

  @override
  String get torch => 'Flashlight';

  @override
  String get pickFromAlbum => 'Choose from album';

  @override
  String get scrollToSelected => 'Scroll to selected';

  @override
  String get showMore => 'Expand';

  @override
  String get showLess => 'Collapse';

  @override
  String get previousMatch => 'Previous match';

  @override
  String get nextMatch => 'Next match';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No matching results';

  @override
  String get noActiveConnections => 'No active connections';

  @override
  String get noFailedConnections => 'No failed connections';

  @override
  String get noFailedDnsQueries => 'No failed DNS queries';

  @override
  String get noCachedDnsQueries => 'No DNS queries answered from cache';

  @override
  String get noFailedHttpRequests => 'No failed HTTP requests';

  @override
  String get noRewrittenHttpRequests => 'No rewritten HTTP requests';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get authorize => 'Authorize';

  @override
  String get installedAppsPermissionRequired => 'App list permission required';

  @override
  String get installedAppsPermissionDesc =>
      'This system hides the installed app list until the permission is granted. Authorize it to configure the per-app proxy.';

  @override
  String get installedAppsPermissionDeniedMessage =>
      'The app list permission was denied, so installed apps cannot be listed. Please grant it manually in system settings.';

  @override
  String get outboundIp => 'Outbound IP';

  @override
  String get ipAddress => 'IP address';

  @override
  String get ipQualityLevel => 'Level';

  @override
  String get ipQualityGood => 'Good';

  @override
  String get ipQualityNormal => 'Normal';

  @override
  String get ipQualityRisky => 'Risky';

  @override
  String get ipType => 'Type';

  @override
  String get ipTypeResidential => 'Residential';

  @override
  String get ipTypeMobile => 'Mobile network';

  @override
  String get ipTypeBusiness => 'Business';

  @override
  String get ipTypeHosting => 'Data center';

  @override
  String get ipFlags => 'Flags';

  @override
  String get ipFlagProxy => 'Proxy';

  @override
  String get ipFlagVpn => 'VPN';

  @override
  String get ipFlagTor => 'Tor';

  @override
  String get ipFlagAbuser => 'Abuse history';

  @override
  String get ipOrganization => 'Organization';

  @override
  String get ipAsn => 'ASN';

  @override
  String get ipQualitySource => 'Answered by';

  @override
  String get ipQualitySources => 'Sources';

  @override
  String get ipQualityFailed => 'Couldn\'t determine the IP type';

  @override
  String get ipQualityRetry => 'Check again';

  @override
  String get ipSourceNoType => 'No type';

  @override
  String get ipSourceRateLimited => 'Rate limited';

  @override
  String get ipSourceIpMismatch => 'Different outbound IP';

  @override
  String get hideIp => 'Hide IP';

  @override
  String get editorUnavailable => 'Editor unavailable';

  @override
  String get replace => 'Replace';

  @override
  String get replaceAll => 'Replace all';

  @override
  String get cameraPermissionRequired => 'Camera permission required';

  @override
  String get cameraPermissionDesc =>
      'Allow camera access in system settings to scan QR codes, or choose a QR code image from the album.';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get retry => 'Retry';

  @override
  String get invalidProfileQrcode =>
      'This QR code doesn\'t contain a profile link';

  @override
  String get dnsQueries => 'DNS queries';

  @override
  String get recordType => 'Record type';

  @override
  String get answers => 'Answers';

  @override
  String get responseCode => 'Response code';

  @override
  String get error => 'Error';

  @override
  String get initiator => 'Initiator';

  @override
  String get cache => 'Cache';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get nonTextProviderFile => 'This external resource is not a text file';

  @override
  String get addCustomProxy => 'Add proxy';

  @override
  String get definitionNotMap =>
      'The configuration must be a YAML mapping with a name and a type';

  @override
  String get ruleTextInvalid =>
      'The rule must start with a supported type, such as DOMAIN,example.com,DIRECT';

  @override
  String get ruleListInvalid =>
      'The rules must be a YAML list with one rule per item, such as - DOMAIN,example.com,DIRECT';

  @override
  String get shareLinksInvalid => 'No proxy could be read from the links';

  @override
  String shareLinkUnreadable(Object link) {
    return 'No proxy could be read from $link';
  }

  @override
  String proxiesProfileLabel(Object name, Object count) {
    return '$name and others ($count proxies)';
  }

  @override
  String get singleShareLinkOnly =>
      'Enter one link here; edit several from the quick edit of the list';

  @override
  String get username => 'Username';

  @override
  String get emptyFallback => 'Empty fallback';

  @override
  String get defaultSelected => 'Default selection';

  @override
  String get hashByInUser => 'Hash by inbound user';

  @override
  String get appProxiesEmpty => 'No local proxies';

  @override
  String get nodes => 'Nodes';

  @override
  String get localProxies => 'Local proxies';

  @override
  String get customIssueEmptyName => 'The name is empty';

  @override
  String customIssueReservedName(Object name) {
    return '$name is a built-in policy name and cannot be used here';
  }

  @override
  String customIssueDuplicateName(Object name) {
    return 'The name $name is already used by another proxy or proxy group';
  }

  @override
  String customIssueCoreRejected(Object message) {
    return 'The core cannot parse this proxy: $message';
  }

  @override
  String customIssueMissingProxies(Object names) {
    return 'These proxies or policies do not exist: $names';
  }

  @override
  String customIssueMissingProviders(Object names) {
    return 'These proxy providers do not exist: $names';
  }

  @override
  String get customIssueNoProxySource =>
      'No proxies or proxy providers are selected, so the core rejects this group';

  @override
  String customIssueGroupLoop(Object path) {
    return 'Proxy groups reference each other in a loop: $path';
  }

  @override
  String customIssueInvalidEmptyFallback(Object name) {
    return 'The empty fallback must be a proxy, but $name does not exist or is a proxy group';
  }

  @override
  String customIssueInvalidFilter(Object name, Object message) {
    return '$name is not a valid regex: $message';
  }

  @override
  String customIssueMissingDialer(Object name) {
    return 'The dialer proxy $name does not exist';
  }

  @override
  String customIssueDialerLoop(Object proxy, Object target) {
    return '$proxy dials through $target, which leads back to $proxy, so the dial loops';
  }

  @override
  String dialerProxyLoopStopped(Object name) {
    return 'Dialing through $name leads back to the proxy that uses it, so the connection was stopped';
  }

  @override
  String customIssuesSummary(Object count) {
    return '$count items have problems, and applying this profile may fail';
  }

  @override
  String providerInUse(Object label, Object profiles) {
    return '$label is still used by $profiles, which will not work properly once it is deleted. Are you sure you want to delete it?';
  }

  @override
  String proxyGroupInUse(Object label) {
    return '$label is still named by rules, proxy groups, dialer proxies, DNS or NTP in this profile, which stop working once it is deleted. Are you sure you want to delete it?';
  }

  @override
  String proxiesRemovedTip(Object removed) {
    return 'These proxies will be deleted: $removed. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?';
  }

  @override
  String proxiesReplacedTip(Object removed, Object added) {
    return 'These proxies will be deleted: $removed. These will be added: $added. A line whose name changed counts as a new proxy, and custom profiles naming the deleted ones will flag them as missing. Apply anyway?';
  }

  @override
  String get fontSize => 'Size';

  @override
  String get large => 'Large';

  @override
  String get extraLarge => 'Extra large';

  @override
  String get switchProfile => 'Switch profile';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get filters => 'Filters';

  @override
  String get label => 'Label';

  @override
  String get regex => 'Regex';

  @override
  String get matchCase => 'Match case';

  @override
  String get iconSets => 'Icon sets';

  @override
  String get invalidIconSet => 'Not a valid icon set';

  @override
  String get recommendedIcons => 'Suggested';

  @override
  String get localImage => 'Local image';

  @override
  String get iconSetsEmptyTip =>
      'No icon sets yet. Add them in Custom profile resources → Icon sets';

  @override
  String get outbound => 'Outbound';

  @override
  String get strictRoute => 'Strict route';

  @override
  String get congestionController => 'TCP congestion control';

  @override
  String get congestionControllerDesc =>
      'TCP congestion control works only with the mips stack.';

  @override
  String get routeExcludeAddress => 'Route exclude addresses';

  @override
  String get keepAliveIdle => 'TCP keep-alive idle';

  @override
  String get disableKeepAlive => 'Disable TCP keep-alive';

  @override
  String get routingMark => 'Routing mark';

  @override
  String get strictRouteDesc =>
      'With IPv6 off, strict route also blocks this device’s IPv6 connections.';

  @override
  String get initFailed => 'Startup failed';

  @override
  String get initFailedTip =>
      'FlClash ran into an error while starting and can\'t continue. Copy the details to report the problem. If it keeps happening, clearing the data usually lets the app start again.';

  @override
  String get errorDetails => 'Error details';

  @override
  String get stackTrace => 'Stack trace';

  @override
  String get clearDataAndExitTip =>
      'This deletes all profiles, settings, and local data, then closes the app. Open it again to start fresh.';

  @override
  String clearDataFailed(Object detail) {
    return 'Couldn\'t clear the data: $detail';
  }

  @override
  String get bypassPrivateRoute => 'Bypass private addresses';

  @override
  String get disableIcmpForwarding => 'Disable ICMP forwarding';

  @override
  String get disableIcmpForwardingDesc =>
      'With ICMP forwarding disabled, ping no longer shows the real latency.';

  @override
  String get excludeInterface => 'Excluded interfaces';

  @override
  String get includeInterface => 'Included interfaces';

  @override
  String get includeInterfaceDesc =>
      'Once set, excluded interfaces no longer apply.';

  @override
  String get includeUid => 'Included user IDs';

  @override
  String get excludeUid => 'Excluded user IDs';

  @override
  String get excludeSrcPort => 'Excluded source ports';

  @override
  String get excludeDstPort => 'Excluded destination ports';

  @override
  String get udpTimeout => 'UDP timeout';

  @override
  String get udpTimeoutDesc =>
      'The UDP timeout is in seconds and works only with the gvisor, system and mixed stacks.';

  @override
  String get dnsHijackDesc =>
      'Without this entry, TUN hijacks every DNS query to port 53 (any:53).';

  @override
  String get tunOverrideDesc =>
      'Added entries override every profile; a custom profile’s own entries win.';

  @override
  String get generalOverrideDesc =>
      'Added entries replace every profile’s own setting.';

  @override
  String get profileTunSettingsDesc =>
      'For this profile only; wins over the TUN overrides in network settings.';

  @override
  String settingsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settings',
      one: '1 setting',
    );
    return '$_temp0';
  }

  @override
  String sectionsInEffect(Object count) {
    return '$count in effect';
  }

  @override
  String itemsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get additionalPrefix => 'Name prefix';

  @override
  String get additionalSuffix => 'Name suffix';

  @override
  String get skipCertVerify => 'Skip certificate verification';

  @override
  String get ipVersion => 'IP version';

  @override
  String get addFilters => 'Add filters';

  @override
  String failedItem(Object label, Object message) {
    return '$label: $message';
  }

  @override
  String failedCount(Object count) {
    return '$count items failed. Tap to view';
  }

  @override
  String get importConfigInvalid =>
      'This file is not a config that can be imported';

  @override
  String get importConfigReplaceTip =>
      'Importing replaces the proxy groups, rules and settings this profile has now';

  @override
  String get networkName => 'Network name';

  @override
  String get networkSecret => 'Network secret';

  @override
  String get peers => 'Peers';

  @override
  String get virtualIpv4 => 'Virtual IPv4';

  @override
  String get hostname => 'Hostname';

  @override
  String get exitNodes => 'Exit nodes';

  @override
  String get cipher => 'Cipher';

  @override
  String get protocol => 'Protocol';

  @override
  String get protocolParam => 'Protocol parameter';

  @override
  String get obfs => 'Obfuscation';

  @override
  String get obfsParam => 'Obfuscation parameter';

  @override
  String get obfsPassword => 'Obfuscation password';

  @override
  String get obfsMode => 'Obfuscation mode';

  @override
  String get obfsHost => 'Obfuscation host';

  @override
  String get plugin => 'Plugin';

  @override
  String get pluginMode => 'Plugin mode';

  @override
  String get pluginHost => 'Plugin host';

  @override
  String get pluginPath => 'Plugin path';

  @override
  String get pluginUsername => 'Plugin username';

  @override
  String get pluginPassword => 'Plugin password';

  @override
  String get pluginCipher => 'Plugin cipher';

  @override
  String get privateKey => 'Private key';

  @override
  String get publicKey => 'Public key';

  @override
  String get privateKeyPassphrase => 'Private key passphrase';

  @override
  String get preSharedKey => 'Pre-shared key';

  @override
  String get secretKey => 'Key';

  @override
  String get transport => 'Transport';

  @override
  String get uploadBandwidth => 'Upload bandwidth';

  @override
  String get downloadBandwidth => 'Download bandwidth';

  @override
  String get protocolVersion => 'Protocol version';

  @override
  String get portHopping => 'Port hopping';

  @override
  String get hopInterval => 'Hop interval';

  @override
  String get congestionControl => 'Congestion control';

  @override
  String get udpRelayMode => 'UDP relay mode';

  @override
  String get allowedIps => 'Allowed IPs';

  @override
  String get remoteDnsResolve => 'Remote DNS resolution';

  @override
  String get clientFingerprint => 'Client fingerprint';

  @override
  String get requestHeaders => 'Request headers';

  @override
  String transportHeaders(Object transport) {
    return '$transport Headers';
  }

  @override
  String get required => 'Required';

  @override
  String get ageSecretKey => 'Age secret key';

  @override
  String get ageEncryptedProfile => 'Encrypted profile';

  @override
  String get ageSecretKeyRequiredTip =>
      'This profile is encrypted with age and needs an age secret key to decrypt';

  @override
  String get currentOutboundDesc =>
      'Holds the start button and can\'t be removed';

  @override
  String get running => 'Running';

  @override
  String get root => 'Root';

  @override
  String get notRunning => 'Not running';

  @override
  String trafficPeak(Object value) {
    return 'Peak $value';
  }

  @override
  String trafficTotal(Object value) {
    return 'Total $value';
  }

  @override
  String get ipQualityShort => 'Quality';

  @override
  String get ipTypeUnknown => 'Unknown type';

  @override
  String get tapIconToRetry => 'Tap the icon to retry';

  @override
  String get networkTakeover => 'Traffic takeover';

  @override
  String portValue(Object port) {
    return 'Port $port';
  }

  @override
  String serviceAbnormalCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues',
      one: '1 issue',
    );
    return '$_temp0';
  }

  @override
  String get serviceAllAvailable => 'All available';

  @override
  String get serviceShownOnDashboard => 'Shown on the dashboard';

  @override
  String groupTimeoutCount(Object count) {
    return '$count timed out';
  }

  @override
  String get groupCountUnit => 'groups';

  @override
  String groupCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get proxyGroupsAfterStart =>
      'Groups show up here once the core starts';

  @override
  String get usedShort => 'used';

  @override
  String profileUpdatedAt(Object time) {
    return 'Updated $time';
  }

  @override
  String profileExpiresIn(Object date, num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Expires $date, $_temp0 left';
  }

  @override
  String profileDaysLeft(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get target => 'Target';

  @override
  String get outboundExit => 'Exit';

  @override
  String get duration => 'Duration';

  @override
  String get traffic => 'Traffic';

  @override
  String get totalDownload => 'Downloaded';

  @override
  String get totalUpload => 'Uploaded';

  @override
  String get initiatorShort => 'From';

  @override
  String get result => 'Result';

  @override
  String get elapsed => 'Took';

  @override
  String get connectionStats => 'Connection stats';

  @override
  String get connectionStatsDesc =>
      'Live connections, recent requests and DNS queries';

  @override
  String get memoryInfoDesc => 'Memory the app and the core use';

  @override
  String get editDashboard => 'Edit dashboard';

  @override
  String get done => 'Done';

  @override
  String get dashboardAddableSection => 'Available to add';

  @override
  String customImportDroppedSubRules(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$label SUB-RULE rules were dropped, since custom profiles do not support sub-rules',
      one:
          '1 SUB-RULE rule was dropped, since custom profiles do not support sub-rules',
    );
    return '$_temp0';
  }

  @override
  String get autoInclude => 'Auto-include';

  @override
  String get allReferencedProxies => 'All referenced proxies';

  @override
  String get allReferencedProxyProviders => 'All referenced proxy providers';

  @override
  String get clearDnsCache => 'Clear DNS cache';

  @override
  String get dnsCacheCleared => 'DNS cache cleared';

  @override
  String get clearDnsCacheFailed => 'Failed to clear DNS cache';

  @override
  String get select => 'Select';

  @override
  String get preferred => 'Preferred';

  @override
  String get addToLocalProxies => 'Add to local proxies';

  @override
  String addedToLocalProxies(Object name) {
    return 'Added $name to local proxies';
  }

  @override
  String alreadyInLocalProxies(Object name) {
    return '$name is already in local proxies';
  }

  @override
  String get mitm => 'MITM';

  @override
  String get httpsDecryption => 'HTTPS decryption';

  @override
  String get httpCapture => 'HTTP capture';

  @override
  String get httpCaptureNoHosts =>
      'Nothing is recorded until hosts are added under Hostname.';

  @override
  String get httpCaptureLimit => 'Maximum records';

  @override
  String get httpCaptureMemoryOnly => 'Kept in memory only';

  @override
  String get httpRequests => 'HTTP requests';

  @override
  String httpRequestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count HTTP requests',
      one: '1 HTTP request',
    );
    return '$_temp0';
  }

  @override
  String latestHttpRequest(String request) {
    return 'Latest $request';
  }

  @override
  String get httpRequestsMissing =>
      'Requests made before capture was on, or since cleared, are not listed.';

  @override
  String get noHttpRequests => 'No requests yet';

  @override
  String get noHttpRequestsHint =>
      'This connection is decrypted, and the HTTP requests on it will appear here';

  @override
  String get httpRequestCleared => 'This request is no longer kept';

  @override
  String get httpCaptureOff => 'Capture is off';

  @override
  String get inProgress => 'In progress';

  @override
  String get method => 'Method';

  @override
  String get originalUrl => 'Original URL';

  @override
  String get httpTiming => 'Timing';

  @override
  String get httpWaiting => 'Waiting';

  @override
  String get httpReceiving => 'Receiving';

  @override
  String get requestBody => 'Request body';

  @override
  String get response => 'Response';

  @override
  String get responseBody => 'Response body';

  @override
  String get responseHeaders => 'Response headers';

  @override
  String get matchedRules => 'Matched rules';

  @override
  String get overview => 'Overview';

  @override
  String get viewAll => 'View all';

  @override
  String get copyAsBase64 => 'Copy as Base64';

  @override
  String get copyAsCurl => 'Copy as cURL';

  @override
  String get closeConnection => 'Close connection';

  @override
  String get copyHost => 'Copy host';

  @override
  String get copyDestination => 'Copy destination';

  @override
  String get copyRequest => 'Copy request';

  @override
  String get copyResponse => 'Copy response';

  @override
  String get copyResponseBody => 'Copy response body';

  @override
  String get httpBodyProtobufGuess =>
      'Read as Protobuf without its schema: field numbers only, and the types are guesses.';

  @override
  String get exportHar => 'Export HAR';

  @override
  String get mitmAddRejectRule => 'Add a reject rule';

  @override
  String get mitmAddMapLocalRule => 'Add a map local rule';

  @override
  String get httpExportPrivateTitle => 'Contains private data';

  @override
  String get httpExportPrivate =>
      'A request can carry cookies, tokens, passwords and form contents. Check what you share, and with whom.';

  @override
  String get mitmRuleCopiedForStash =>
      'This module is a Stash override, so the rule was copied for you to add by hand.';

  @override
  String get binaryData => 'Binary data';

  @override
  String get httpBodyNotKept => 'Not recorded while memory was short.';

  @override
  String get httpBodyTruncated => 'Only the start of this body was recorded.';

  @override
  String httpBodyUndecoded(Object encoding) {
    return 'Could not decode $encoding, so this is the data as it was sent.';
  }

  @override
  String get mitmEnableTip =>
      'FlClash will be able to read everything sent to the decrypted hosts, cookies and passwords included. Turn this on only for hosts you mean to rewrite.';

  @override
  String get generateCertificate => 'Generate certificate';

  @override
  String get regenerateCertificate => 'Regenerate certificate';

  @override
  String get regenerateCertificateTip =>
      'The new certificate replaces the current one, which FlClash takes out of this device\'s trusted roots where it can. Every other device that trusts the current one has to install the new one.';

  @override
  String get exportCertificate => 'Export certificate';

  @override
  String get installCertificate => 'Install to system';

  @override
  String get installCertificateSuccess => 'Certificate installed';

  @override
  String validUntil(Object date) {
    return 'Valid until $date';
  }

  @override
  String get mitmCertificateExportTip =>
      'Export it and trust it on the devices you want to decrypt.';

  @override
  String get mitmTrustReady => 'Trusted';

  @override
  String get mitmTrustUntrusted => 'Not fully trusted';

  @override
  String get mitmTrustNotInstalled => 'Not installed';

  @override
  String get mitmTrustChecking => 'Checking…';

  @override
  String get mitmCertificateAndroidReadyTip =>
      'Only apps that trust user certificates, mostly browsers, are decrypted.';

  @override
  String get mitmAndroidRootDesc =>
      'Without root, only apps that trust user certificates are decrypted.';

  @override
  String get mitmCertificateLinuxTip =>
      'Flatpak browsers need the exported certificate imported by hand.';

  @override
  String mitmCertutilMissing(Object command) {
    return 'Chrome and Firefox keep their own certificate stores, which need certutil: $command';
  }

  @override
  String mitmMissingStores(Object stores) {
    return 'Not yet in: $stores';
  }

  @override
  String get httpRequestsReadFailed => 'Couldn\'t read the requests';

  @override
  String get requestBodyReadFailed => 'Couldn\'t read the request body';

  @override
  String get responseBodyReadFailed => 'Couldn\'t read the response body';

  @override
  String mitmGrpcOverLimit(Object size) {
    return 'Inflates past $size MB; shown compressed';
  }

  @override
  String mitmUntrustedStores(Object stores) {
    return 'Installed but not trusted in: $stores';
  }

  @override
  String get mitmSystemStoreFailed =>
      'Adding the certificate to the system\'s trusted roots failed';

  @override
  String get mitmRootUntilReboot =>
      'No Magisk, KernelSU or APatch was found to keep the certificate. Install it again after the device restarts.';

  @override
  String get mitmRootPendingReboot =>
      'The certificate takes effect after the device restarts.';

  @override
  String get mitmInstallSystemCaTip =>
      'Root was found, so the certificate goes into the system\'s trusted certificates as a FlClash MITM CA module for Magisk, KernelSU or APatch. Every app on this device will then trust it, and anyone holding its private key could decrypt this device\'s HTTPS traffic. To undo it, regenerate the certificate or remove the module in the root manager and restart. If root is denied, it is installed as a user certificate instead.';

  @override
  String get mitmInstallUserCaTip =>
      'No root was found, so the certificate can only be installed as a user certificate. Only apps that trust user certificates, mostly browsers, are decrypted; other apps fail on the hosts you list, so leave those hosts out. On Android 11 and later you finish the install yourself in system settings.';

  @override
  String mitmCertificateSavedTip(Object fileName) {
    return 'Saved $fileName to Downloads. Install it in Settings under Security › Encryption & credentials › Install a certificate › CA certificate.';
  }

  @override
  String get openSettings => 'Open settings';

  @override
  String mitmRemoveOldCertificateTip(Object name) {
    return 'Remove the old certificate, $name, in Settings under Security › Encryption & credentials › Trusted credentials › User, then install the new one.';
  }

  @override
  String mitmOldCertificateLeftTip(Object name) {
    return 'The old certificate, $name, could not be removed. Remove it from the trusted roots yourself.';
  }

  @override
  String mitmOldSystemCertificateLeftTip(Object name) {
    return 'The old certificate, $name, is still among the system\'s trusted CAs. Allow FlClash root access in your root manager and regenerate, or remove the FlClash MITM CA module there and restart.';
  }

  @override
  String get removeCertificate => 'Remove certificate';

  @override
  String get removeCertificateSuccess => 'Certificate removed';

  @override
  String get mitmSystemStoreRemoveFailed =>
      'Removing the certificate from the system\'s trusted roots failed';

  @override
  String get mitmRemoveInSettings => 'Remove in Settings';

  @override
  String mitmRemoveUserCertificateTip(Object name) {
    return 'Android doesn\'t let apps remove user certificates. Remove $name in Settings under Security › Encryption & credentials › Trusted credentials › User.';
  }

  @override
  String get mitmCannotRemove => 'Can\'t remove';

  @override
  String get mitmRemoveSystemCertificateTip =>
      'The FlClash MITM CA root module added the certificate to the system. Allow FlClash root access in your root manager and try again, or remove the module there and restart.';

  @override
  String get mitmDecryptHost => 'Decrypt this host';

  @override
  String mitmDecryptHostTip(Object host) {
    return 'Add $host to the hostname list? FlClash can then read what is sent to it, cookies and passwords included.';
  }

  @override
  String get mitmClientRefusedCertificate =>
      'The client refused the certificate. Install the CA, or exclude this host if the app pins its certificate.';

  @override
  String get mitmExcludeHost => 'Exclude from decryption';

  @override
  String mitmExcludeHostTip(Object host) {
    return 'Add -$host to the top of the hostname list? The host is then never decrypted.';
  }

  @override
  String get urlRewrite => 'URL rewrite';

  @override
  String get headerRewrite => 'Header rewrite';

  @override
  String get bodyRewrite => 'Body rewrite';

  @override
  String get mapLocal => 'Map local';

  @override
  String get requestBodyMock => 'Request body mock';

  @override
  String get clientSourceAddress => 'Client addresses';

  @override
  String get skipVerifyHostname => 'Hosts without certificate checks';

  @override
  String get mitmModules => 'Modules';

  @override
  String get mitmModule => 'Module';

  @override
  String get mitmModuleInvalid =>
      'This is not a Surge module, a Loon plugin, a Quantumult X snippet or a Stash override';

  @override
  String get arguments => 'Arguments';

  @override
  String get mitmRoutingRules => 'Routing rules';

  @override
  String get mitmIgnoredLines => 'Ignored lines';

  @override
  String get mitmModuleRulesDesc => 'Matched before the profile’s rules.';

  @override
  String get mitmRequestRulesDesc =>
      'URL-REGEX and USER-AGENT rules run as URL rewrites, on HTTPS only for listed hosts.';

  @override
  String mitmModuleSystemTip(Object system) {
    return 'Written for $system; some lines may not match apps on this device.';
  }

  @override
  String mitmModuleRequirementTip(Object requirement) {
    return 'The module requires $requirement, which this device does not meet; it may not work as intended.';
  }

  @override
  String mitmExitModules(Object modules) {
    return 'From modules: $modules';
  }

  @override
  String get mitmModuleRiskTitle => 'Turn on this module?';

  @override
  String get mitmNetworkRisk =>
      'While on, it overrides these network settings.';

  @override
  String mitmSkipVerifyRisk(Object hosts) {
    return 'Turning it on stops checking the certificates of these hosts\' servers, so a server posing as one of them goes unnoticed: $hosts';
  }

  @override
  String mitmClientSourceRisk(Object addresses) {
    return 'It decrypts only for these clients: $addresses. With TUN on, this device\'s apps reach FlClash from the TUN\'s address, so they may be left out.';
  }

  @override
  String get mitmClientSourceTunTip =>
      'With TUN on, include its address to decrypt this device’s apps.';

  @override
  String get mitmNetworkChanges => 'Network settings';

  @override
  String mitmChangeReplace(Object values) {
    return 'Replaced with $values';
  }

  @override
  String mitmChangeInsert(Object values) {
    return 'Adds $values first';
  }

  @override
  String mitmChangeAppend(Object values) {
    return 'Adds $values';
  }

  @override
  String get mitmChangeOverridesYours => 'Goes over your setting';

  @override
  String mitmChangeReplacedBy(Object module) {
    return 'Overridden by the module $module';
  }

  @override
  String mitmSkipSection(Object section) {
    return 'The [$section] section is not supported';
  }

  @override
  String get mitmSkipSetting => 'This setting is not supported';

  @override
  String get mitmSkipScriptType => 'This script type is not supported';

  @override
  String get mitmSkipRule => 'This rule type is not supported';

  @override
  String get mitmSkipHttpRulePolicy =>
      'URL-REGEX and USER-AGENT rules only take a REJECT policy';

  @override
  String get mitmSkipFinalRule =>
      'Module rules go first, so a final rule would hide every rule after it';

  @override
  String get mitmSkipDeviceRule =>
      'This rule needs device or network details FlClash cannot read';

  @override
  String get mitmSkipRequirement =>
      'This line’s requirement is not met on this device';

  @override
  String get mitmSkipManagedCa =>
      'FlClash manages the CA certificate; a module cannot change it';

  @override
  String get mitmSkipProxies =>
      'A module cannot change proxies or proxy groups';

  @override
  String get mitmSkipAppOnly =>
      'A feature of the app this was written for that FlClash does not have';

  @override
  String get mitmSkipReflect =>
      'FlClash cannot send packets back to their sender';

  @override
  String get mitmSkipConditional => 'Conditional rewrites are not supported';

  @override
  String get mitmSkipSkipVerifyAll =>
      'Certificate checks are not turned off for every host';

  @override
  String get mitmSkipRelativeData =>
      'The file this line names is not attached; use a URL or attach it';

  @override
  String get mitmSkipNotDownloaded => 'Its file has not been downloaded';

  @override
  String get mitmSkipUnreadable => 'This line cannot be read';

  @override
  String get mitmAddLocalFile => 'Add a local file';

  @override
  String get mitmNewModule => 'New module';

  @override
  String get mitmAttachments => 'Attachments';

  @override
  String get mitmAttachmentsDesc =>
      'Lines refer to attachments by file name, as in script-path=a.js.';

  @override
  String mitmFileTooLarge(Object size) {
    return 'The file is larger than $size MB';
  }

  @override
  String get mitmSkipDisabled => 'Turned off by an argument';

  @override
  String get mitmSkipEvent => 'This event is not supported';

  @override
  String get mitmRunScript => 'Run now';

  @override
  String get mitmScriptCron => 'Scheduled';

  @override
  String get mitmScriptEvent => 'Event';

  @override
  String get mitmScriptGeneric => 'Generic';

  @override
  String get mitmExcluded => 'Excluded';

  @override
  String get mitmScriptNoOutput => 'The script finished without output';

  @override
  String get mitmScriptRiskTitle => 'Run this module\'s scripts?';

  @override
  String get mitmModulesTurnedOff => 'Modules turned off';

  @override
  String mitmModuleTurnedOffDesc(Object name) {
    return 'An update to $name brought scripts or network changes you have not agreed to';
  }

  @override
  String mitmModulesTurnedOffDesc(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modules got updates with scripts or network changes you have not agreed to',
    );
    return '$_temp0';
  }

  @override
  String get mitmScriptRisk =>
      'Its scripts read and change the traffic of the hosts they match, cookies and tokens included, and can send requests of their own. Turn it on only if you trust where it comes from. Once on, its updates take effect without asking again.';

  @override
  String get mitmModuleUnreadableRisk =>
      'The module file could not be read, so what it changes is unknown. Turn it on only if you trust where it comes from.';

  @override
  String get skipServerCertVerify => 'Skip server certificate verification';

  @override
  String get blockQuic => 'Block QUIC';

  @override
  String get http2 => 'HTTP/2';

  @override
  String get decryptUntrusted => 'Decrypt without local trust';

  @override
  String invalidOfCount(Object invalid, Object total) {
    return '$invalid of $total invalid';
  }

  @override
  String get batchLineInputTip => 'One item per line';

  @override
  String get downloadingUpdate => 'Downloading update';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get updateDownloadTest => 'Update download test';

  @override
  String get liveStatusTest => 'Live status cards test';

  @override
  String get updateDownloadStarted =>
      'Downloading the update. Follow its progress on the dashboard.';

  @override
  String get updateReady => 'Update ready';

  @override
  String get updateReadyTip => 'The update has downloaded. Tap to install it.';

  @override
  String get stopUpdateDownloadTip => 'Stop downloading the update?';

  @override
  String get forceRestartCoreAsk => 'Force restart the core?';

  @override
  String get forceRestartCoreAskDesc => 'Connections in progress will drop';

  @override
  String get stopUpdateDownloadDesc => 'What has downloaded is deleted';

  @override
  String get stopDownload => 'Stop';

  @override
  String get updateInstallFailed =>
      'The update could not be installed. You can download it from the release page instead.';

  @override
  String get updateNotVerified =>
      'The downloaded update could not be verified.';

  @override
  String get updateRestartTip =>
      'FlClash closes to install the update and opens again when it is done.';

  @override
  String get updateDownloadFailed => 'The update could not be downloaded.';

  @override
  String get updateFileMissing =>
      'The update file is not in the release. Download it from the release page.';

  @override
  String get defaultNameserverDesc =>
      'Resolves the hostnames of the other DNS servers. Use IP addresses only.';

  @override
  String get nameserverDesc =>
      'The default DNS servers, such as 223.5.5.5, tls://1.1.1.1 or https://dns.google/dns-query.';

  @override
  String get fallbackDesc =>
      'Used instead of Nameserver when the fallback filter treats its answer as polluted.';

  @override
  String get proxyServerNameserverDesc =>
      'Resolves proxy server hostnames only.';

  @override
  String get proxyServerNameserverPolicyDesc =>
      'Matching proxy server hostnames use the DNS server given here instead of Proxy Server Nameserver.';

  @override
  String get directNameserverDesc =>
      'Resolves domains for connections that go direct.';

  @override
  String get nameserverPolicyDesc =>
      'Matching domains use the DNS server given here instead of Nameserver and Fallback.';

  @override
  String get fakeipFilterDesc =>
      'These domains get real IPs instead of Fake-IPs. In whitelist mode, only they get Fake-IPs.';

  @override
  String get fallbackFilterGeositeDesc =>
      'Domains in these GeoSite categories are resolved by Fallback directly.';

  @override
  String get fallbackFilterIpcidrDesc =>
      'When Nameserver returns an IP in these ranges, the Fallback answer is used.';

  @override
  String get fallbackFilterDomainDesc =>
      'These domains are resolved by Fallback directly.';

  @override
  String get liveStatus => 'Live status';

  @override
  String get coreStopped => 'Core stopped';

  @override
  String get coreStoppedDesc => 'The app lost its connection to the core';

  @override
  String coreStoppedWithReason(Object reason) {
    return 'The app lost its connection to the core: $reason';
  }

  @override
  String mixedPortReset(Object value, Object port) {
    return 'The mixed port cannot be $value, so it was set back to $port';
  }

  @override
  String get restartCore => 'Restart core';

  @override
  String get installUpdate => 'Install update';

  @override
  String liveStatusPosition(Object index, Object count) {
    return '$index of $count';
  }

  @override
  String get coreStarting => 'Starting core';

  @override
  String get coreStartingDesc => 'Connecting to the core';

  @override
  String get coreRunning => 'Core running';

  @override
  String get coreRunningDesc => 'The app is connected to the core';

  @override
  String get forceRestartCore => 'Force restart';

  @override
  String get vpnPermissionNotGranted =>
      'VPN permission was not granted, so the VPN did not start. An always-on VPN set for another app also blocks it.';

  @override
  String get vpnServiceStartFailed => 'The VPN service could not start.';

  @override
  String get requestPath => 'Path';

  @override
  String get statusCode => 'Status code';

  @override
  String get contentKind => 'Type';

  @override
  String get httpRewritten => 'Rewritten';

  @override
  String get httpAnswerReject => 'Rejected';

  @override
  String get httpAnswerRedirect => 'Redirected';

  @override
  String get httpAnswerScript => 'Script response';

  @override
  String get httpBodyText => 'Text';

  @override
  String get httpBodyImage => 'Image';

  @override
  String get regexReplace => 'Regex replace';

  @override
  String get owningConnection => 'Connection';

  @override
  String get selectHttpRequest => 'Select a request';

  @override
  String get selectHttpRequestHint =>
      'Its request, response and timing appear here';

  @override
  String httpConditionShows(String count) {
    return 'Requests shown: $count';
  }

  @override
  String httpConditionValuesIn(String field) {
    return '$field in the list';
  }

  @override
  String get httpConditionTip =>
      'Conditions on one field match any of them, on different fields all.';

  @override
  String vAboutCannotOpen(Object url) {
    return 'Cannot open: $url';
  }

  @override
  String get vAboutChecking => 'Checking…';

  @override
  String get vAboutContactSection => 'Contact & Support';

  @override
  String get vAboutCreditsBody =>
      'Thanks to FlClash (chen08209), the Mihomo (Clash.Meta) team, the sing-box team, and the wider open-source networking community. Verstro\'s networking capabilities are built on these projects.';

  @override
  String get vAboutCreditsSection => 'Acknowledgements';

  @override
  String get vAboutEmail => 'Email';

  @override
  String get vAboutOssBody =>
      'The Verstro client is derived from the open-source project FlClash (GPLv3), with Mihomo / sing-box cores (both GPLv3). In accordance with GPLv3, the complete source code of this client is publicly available.';

  @override
  String get vAboutOssSection => 'Open Source & Licenses';

  @override
  String get vAboutPrivacyBody =>
      'Verstro uses your email for account verification, recovery, and payment notices. Your registered devices have an app-specific identifier for device management. Service usage records traffic volume. For more information, see the Verstro privacy policy.';

  @override
  String get vAboutPrivacySection => 'Privacy Commitment';

  @override
  String get vAboutSlogan => 'Privacy-first global network';

  @override
  String get vAboutSourceCode => 'Source Code & License';

  @override
  String get vAboutTelegramGroup => 'Telegram Community';

  @override
  String get vAboutTitle => 'About Verstro';

  @override
  String get vAboutVisitWebsite => 'Visit Website';

  @override
  String get vAboutWebsiteSection => 'Website';

  @override
  String vAcctActiveDaysAgo(Object days) {
    return 'Active $days day(s) ago';
  }

  @override
  String vAcctActiveHoursAgo(Object hours) {
    return 'Active $hours hour(s) ago';
  }

  @override
  String get vAcctActiveJustNow => 'Active just now';

  @override
  String vAcctActiveMinutesAgo(Object minutes) {
    return 'Active $minutes minute(s) ago';
  }

  @override
  String get vAcctAgentCenter => 'Referral Center';

  @override
  String vAcctAgentEntrySubtitle(Object count) {
    return 'Invite friends to earn 30% commission · $count invited';
  }

  @override
  String get vAcctAgentTierAgent => 'Certified reseller';

  @override
  String get vAcctAgentTierMaster => 'Strategic distributor';

  @override
  String vAcctAgentWithdrawable(Object amount) {
    return 'Withdrawable $amount';
  }

  @override
  String get vAcctBalanceSubtitle =>
      'Balance is applied after any discount · pending order funds are not available balance';

  @override
  String vAcctBalanceTitle(Object amount) {
    return 'Available balance: $amount';
  }

  @override
  String get vAcctBootFailed => 'Startup failed';

  @override
  String vAcctBootFailedWithError(Object error) {
    return 'Startup failed: $error';
  }

  @override
  String get vAcctBuyPlan => 'Buy a plan';

  @override
  String get vAcctCheckingSubscription => 'Checking subscription status...';

  @override
  String get vAcctCopySubscriptionUrl => 'Copy subscription link';

  @override
  String vAcctDaysLater(Object days) {
    return 'in $days day(s)';
  }

  @override
  String get vAcctDevicesEntrySubtitle => 'Manage signed-in devices';

  @override
  String get vAcctDevicesLimitHint =>
      'When the device limit is reached, signing in on a new device automatically signs out the least recently active one';

  @override
  String vAcctDevicesRegistered(Object count, Object max) {
    return '$count / $max device(s) registered';
  }

  @override
  String vAcctDevicesRegisteredNoMax(Object count) {
    return '$count device(s) registered';
  }

  @override
  String get vAcctDevicesUnavailable => 'Device list temporarily unavailable';

  @override
  String get vAcctEmailUnverified =>
      'Email not verified (needed for password recovery)';

  @override
  String get vAcctEmailVerified => 'Email verified';

  @override
  String get vAcctExpired => 'Expired';

  @override
  String vAcctExpiresOn(Object date) {
    return 'Expires $date';
  }

  @override
  String get vAcctGrantActive => 'Active';

  @override
  String get vAcctGrantExhausted => 'Used up';

  @override
  String vAcctHoursLater(Object hours) {
    return 'in $hours hour(s)';
  }

  @override
  String get vAcctLogout => 'Sign out';

  @override
  String get vAcctLogoutDevice => 'Sign out this device';

  @override
  String vAcctLogoutDeviceContent(Object name) {
    return '\"$name\" will be removed and will need to sign in again to keep using Verstro.';
  }

  @override
  String get vAcctLogoutDeviceTitle => 'Sign out this device?';

  @override
  String vAcctLogoutFailed(Object error) {
    return 'Sign out failed: $error';
  }

  @override
  String vAcctMinutesLater(Object minutes) {
    return 'in $minutes minute(s)';
  }

  @override
  String get vAcctMultiPlanBadge => 'Multi-plan';

  @override
  String get vAcctMyDevices => 'My devices';

  @override
  String get vAcctNoDevices => 'No registered devices';

  @override
  String get vAcctNoOrders => 'No orders yet';

  @override
  String get vAcctNoSubscription => 'No subscription';

  @override
  String get vAcctNoSubscriptionDesc =>
      'Purchase a plan to start using Verstro VPN.';

  @override
  String get vAcctOrderFailed => 'Failed';

  @override
  String get vAcctOrderHistory => 'Order history';

  @override
  String get vAcctOrderHistorySubtitle =>
      'View past orders and payment records';

  @override
  String get vAcctOrderPaid => 'Paid';

  @override
  String get vAcctOrderPayCredit => 'Balance';

  @override
  String get vAcctOrderPayNew => 'New payment';

  @override
  String get vAcctOrderWaiting => 'Awaiting payment';

  @override
  String vAcctOrdersQueryFailed(Object error) {
    return 'Failed to load orders: $error';
  }

  @override
  String get vAcctPageTitle => 'My Account';

  @override
  String get vAcctPlanDetails => 'Plan details';

  @override
  String get vAcctPlanLabel => 'Plan';

  @override
  String get vAcctPlanPremiumMonthly => 'Pro · Monthly';

  @override
  String get vAcctPlanPremiumQuarterly => 'Pro · Quarterly';

  @override
  String get vAcctPlanPremiumYearly => 'Pro · Yearly';

  @override
  String get vAcctPlanStandardMonthly => 'Standard · Monthly';

  @override
  String get vAcctPlanStandardQuarterly => 'Standard · Quarterly';

  @override
  String get vAcctPlanStandardYearly => 'Standard · Yearly';

  @override
  String get vAcctRefresh => 'Refresh';

  @override
  String vAcctRemainingBytes(Object amount) {
    return '$amount left';
  }

  @override
  String get vAcctRemainingLabel => 'Remaining';

  @override
  String get vAcctRenewUpgrade => 'Renew / upgrade plan';

  @override
  String get vAcctRepurchase => 'Buy again';

  @override
  String get vAcctRetry => 'Retry';

  @override
  String get vAcctSubActive => 'Active';

  @override
  String get vAcctSubExpired => 'Expired';

  @override
  String get vAcctSubQueryFailed => 'Failed to check subscription status';

  @override
  String get vAcctSubQueryFailedTitle => 'Subscription check failed';

  @override
  String get vAcctSubscriptionUrlCopied => 'Subscription link copied';

  @override
  String get vAcctSubscriptionUrlDesc =>
      'Can be copied into third-party clients such as Shadowrocket (e.g. on iOS devices).';

  @override
  String get vAcctSubscriptionUrlLabel => 'Subscription link';

  @override
  String get vAcctTapToContinuePayment => 'Tap to continue payment';

  @override
  String get vAcctTapToReorder => 'Tap to order again';

  @override
  String get vAcctThisDevice => 'This device';

  @override
  String get vAcctTotalRemainingLabel => 'Total remaining';

  @override
  String get vAcctTrafficLimitLabel => 'Data limit';

  @override
  String get vAcctTrafficNearLimit =>
      'Data almost used up — consider upgrading your plan';

  @override
  String get vAcctTrafficUsage => 'Data usage';

  @override
  String get vAcctTryLater => 'Please try again later';

  @override
  String get vAcctUnknownDevice => 'Unknown device';

  @override
  String vAcctVerifyCodeSentDesc(Object email) {
    return 'A verification code has been sent to $email (check your spam folder too). Enter the 6-digit code to complete verification.';
  }

  @override
  String get vAcctVerifyEmailTitle => 'Verify email';

  @override
  String vAgentAvailable(Object amount) {
    return 'Available $amount';
  }

  @override
  String get vAgentChangePrice => 'Edit price';

  @override
  String get vAgentCopyInviteCode => 'Copy invite code';

  @override
  String get vAgentCopyShareText => 'Copy share text';

  @override
  String get vAgentCopyTxid => 'Copy txid';

  @override
  String vAgentDestLine(Object dest) {
    return 'Destination $dest';
  }

  @override
  String get vAgentInviteCode => 'Invite code';

  @override
  String get vAgentInviteCodeCopied => 'Invite code copied';

  @override
  String vAgentInvitedCount(Object count) {
    return 'Invited: $count';
  }

  @override
  String get vAgentLoadFailed => 'Failed to load';

  @override
  String get vAgentNextStep => 'Next';

  @override
  String get vAgentOpenBrowserFailed =>
      'Couldn\'t open the browser. Please look up this transaction on tronscan.org manually.';

  @override
  String vAgentPaid(Object amount) {
    return 'Paid out $amount';
  }

  @override
  String get vAgentPanelTitle => 'Referral Center';

  @override
  String get vAgentPayoutAddrInvalid => 'Please enter a valid TRC20 address';

  @override
  String get vAgentPayoutAddrLabel => 'TRC20 address (starts with T, 34 chars)';

  @override
  String vAgentPayoutBelowMin(Object min) {
    return 'Available balance is too low. Minimum payout is $min.';
  }

  @override
  String get vAgentPayoutButton => 'Withdraw to TRC20';

  @override
  String get vAgentPayoutConfirm => 'Confirm payout';

  @override
  String vAgentPayoutConfirmContent(Object amount, Object dest) {
    return 'Payout amount: $amount\nDestination address (TRC20):\n$dest\n\nPayouts are processed manually — usually within 24 hours, and no later than 3 business days. On-chain fees are covered by the platform, so you receive exactly the amount requested.\n\nPlease double-check the address: it cannot be changed after submission, and funds sent to a wrong address cannot be recovered.';
  }

  @override
  String get vAgentPayoutDialogTitle => 'Withdraw to a TRC20 address';

  @override
  String get vAgentPayoutFailed => 'Payout failed. Please try again.';

  @override
  String get vAgentPayoutGuardProcessing =>
      'A payout is being processed. You can request another once it completes.';

  @override
  String get vAgentPayoutHistory => 'Payout history';

  @override
  String get vAgentPayoutInProgress =>
      'A payout is already in progress. You can request a new one after it completes.';

  @override
  String get vAgentPayoutInvalidDest =>
      'Invalid destination address. Please check the TRC20 address.';

  @override
  String get vAgentPayoutRefundedDesc =>
      'The transfer didn\'t go through; the amount has been returned to your available balance.';

  @override
  String get vAgentPayoutSubmitted =>
      'Payout request submitted. Awaiting manual transfer (usually within 24 hours).';

  @override
  String get vAgentPayoutThinkAgain => 'Not now';

  @override
  String vAgentPayoutThreshold(Object min, Object current) {
    return 'Withdrawals available from $min (current: $current)';
  }

  @override
  String vAgentPending(Object amount) {
    return 'Maturing $amount (14-day maturation period)';
  }

  @override
  String get vAgentPlanPricing => 'Plan pricing';

  @override
  String vAgentPlanTitle(Object planId) {
    return 'Plan $planId';
  }

  @override
  String vAgentPlatformFloorLine(Object list, Object floor) {
    return 'List price $list · your cost $floor';
  }

  @override
  String vAgentMinimumSaleLine(Object price) {
    return 'Minimum sale price $price';
  }

  @override
  String get vAgentPriceLabel => 'Price (USD)';

  @override
  String get vAgentPriceNotNumber => 'Please enter a number';

  @override
  String vAgentPriceOutOfRange(Object floor, Object list) {
    return 'Must be between $floor and $list';
  }

  @override
  String vAgentPriceRangeHint(Object floor, Object list) {
    return 'Allowed range $floor ~ $list (discounts only)';
  }

  @override
  String get vAgentPriceSetFailed =>
      'Failed to set the price. Please try again.';

  @override
  String vAgentPriceSetSuccess(Object planId, Object price) {
    return 'Price for $planId set to $price';
  }

  @override
  String vAgentPriceUnset(Object list) {
    return 'Not set (charged at list price $list)';
  }

  @override
  String vAgentProcessing(Object amount) {
    return 'Processing $amount (manual payout in progress)';
  }

  @override
  String get vAgentRetry => 'Retry';

  @override
  String vAgentSetPriceTitle(Object planId) {
    return 'Set price for $planId';
  }

  @override
  String get vAgentSharePoster => 'Share poster';

  @override
  String vAgentShareText(Object code, Object url) {
    return 'Sign up for Verstro with my invite code $code — you\'ll get a reward on your first purchase too! Download: $url';
  }

  @override
  String get vAgentShareTextCopied => 'Share text copied';

  @override
  String get vAgentStatusProcessing => 'Processing';

  @override
  String get vAgentStatusRefunded => 'Returned';

  @override
  String get vAgentStatusSent => 'Paid';

  @override
  String vAgentSubAgentLine(Object count, Object amount) {
    return 'Sub-agents: $count · override available $amount';
  }

  @override
  String get vAgentTierMaster => 'Strategic distributor';

  @override
  String get vAgentTierPromoter => 'Promoter';

  @override
  String get vAgentTierReseller => 'Certified reseller';

  @override
  String get vPartnerCertifiedAffiliate => 'Certified affiliate';

  @override
  String get vPartnerCertifiedReseller => 'Certified reseller';

  @override
  String get vPartnerStrategicDistributor => 'Strategic distributor';

  @override
  String get vPartnerVerified => 'Verified by Verstro';

  @override
  String vPartnerAuthorizationCode(Object code) {
    return 'Authorization $code';
  }

  @override
  String get vPartnerNonExclusive => 'Standard partnerships are non-exclusive';

  @override
  String get vAgentTxidCopied => 'txid copied';

  @override
  String get vAgentViewOnTronScan => 'View on TronScan';

  @override
  String get vAgentWalletTitle => 'Commission wallet';

  @override
  String vAgentYourPriceLine(Object price, Object earn) {
    return 'Your price $price · you earn $earn per order';
  }

  @override
  String get vApiBadRequest => 'Invalid request parameters';

  @override
  String get vApiConflict => 'Operation conflict';

  @override
  String vApiConnectFailed(Object detail) {
    return 'Could not connect to the server: $detail';
  }

  @override
  String get vApiEmailTaken => 'This email is already registered';

  @override
  String get vApiForbidden => 'Permission denied';

  @override
  String get vApiInvalidCredentials => 'Incorrect email or password';

  @override
  String get vApiNoActiveBackend =>
      'Could not connect to any backup domain. Check your network.';

  @override
  String get vApiNotFound => 'Resource not found';

  @override
  String get vApiNotLoggedIn => 'Not signed in or session expired';

  @override
  String get vApiRequestCancelled => 'Request cancelled';

  @override
  String get vApiRequestTimeout =>
      'Request timed out. Check your network or VPN.';

  @override
  String get vApiServerError => 'Server error. Please try again later.';

  @override
  String vApiServerErrorStatus(Object status) {
    return 'Server error ($status)';
  }

  @override
  String vApiTlsCertError(Object detail) {
    return 'TLS certificate error: $detail';
  }

  @override
  String get vApiTokenExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get vApiTokenInvalid => 'Invalid sign-in credentials';

  @override
  String get vApiUnauthorized => 'Unauthorized';

  @override
  String vApiUnexpectedResponseType(Object type) {
    return 'Unexpected response type: $type';
  }

  @override
  String vApiUnexpectedStatus(Object status) {
    return 'Unexpected status code $status';
  }

  @override
  String get vAppCountryAu => 'Australia';

  @override
  String get vAppCountryCa => 'Canada';

  @override
  String get vAppCountryCn => 'China';

  @override
  String get vAppCountryDe => 'Germany';

  @override
  String get vAppCountryFr => 'France';

  @override
  String get vAppCountryGb => 'United Kingdom';

  @override
  String get vAppCountryHk => 'Hong Kong';

  @override
  String get vAppCountryId => 'Indonesia';

  @override
  String get vAppCountryIn => 'India';

  @override
  String get vAppCountryJp => 'Japan';

  @override
  String get vAppCountryKr => 'South Korea';

  @override
  String get vAppCountryMo => 'Macao';

  @override
  String get vAppCountryMy => 'Malaysia';

  @override
  String get vAppCountryNl => 'Netherlands';

  @override
  String get vAppCountryPh => 'Philippines';

  @override
  String get vAppCountryRu => 'Russia';

  @override
  String get vAppCountrySg => 'Singapore';

  @override
  String get vAppCountryTh => 'Thailand';

  @override
  String get vAppCountryTr => 'Türkiye';

  @override
  String get vAppCountryTw => 'Taiwan';

  @override
  String get vAppCountryUs => 'United States';

  @override
  String get vAppCountryVn => 'Vietnam';

  @override
  String get vAppLogout => 'Log Out';

  @override
  String get vAppLogoutConfirm =>
      'Are you sure you want to log out of this account?';

  @override
  String get vAppModeGlobal => 'Global';

  @override
  String get vAppModeRule => 'Smart';

  @override
  String get vAppProfilesSyncingTip =>
      'Syncing subscription… If this stays empty, pull to refresh on the Account page or sign in again.';

  @override
  String get vAppShareSubtitle => 'Invite friends and you both get rewards';

  @override
  String get vAppShareTitle => 'Share Verstro';

  @override
  String get vAuthBackToLogin => 'Back to sign in';

  @override
  String get vAuthCodeHint => '6 digits';

  @override
  String get vAuthCodeLabel => 'Verification code';

  @override
  String get vAuthCodeRequired => 'Please enter the verification code';

  @override
  String get vAuthCodeResent =>
      'Verification code resent. Please check your inbox';

  @override
  String get vAuthCodeSent => 'Verification code sent. Please check your inbox';

  @override
  String get vAuthConfirmNewPasswordLabel => 'Confirm new password';

  @override
  String get vAuthConfirmNewPasswordRequired =>
      'Please re-enter the new password';

  @override
  String get vAuthConfirmPasswordLabel => 'Confirm password';

  @override
  String get vAuthConfirmPasswordRequired => 'Please re-enter your password';

  @override
  String get vAuthEmailInvalid => 'Invalid email format';

  @override
  String get vAuthEmailLabel => 'Email';

  @override
  String get vAuthEmailRequired => 'Please enter your email';

  @override
  String get vAuthEmailVerified => 'Email verified ✓';

  @override
  String get vAuthForgotIntro =>
      'Enter your registered email and we\'ll send a 6-digit verification code (valid for 10 minutes).';

  @override
  String get vAuthForgotPasswordLink => 'Forgot password?';

  @override
  String get vAuthForgotPasswordTitle => 'Forgot password';

  @override
  String get vAuthGoToLogin => 'Already have an account? Sign in';

  @override
  String get vAuthGoToRegister => 'No account? Sign up now';

  @override
  String get vAuthLoginButton => 'Sign in';

  @override
  String vAuthLoginFailed(Object error) {
    return 'Sign-in failed: $error';
  }

  @override
  String get vAuthLoginTitle => 'Sign in to Verstro';

  @override
  String get vAuthNewPasswordLabelMin8 => 'New password (min 8 characters)';

  @override
  String get vAuthNewPasswordRequired => 'Please enter a new password';

  @override
  String get vAuthPasswordLabelMin6 => 'Password (min 6 characters)';

  @override
  String get vAuthPasswordMin6 => 'Password must be at least 6 characters';

  @override
  String get vAuthPasswordMin8 => 'Password must be at least 8 characters';

  @override
  String get vAuthPasswordMismatch => 'Passwords do not match';

  @override
  String get vAuthPasswordRequired => 'Please enter your password';

  @override
  String get vAuthPasswordResetDone => 'Password has been reset';

  @override
  String get vAuthReferralCodeLabel => 'Referral code (optional)';

  @override
  String get vAuthRegisterButton => 'Sign up';

  @override
  String vAuthRegisterFailed(Object error) {
    return 'Sign-up failed: $error';
  }

  @override
  String get vAuthRegisterIntro =>
      'Free to sign up. Your email is only used for password recovery and payment notifications; verification is optional.';

  @override
  String get vAuthRegisterTitle => 'Sign up for Verstro';

  @override
  String get vAuthResendCodeButton => 'Resend code';

  @override
  String get vAuthResendCodeLink => 'Didn\'t get it? Resend code';

  @override
  String vAuthResendCooldown(Object seconds) {
    return 'Resend (${seconds}s)';
  }

  @override
  String get vAuthResetFailedNetwork =>
      'Reset failed. Check your network and try again';

  @override
  String vAuthResetIntro(Object email) {
    return 'A verification code has been sent to $email (check spam too).\nEnter the 6-digit code and set a new password.';
  }

  @override
  String get vAuthResetPasswordTitle => 'Reset password';

  @override
  String get vAuthResetSuccessDesc =>
      'Redirecting to sign-in. Please sign in with your new password.';

  @override
  String get vAuthResetSuccessTitle => 'Reset successful';

  @override
  String get vAuthSendCodeButton => 'Send code';

  @override
  String get vAuthSendFailedNetwork =>
      'Failed to send. Check your network or try again later';

  @override
  String get vAuthSendFailedRetry => 'Failed to send. Please try again later';

  @override
  String get vAuthVerifyButton => 'Verify';

  @override
  String get vAuthVerifyFailedNetwork =>
      'Verification failed. Check your network and try again';

  @override
  String get vClaimActivated =>
      'Payment confirmed. Entitlements may be active, queued or configuring. Refresh to verify.';

  @override
  String vClaimActivatedOverpay(Object amount) {
    return 'Payment confirmed. Refresh entitlements to verify activation. The extra $amount was credited to your account.';
  }

  @override
  String get vClaimAlreadyProcessed =>
      'This transaction was already processed and cannot be reused. For review, send the order number and TXID privately to feedback@verstro.com; never send passwords, verification codes, private keys, or recovery phrases.';

  @override
  String vClaimCreditedExpired(Object amount) {
    return 'This order had expired, but we received your transfer. $amount was credited to your account balance. Order again — your balance applies automatically and activates immediately if it covers the total.';
  }

  @override
  String vClaimCreditedNoShortfall(Object amount) {
    return '$amount was credited to your account balance. Order again — your balance applies automatically.';
  }

  @override
  String vClaimCreditedUnderpay(Object amount, Object shortfall) {
    return 'The amount received was less than due. $amount was credited to your account balance and the original order was voided. Order again — your balance applies automatically; you only need to cover the $shortfall difference.';
  }

  @override
  String get vClaimMatchedOtherOrder =>
      'This transaction matched another order. If you have no other order, send the order number and TXID privately to feedback@verstro.com; never send passwords, verification codes, private keys, or recovery phrases.';

  @override
  String get vClaimRejectedManual =>
      'This transaction needs manual review. Send the order number, registration email, and TXID privately to feedback@verstro.com; never send passwords, verification codes, private keys, or recovery phrases.';

  @override
  String get vClaimVerifyFailed =>
      'This transaction could not be verified yet. Try again later; do not pay again. If it persists, share only your platform, version, error text, and when it happened in the public @verstro_chat group.';

  @override
  String get vClaimNotFound =>
      'The transaction is not visible on-chain yet. Check the TXID and network, then retry; do not pay again.';

  @override
  String vClaimPartiallyPaid(Object amount, Object count, Object remaining) {
    return 'Received $amount across $count payment(s); $remaining remains. Send the difference to this order address and submit the next TXID.';
  }

  @override
  String get vClaimPendingConfirmation =>
      'The transaction is awaiting on-chain confirmation. Wait for confirmation and retry; do not pay again.';

  @override
  String get vClaimProviderUnavailable =>
      'The on-chain query service is temporarily unavailable. Try again later; do not pay again.';

  @override
  String vClaimSplitPaymentCompleted(Object count) {
    return 'Payment completed in $count transfers. Refresh entitlements to verify activation.';
  }

  @override
  String vClaimSplitPaymentCredit(Object amount) {
    return 'The $amount excess was added to your account balance and applies automatically next time.';
  }

  @override
  String get vClaimUnsupportedTransfer =>
      'This is not a recognized USDT TRC20 transfer and cannot be applied to this order.';

  @override
  String vClaimWrongRecipient(Object recipient) {
    return 'The actual recipient was $recipient, which does not match this order. Check the transfer record and do not pay again.';
  }

  @override
  String get vPayAddressCopied => 'Deposit address copied';

  @override
  String get vPayAmountCopied => 'Amount copied (keep all decimal places)';

  @override
  String get vPayAmountMismatchNote =>
      'Even 0.01 more or less cannot be matched automatically. Make sure the \"amount\" field in your wallet matches to 2 decimal places.';

  @override
  String vPayAmountMismatchNoteWithBase(Object basePrice) {
    return 'Plan base price \$$basePrice + unique cents suffix. Even 0.01 more or less cannot be matched automatically. Make sure the \"amount\" field in your wallet matches to 2 decimal places.';
  }

  @override
  String get vPayAntiCollisionSuffixLabel => 'Matching cents';

  @override
  String get vPayBackToHome => 'Back to home';

  @override
  String get vPayBackToReorder => 'Back to reorder';

  @override
  String get vPayBasePriceLabel => 'Original price';

  @override
  String get vPayConversionBasePriceLabel =>
      'After trade-in (before discounts)';

  @override
  String get vPayClaimInstruction =>
      'Copy the tx hash of your transfer from your wallet (imToken / TronLink, etc.) and paste it below:';

  @override
  String get vPayClaimNote =>
      'After submission, the app follows structured on-chain results: wait for the stated confirmation delay, continue with another TXID after a partial payment, and refresh the order and subscription when complete.';

  @override
  String get vPayContactSupport => 'Community group (public)';

  @override
  String get vPayContinuePaymentWithHash => 'Submit another payment TXID';

  @override
  String vPayRetryInSeconds(Object seconds) {
    return 'Retry in ${seconds}s';
  }

  @override
  String get vPayCopyAddress => 'Copy address';

  @override
  String get vPayCopyAmount => 'Copy amount';

  @override
  String get vPayCountdownExpired => 'Expired';

  @override
  String get vPayCouponDiscountLabel => 'Coupon';

  @override
  String get vPayCreditAppliedLabel => 'Balance applied';

  @override
  String get vPayExactAmountWarning => 'Transfer exactly this amount';

  @override
  String get vPayExpiredClaimHint =>
      'Transferred but not credited? Submit your transaction hash and the received amount will be added to your account balance automatically.';

  @override
  String get vPayFeeWarningBody =>
      'Exchanges deduct a network fee from the withdrawal amount (typically ~1 USDT on TRC20), so the amount received will be less than what you entered and the payment cannot be matched automatically. We recommend transferring directly from your own wallet (imToken / TronLink). If you must use an exchange, set withdrawal amount = amount due + fee, so the received amount exactly equals the amount due. For an incorrect amount, submit the TXID: an overpayment activates the subscription and credits the excess; an underpayment is credited in full and applied automatically when you reorder.';

  @override
  String get vPayFeeWarningTitle =>
      'Paying by exchange withdrawal? Mind the fee';

  @override
  String get vPayIHavePaid => 'I\'ve paid';

  @override
  String get vPayIHavePaidSubmitTx => 'I\'ve paid (submit tx hash)';

  @override
  String get vPayIHavePaidWithHash =>
      'I\'ve paid (enter tx hash to verify now)';

  @override
  String vPayOrderExpiredDesc(Object id) {
    return 'Order #$id received no payment within 24 hours and has been voided automatically.';
  }

  @override
  String get vPayOrderExpiredTitle => 'Order expired';

  @override
  String get vPayOrderFooterNote =>
      'Unpaid orders are voided automatically after 24h. Once you pay within 24h, the backend matches the payment within 30s; tap \"I\'ve paid\" to trigger matching immediately.';

  @override
  String vPayOrderNumber(Object id) {
    return 'Order #$id';
  }

  @override
  String vPayOrderTitle(Object plan, Object id) {
    return '$plan order #$id';
  }

  @override
  String get vPayPaymentConfirmed => 'Payment confirmed';

  @override
  String get vPayPlanMonthly => 'Monthly';

  @override
  String get vPayPlanQuarterly => 'Quarterly';

  @override
  String get vPayPlanYearly => 'Yearly';

  @override
  String get vPayReorderWithCredit =>
      'Place a new order (balance applied automatically)';

  @override
  String get vPayStatusChecking => 'Checking order status...';

  @override
  String get vPayStatusQueryFailed => 'Query failed, retrying...';

  @override
  String get vPayStatusWaiting =>
      '⏳ Awaiting payment... (auto-refresh every 5s)';

  @override
  String vPaySubmitFailed(Object error) {
    return 'Submission failed: $error';
  }

  @override
  String get vPaySubmitVerify => 'Submit for verification';

  @override
  String get vPaySubscriptionActivated => 'Payment result';

  @override
  String get vPayTelegramNotInstalled =>
      'Could not open Telegram. Community group: @verstro_chat';

  @override
  String get vPayTronAddressTitle => 'Tron USDT address';

  @override
  String get vPayTxHashHint => '64-char hex, e.g. abc1234...';

  @override
  String get vPayTxHashLengthError =>
      'Invalid tx hash length (should be 64 characters)';

  @override
  String vPlanAccountEmail(Object email) {
    return 'Account: $email';
  }

  @override
  String get vPlanBadgeBestValue => 'Best value';

  @override
  String get vPlanBadgeRecommended => 'Recommended';

  @override
  String get vPlanCouponLabel => 'Coupon code (optional)';

  @override
  String vPlanCreateOrderFailed(Object error) {
    return 'Failed to create order: $error';
  }

  @override
  String vPlanDurationDays(Object days) {
    return 'Valid for $days days';
  }

  @override
  String get vPlanFeatureAutoNode => 'Auto-selects the fastest node';

  @override
  String get vPlanFeaturePremiumNodes =>
      'Manually pick country / node · accelerated nodes included';

  @override
  String vPlanLoadFailed(Object error) {
    return 'Failed to load plans: $error';
  }

  @override
  String get vPlanLogout => 'Sign out';

  @override
  String vPlanMaxDevices(Object count) {
    return '$count device(s) online at the same time';
  }

  @override
  String get vPlanMultiDevices => 'Use on multiple devices at once';

  @override
  String get vPlanNameTrial => 'Trial';

  @override
  String get vPlanPaymentMethodNote =>
      'Payment method: USDT-TRC20\nPayments go directly to Verstro\'s own on-chain address — no third-party custody';

  @override
  String vPlanPerMonthHint(Object price) {
    return '≈ \$$price / mo';
  }

  @override
  String get vPlanPartnerPriceLabel => 'Partner price';

  @override
  String get vPlanPriceChanged =>
      'The plan price changed. Review the new price and confirm again.';

  @override
  String get vPlanPickThis => 'Choose this plan';

  @override
  String get vPlanPickTitle => 'Choose a plan';

  @override
  String get vPlanRetry => 'Retry';

  @override
  String get vPlanTelegramSupport => 'Telegram community support';

  @override
  String get vPlanTierPremium => 'Pro plans';

  @override
  String get vPlanTierPremiumDesc =>
      'Manually pick country / node · low-latency accelerated nodes · more devices';

  @override
  String get vPlanTierStandard => 'Standard plans';

  @override
  String get vPlanTierStandardDesc =>
      'Auto-selects the fastest node · fast and sufficient';

  @override
  String vPlanTraffic(Object amount) {
    return '$amount of data';
  }

  @override
  String get vShareCodeLoadFailed => 'Failed to load invite code';

  @override
  String vShareCopyBrief(Object trial, Object invite, Object url) {
    return 'Verstro is a privacy-first cross-platform network tool. Verstro clients are available on Android and desktop; iOS can import a subscription into supported third-party clients. $trial$invite$url';
  }

  @override
  String get vShareCopyButton => 'Copy text';

  @override
  String vShareCopyDev(Object trial, Object invite, Object url) {
    return 'Terminal, Docker, or Git ignoring your system proxy? Desktop TUN can cover more apps at the OS network layer, subject to the OS, app, active rules, and network environment. The Verstro client is open source under GPLv3. $trial$invite$url';
  }

  @override
  String vShareCopyGeneral(Object trial, Object invite, Object url) {
    return 'I use Verstro, a privacy-first cross-platform network tool. Verstro clients are available on Android and desktop; iOS can use supported third-party clients. Experience depends on the OS and network environment. The client is open source under GPLv3. $trial${invite}Download: $url';
  }

  @override
  String get vShareCopyTitle => 'Share text';

  @override
  String get vShareGenerating => 'Generating…';

  @override
  String vShareInviteBoth(Object prefix, Object amount) {
    return '$prefix — after your first purchase we each get $amount in credit. ';
  }

  @override
  String vShareInvitePlain(Object prefix) {
    return '$prefix. ';
  }

  @override
  String vShareInvitePrefix(Object code) {
    return 'Enter my invite code $code when signing up';
  }

  @override
  String vShareInvitePrefixBrief(Object code) {
    return 'Sign up with invite code $code';
  }

  @override
  String vShareInviteReferee(Object prefix, Object amount) {
    return '$prefix — you\'ll get $amount in credit after your first purchase. ';
  }

  @override
  String get vSharePageTitle => 'Share Verstro';

  @override
  String get vSharePosterFeat1Desc => 'Covers more apps beyond a system proxy';

  @override
  String get vSharePosterFeat1Label => 'System-level TUN';

  @override
  String get vSharePosterFeat2Desc => 'Automatic selection; network-dependent';

  @override
  String get vSharePosterFeat2Label => 'Multi-region nodes';

  @override
  String get vSharePosterFeat3Desc =>
      'No connection-content or destination logs';

  @override
  String get vSharePosterFeat3Label => 'Privacy first';

  @override
  String get vSharePosterFeat4Label => 'Multi-platform';

  @override
  String get vSharePosterFileName => 'Verstro-invite-poster.png';

  @override
  String get vSharePosterFooter =>
      'GPLv3 open-source client · auditable behavior';

  @override
  String get vSharePosterGenFailed =>
      'Failed to generate the image. Please try again.';

  @override
  String get vSharePosterGetVerstro => 'Get Verstro';

  @override
  String get vSharePosterHeadline => 'Network beyond the browser';

  @override
  String get vSharePosterNotReady =>
      'The poster isn\'t ready yet. Please try again shortly.';

  @override
  String vSharePosterRewardBoth(Object amount) {
    return 'Sign up with this code · we each get $amount after your first purchase';
  }

  @override
  String get vSharePosterRewardNone => 'Enter this invite code when signing up';

  @override
  String vSharePosterRewardReferee(Object amount) {
    return 'Sign up with this code · get $amount credit on your first purchase';
  }

  @override
  String get vSharePosterSaved => 'Poster saved';

  @override
  String get vSharePosterScanHint => 'Scan to download';

  @override
  String get vSharePosterScanSite =>
      'Scan to visit the site and download the client';

  @override
  String get vSharePosterSubline =>
      'System-level TUN · coverage varies by environment';

  @override
  String get vSharePosterTagline => 'Privacy-first global network';

  @override
  String vSharePosterTrialDays(Object days) {
    return 'free $days-day trial';
  }

  @override
  String get vSharePosterTrialGeneric => 'free trial available';

  @override
  String vSharePosterTrialLine(Object trial, Object gb) {
    return 'New users: $trial$gb';
  }

  @override
  String get vShareSaveCanceled => 'Save canceled';

  @override
  String get vShareSaveFailed => 'Save failed. Please try again.';

  @override
  String get vShareSaveImage => 'Save image';

  @override
  String get vShareStyleBrief => 'Brief';

  @override
  String get vShareStyleDeveloper => 'For developers';

  @override
  String get vShareStyleGeneral => 'General';

  @override
  String get vShareTrialGeneral => 'New users can try it for free. ';

  @override
  String vShareTrialGeneralDays(Object days) {
    return 'New users get a free $days-day trial. ';
  }

  @override
  String get vShareTrialShort => 'Free trial available. ';

  @override
  String get vTrialActivated => 'Trial activated!';

  @override
  String get vTrialActivating =>
      'Your trial is activating. You\'ll enter the home screen when it\'s ready. Wait a moment or tap refresh.';

  @override
  String get vTrialClaimFailed => 'Failed to claim, please try again';

  @override
  String get vTrialClaimNow => 'Claim now';

  @override
  String vTrialSpec(Object days, Object gb) {
    return '$days days · $gb GB of data';
  }

  @override
  String get vTrialTitle => 'Free trial';

  @override
  String vTrialVerifyEmailHint(Object days) {
    return 'Verify your email to claim a $days-day free trial (enter the 6-digit code from the email)';
  }

  @override
  String get vUpdAlreadyLatest => 'You\'re on the latest version';

  @override
  String get vUpdChecksumFailed =>
      'Integrity check failed (sha256 mismatch); the download was discarded';

  @override
  String vUpdDownloadFailed(Object error) {
    return 'Download failed: $error';
  }

  @override
  String vUpdDownloadingProgress(Object percent) {
    return 'Downloading $percent%';
  }

  @override
  String get vUpdExitApp => 'Exit App';

  @override
  String get vUpdForceDesc =>
      'This version is no longer supported. Please update to continue.';

  @override
  String vUpdForceTitle(Object version) {
    return 'Update to v$version Required';
  }

  @override
  String get vUpdIgnoreThisVersion => 'Skip This Version';

  @override
  String vUpdInstallLaunchFailed(Object error) {
    return 'Failed to launch installer: $error';
  }

  @override
  String get vUpdLater => 'Later';

  @override
  String vUpdNewVersionTitle(Object version) {
    return 'New Version v$version Available';
  }

  @override
  String get vUpdNoMatchingPackage =>
      'No installer package found for this device';

  @override
  String vUpdUpdateFailed(Object error) {
    return 'Update failed: $error';
  }

  @override
  String get vUpdUpdateNow => 'Update Now';

  @override
  String get vErrCodeExpired => 'Verification code expired — request a new one';

  @override
  String get vErrCodeLocked => 'Too many attempts — request a new code';

  @override
  String get vErrDuplicateCode => 'This coupon code already exists';

  @override
  String get vErrEmailUnverified =>
      'Verify your email before claiming the trial';

  @override
  String get vErrSubExpired => 'Your subscription has expired';

  @override
  String get vErrHasSubscription =>
      'You already have a subscription — no trial needed';

  @override
  String get vErrInvalidCode => 'Incorrect or expired verification code';

  @override
  String get vErrInvalidDest => 'Enter a valid TRC20 address';

  @override
  String get vErrInvalidPlan => 'This plan doesn\'t exist';

  @override
  String get vErrInvalidReferralCode =>
      'Invalid referral code. Check it and try again.';

  @override
  String get vErrInvalidTxHash => 'Transaction ID looks invalid';

  @override
  String get vErrMissingCode => 'Enter the verification code';

  @override
  String get vErrNoSubscription => 'No subscription';

  @override
  String get vErrProvisionFailed => 'Couldn\'t start the trial — try again';

  @override
  String get vErrSubProxyDisabled =>
      'Subscription proxy is off — no link to reset';

  @override
  String get vErrTokenUsed => 'This link has already been used';

  @override
  String get vErrTrialClaimed => 'You\'ve already claimed the trial';

  @override
  String get vErrTrialDisabled => 'The trial isn\'t available right now';

  @override
  String get vErrCouponInvalid => 'Invalid coupon code';

  @override
  String get vErrCouponDisabled => 'This coupon has been disabled';

  @override
  String get vErrCouponInactive =>
      'This coupon isn\'t active yet or has expired';

  @override
  String get vErrCouponPlanMismatch =>
      'This coupon doesn\'t apply to this plan';

  @override
  String get vErrCouponNewUsersOnly => 'New users only';

  @override
  String get vErrCouponLimitReached =>
      'You\'ve reached the usage limit for this coupon';

  @override
  String get vErrCouponSoldOut => 'This coupon is fully claimed';

  @override
  String get vErrCouponPartnerPriceConflict =>
      'Partner prices can\'t be combined with platform coupons';

  @override
  String get vPlanPartnerSalesPaused =>
      'New purchases of this plan are temporarily unavailable through this partner. Existing orders and benefits are unaffected.';

  @override
  String get vPlanUnavailable => 'Unavailable';

  @override
  String get vCardTitle => 'Membership card center';

  @override
  String get vCardEntryTitle => 'Membership cards and activation codes';

  @override
  String get vCardEntrySubtitle =>
      'Buy, distribute, reveal, or redeem membership cards';

  @override
  String get vCardMarketTab => 'Buy';

  @override
  String get vCardInventoryTab => 'Inventory';

  @override
  String get vCardRedeemTab => 'Redeem';

  @override
  String get vCardTimelineTab => 'Timeline';

  @override
  String get vCardMarketDescription =>
      'Mix multiple plans in one cart. Regular users pay list price for 1–9 cards and 70% from 10 cards; authorized agents use their existing cost tier with no extra bulk discount. The server quote is authoritative.';

  @override
  String vCardPlanMeta(Object days, Object traffic) {
    return '$days days · $traffic';
  }

  @override
  String get vCardQuantity => 'Quantity';

  @override
  String get vCardDecrease => 'Decrease quantity';

  @override
  String get vCardIncrease => 'Increase quantity';

  @override
  String get vCardNeedQuantity => 'Select at least one membership card.';

  @override
  String get vCardUseCashBacked =>
      'Use account balance (closes unpaid plan orders and releases their discount reservations)';

  @override
  String get vCardGetQuote => 'Get quote';

  @override
  String get vCardQuoting => 'Getting quote…';

  @override
  String get vCardServerQuote => 'Server quote';

  @override
  String vCardPriceRetail(Object count) {
    return 'Regular retail gift cards: $count cards at list price.';
  }

  @override
  String vCardPriceBulkRetail(Object count) {
    return 'Regular-user bulk price: $count cards at the server-confirmed 70% tier.';
  }

  @override
  String vCardPricePromoter(Object cost) {
    return 'Promoter cost tier: server cost ratio $cost/10000, with no additional bulk discount.';
  }

  @override
  String vCardPriceReseller(Object cost) {
    return 'Reseller cost tier: server cost ratio $cost/10000, with no additional bulk discount.';
  }

  @override
  String vCardPriceMaster(Object cost) {
    return 'Master cost tier: server cost ratio $cost/10000, with no additional bulk discount.';
  }

  @override
  String get vCardListTotal => 'List total';

  @override
  String get vCardGoodsTotal => 'Card price';

  @override
  String get vCardCashBackedApplied => 'Balance applied';

  @override
  String get vCardCashDue => 'Amount due';

  @override
  String get vCardCreateOrder => 'Confirm and create order';

  @override
  String get vCardWarningWholesaleSelf =>
      'This is wholesale inventory. The purchaser cannot redeem these cards. Eligible redeemers are attributed to the purchaser while commissions remain governed by existing agent rules.';

  @override
  String get vCardWholesaleConfirmTitle => 'Confirm wholesale inventory rules';

  @override
  String get vCardInventoryDescription =>
      'Only masked codes are shown by default. Full codes exist briefly in app memory and are cleared when you leave or background the app.';

  @override
  String get vCardInventoryEmpty =>
      'No cards in inventory yet. Cards appear here after payment and successful issuance.';

  @override
  String get vCardRevealTitle => 'Reveal full activation code';

  @override
  String get vCardRevealIrreversible =>
      'Once a full activation code is revealed, it is considered delivered and is no longer refundable. Continue only when ready to store or distribute it securely.';

  @override
  String get vCardRevealContinue => 'Understand and continue';

  @override
  String get vCardRevealVerifyTitle => 'Verify email to reveal';

  @override
  String get vCardRevealVerifyHint =>
      'A 6-digit code was sent to your verified email';

  @override
  String get vCardEmailCode => 'Email verification code';

  @override
  String get vCardVerify => 'Verify';

  @override
  String get vCardRevealAction => 'Reveal full code';

  @override
  String get vCardShareExplicit => 'Share explicitly';

  @override
  String get vCardShareExplicitDone =>
      'Full activation code copied. Distribute it only through a trusted channel.';

  @override
  String get vCardRedeemDescription =>
      'Preview the plan and activation time before confirming. Confirmation never uploads the full code again.';

  @override
  String get vCardActivationCode => 'Activation code';

  @override
  String get vCardPreviewRedeem => 'Preview redemption';

  @override
  String vCardRedeemScheduled(Object date) {
    return 'This entitlement is scheduled to start on $date.';
  }

  @override
  String get vCardRedeemImmediate =>
      'This entitlement starts immediately after confirmation.';

  @override
  String get vCardConfirmRedeem => 'Confirm redemption';

  @override
  String get vCardRedeemSuccess =>
      'Redemption accepted. The entitlement timeline was updated.';

  @override
  String get vCardTimelineCurrent => 'Current entitlements';

  @override
  String get vCardTimelinePending => 'Upcoming schedule';

  @override
  String get vCardTimelineEmpty => 'No matching entitlements.';

  @override
  String vCardTimelinePeriod(Object start, Object end) {
    return '$start to $end';
  }

  @override
  String get vCardStatusAvailable => 'Available';

  @override
  String get vCardStatusRedeemed => 'Redeemed';

  @override
  String get vCardStatusRevoked => 'Revoked';

  @override
  String get vCardStatusActive => 'Active';

  @override
  String get vCardStatusScheduled => 'Scheduled';

  @override
  String get vCardStatusPaused => 'Paused';

  @override
  String get vCardStatusActivationPending => 'Activation pending';

  @override
  String get vCardStatusWaiting => 'Awaiting payment';

  @override
  String get vCardStatusPaid => 'Paid';

  @override
  String get vCardStatusExpired => 'Expired';

  @override
  String get vCardStatusNotStarted => 'Awaiting issuance';

  @override
  String get vCardStatusProcessing => 'Processing';

  @override
  String get vCardStatusSucceeded => 'Issued';

  @override
  String get vCardStatusFailed => 'Failed';

  @override
  String vCardOrderTitle(Object id) {
    return 'Card order #$id';
  }

  @override
  String vCardOrderState(Object payment, Object issuance) {
    return 'Payment: $payment · Issuance: $issuance';
  }

  @override
  String get vCardCopyAmount => 'Copy amount';

  @override
  String get vCardCopyAddress => 'Copy address';

  @override
  String get vCardPaymentWarning =>
      'Use USDT-TRC20 and transfer the exact amount shown. Pay exchange fees separately so the received amount is not short.';

  @override
  String get vCardClaimTitle => 'I paid / submit transaction hash';

  @override
  String get vCardTxHash => 'Transaction hash';

  @override
  String get vCardClaimSubmit => 'Submit for verification';

  @override
  String get vCardIssuing => 'Payment confirmed. Issuing cards securely…';

  @override
  String get vCardIssuedTitle => 'Cards issued';

  @override
  String vCardIssuedDescription(Object count) {
    return '$count membership cards are now in your inventory.';
  }

  @override
  String get vCardViewInventory => 'View card inventory';

  @override
  String get vCardOrderExpired =>
      'This order expired. Return and create a new order; late payments follow the existing funding rules.';

  @override
  String get vCardOrderPollFailed =>
      'Status check temporarily failed. The app will keep retrying.';

  @override
  String get vCardGenericError =>
      'The membership card operation failed. Please try again.';

  @override
  String get vCardUnavailableSales =>
      'Membership cards or sales are not currently available. Please try again later.';

  @override
  String get vCardUnavailableBulk =>
      'Bulk card purchases are currently disabled. Reduce the quantity and request a new quote.';

  @override
  String get vCardErrQuoteChanged =>
      'The quote changed. Request a fresh quote before confirming.';

  @override
  String get vCardErrOpenOrderLimit =>
      'You have reached the pending card order limit. Complete an existing order first.';

  @override
  String get vCardErrWholesaleSelf =>
      'The purchaser cannot redeem wholesale inventory cards. Distribute them to end users.';

  @override
  String get vCardErrRedemptionFrozen =>
      'Card redemption is temporarily frozen. Please try again later.';

  @override
  String get vCardErrPreviewExpired =>
      'The redemption preview expired. Enter the activation code again.';

  @override
  String get vCardErrPreviewConsumed =>
      'This redemption preview was already used. Do not submit it again.';

  @override
  String get vCardErrScheduleChanged =>
      'The entitlement schedule changed. Preview again before confirming.';

  @override
  String get vCardErrRevealAuth =>
      'Verify your linked email before revealing a full activation code.';

  @override
  String get vCardErrRevealExpired =>
      'This reveal authorization expired. Verify again.';

  @override
  String get vCardErrUnavailable =>
      'This card cannot currently be viewed or operated on.';

  @override
  String get vCardErrExportUnavailable =>
      'Card export is currently unavailable.';

  @override
  String get vHelpTitle => 'Help Center';

  @override
  String get vHelpIntro =>
      'Outbound mode decides how traffic that has entered Verstro leaves your device; System proxy and Virtual NIC decide which traffic enters Verstro. This help is available offline.';

  @override
  String get vHelpQuickTitle => 'Quick start';

  @override
  String get vHelpQuickBody =>
      'In Profiles, tap Add profile to import a link, file, or QR code, or create a local profile. Your own profiles work without an account. For a Verstro subscription, sign in from My Account. Select a profile, choose a node if needed, and connect from Dashboard.';

  @override
  String get vHelpOutboundTitle => 'Outbound modes';

  @override
  String get vHelpOutboundIntro =>
      'Outbound modes decide only how traffic already inside Verstro leaves the device; they do not decide which apps or system traffic enter Verstro.';

  @override
  String get vHelpSmartTitle => 'Smart routing';

  @override
  String get vHelpSmartBody =>
      'Rules keep local networks, LAN resources, and services suitable for direct access direct, while traffic that needs a proxy uses a node. This usually reduces latency and data use and helps reach printers and NAS devices, so it is recommended for everyday use.';

  @override
  String get vHelpGlobalTitle => 'Global proxy';

  @override
  String get vHelpGlobalBody =>
      'Routes internet traffic that has already entered Verstro through the current node, while preserving system addresses, LAN traffic, and required bypasses. It does not automatically take over the whole device and is not necessarily faster. Use it for an inaccessible service, a consistent egress IP, development tests, or temporary troubleshooting, then return to Smart routing.';

  @override
  String get vHelpDirectBody =>
      'Traffic handled by Verstro reaches its destination directly. Your system proxy and tunnel settings still determine which traffic enters Verstro.';

  @override
  String get vHelpCoverageTitle => 'Traffic coverage';

  @override
  String get vHelpSystemProxyTitle => 'System proxy';

  @override
  String get vHelpSystemProxyBody =>
      'When enabled, Verstro writes the operating-system proxy settings, so browsers and other apps that honor the system proxy enter Verstro. When disabled, they no longer enter by that route. It needs no virtual adapter and fewer permissions, but terminals, Git, Docker, games, and some desktop apps may ignore it. If web pages fail after force-quitting, open Verstro once to clear leftover system proxy, or turn the proxy off in system settings.';

  @override
  String get vHelpTunTitle => 'Virtual NIC (TUN)';

  @override
  String get vHelpTunBody =>
      'When enabled, it creates a virtual network interface and takes traffic at the system network layer, including apps that do not read the system proxy. When disabled, it no longer provides system-level coverage; only the system proxy or manually configured app paths remain. It suits terminals, Git, brew, Docker, Electron, and similar apps. The first use may need administrator approval and can conflict with other VPNs, proxies, or security software. A Virtual NIC can work with Smart routing; it is not Global proxy.';

  @override
  String get vHelpDesktopRecommended =>
      'Recommended everyday setup: Smart routing + System proxy on + Virtual NIC on.';

  @override
  String get vHelpDesktopCombinations =>
      'System proxy on / Virtual NIC on: browsers and similar apps use the system proxy, while the Virtual NIC adds coverage for other traffic. This is the most complete coverage and is recommended for everyday use.\n\nSystem proxy on / Virtual NIC off: only apps that honor the system proxy are covered. Use this without administrator permission or when only a browser needs it.\n\nSystem proxy off / Virtual NIC on: the Virtual NIC primarily covers device traffic. This suits advanced users or troubleshooting a system-proxy conflict.\n\nSystem proxy off / Virtual NIC off: Verstro does not actively take over most system traffic. This is normally not recommended and is for troubleshooting only.';

  @override
  String get vHelpMobileVpnTitle => 'System VPN tunnel';

  @override
  String get vHelpMobileVpnBody =>
      'Android and iOS use the system VPN tunnel for traffic coverage. Approve the system prompt on the first connection. On mobile, choose an outbound mode and node; the desktop System proxy and Virtual NIC switches are not shown.';

  @override
  String get vHelpNodesTitle => 'Nodes and routes';

  @override
  String get vHelpNodesBody =>
      'Prefer automatic selection to balance latency and availability. If a service behaves unexpectedly, manually choose another node and reconnect. Node availability changes with the network environment.';

  @override
  String get vHelpAccountTitle => 'Account, subscription, and devices';

  @override
  String get vHelpAccountBody =>
      'Open My Account from the desktop sidebar or the account button on the mobile dashboard. Sign in to view your Verstro subscription, expiry, orders, and devices. For a subscription or device issue, check your account and network first.';

  @override
  String get vHelpPaymentTitle => 'Purchase and payment';

  @override
  String get vHelpPaymentBody =>
      'Check the plan, amount, and network before ordering. Pay only with the network and exact amount shown on the page, then wait for on-chain confirmation. For an unusual order, contact support with the order details.';

  @override
  String get vHelpUpdateTitle => 'Updates and installation help';

  @override
  String get vHelpUpdateBody =>
      'Download updates from official sources. If installation or an upgrade fails, check storage, system permissions, and the package source. Do not use modified packages from unknown sources.';

  @override
  String get vHelpFaqTitle => 'FAQ and troubleshooting';

  @override
  String get vHelpFaqModeDifferenceQ =>
      'What is the difference between Smart routing and Global proxy?';

  @override
  String get vHelpFaqModeDifferenceA =>
      'Smart routing uses rules to choose direct access or a node. Global proxy sends internet traffic that has already entered Verstro through the current node. Global proxy does not expand traffic coverage by itself, so Smart routing is preferred for everyday use.';

  @override
  String get vHelpFaqGlobalCoverageQ =>
      'Does Global proxy mean the entire device uses a proxy?';

  @override
  String get vHelpFaqGlobalCoverageA =>
      'No. Global proxy affects only traffic that has already entered Verstro. System proxy and Virtual NIC decide which app or system traffic enters it. For broader desktop coverage, turn on both; on mobile, the system VPN tunnel provides coverage.';

  @override
  String get vHelpFaqProxyAndTunQ =>
      'Do System proxy and Virtual NIC both need to be enabled?';

  @override
  String get vHelpFaqProxyAndTunA =>
      'For everyday use, enable both: System proxy covers apps that honor it, and Virtual NIC adds other apps. If Virtual NIC conflicts with another VPN, proxy, or security software, temporarily disable Virtual NIC and keep System proxy enabled. You may also use only System proxy without administrator permission or when you only need browser proxying.';

  @override
  String get vHelpFaqConnectedNoEffectQ =>
      'It says connected, but my IP or some apps have not changed. What should I do?';

  @override
  String get vHelpFaqConnectedNoEffectA =>
      'First check the System proxy and Virtual NIC switches, the current outbound mode, node, and other VPNs, then disconnect and reconnect. If it persists, confirm whether the app honors the system proxy; on desktop, enable Virtual NIC or temporarily use Global proxy to diagnose it, then restore Smart routing.';

  @override
  String get vHelpFaqTunPermissionQ =>
      'Why does Virtual NIC need administrator permission?';

  @override
  String get vHelpFaqTunPermissionA =>
      'Virtual NIC creates or changes a system network interface, so its first use may request administrator approval. Approve only a system prompt you recognize as Verstro. Verstro never asks for or receives your account or administrator password. Without permission, use System proxy first.';

  @override
  String get vHelpFaqDisableTunQ =>
      'When should I temporarily disable Virtual NIC?';

  @override
  String get vHelpFaqDisableTunA =>
      'Temporarily disable Virtual NIC and keep System proxy enabled if it conflicts with another VPN, proxy, or security software, if sleep or wake recovery is abnormal, or if you only need browser proxying. Re-enable Virtual NIC after diagnosing the issue to restore broader coverage.';

  @override
  String get vHelpFaqRestoreRecommendedQ =>
      'How do I restore the recommended configuration?';

  @override
  String get vHelpFaqRestoreRecommendedA =>
      'On desktop, select Smart routing, enable System proxy and Virtual NIC, then disconnect and reconnect. On mobile, select Smart routing and an appropriate node, and confirm that system VPN permission is still granted.';

  @override
  String get vHelpFaqMobileTogglesQ =>
      'Why are System proxy and Virtual NIC not shown on mobile?';

  @override
  String get vHelpFaqMobileTogglesA =>
      'Android and iOS use the system VPN tunnel to cover traffic instead of those desktop switches. Grant VPN permission when prompted, then choose an outbound mode and node.';

  @override
  String get vHelpContactTitle => 'Support and feedback';

  @override
  String get vHelpContactBody =>
      'Use the public group only for general troubleshooting and share your platform, app version, error text, and when it happened. Send order-related sensitive details by private email instead.';

  @override
  String get vSupportCommunityTitle => 'Telegram community group';

  @override
  String get vSupportPublicGroupPrivacy =>
      'Public-group privacy reminder: do not post email addresses, order numbers, TXIDs, wallet screenshots, card codes, subscription links, passwords, verification codes, private keys, or recovery phrases. You may share your platform, version, error text, and when it happened.';

  @override
  String get vSupportFeedbackPrivacy =>
      'Sensitive details may be sent privately to feedback@verstro.com, but never send passwords, verification codes, private keys, or recovery phrases.';

  @override
  String get vHelpWebTitle => 'Open full web help';

  @override
  String get vHelpWebSubtitle =>
      'Open the website help center in your system browser.';

  @override
  String get vHelpReplayTitle => 'Replay onboarding';

  @override
  String get vHelpReplaySubtitle =>
      'Review connection, mode, and platform guidance without changing your current network settings.';

  @override
  String get vOnboardingConnectTitle => 'Connect';

  @override
  String get vOnboardingConnectDesktopBody =>
      'Tap the Connect button on the main screen to connect or disconnect. The first use may request system permission.';

  @override
  String get vOnboardingConnectMobileBody =>
      'Tap the Connect button on the main screen to connect or disconnect. The first connection may request system VPN permission.';

  @override
  String get vOnboardingOutboundBody =>
      'Smart routing is recommended for everyday use. Use Global proxy temporarily only for a consistent egress or troubleshooting.';

  @override
  String get vOnboardingHelpTitle => 'Help';

  @override
  String get vOnboardingHelpBody => 'Replay this from Tools → Help Center.';

  @override
  String get vOnboardingSkip => 'Skip';

  @override
  String get vOnboardingBack => 'Back';

  @override
  String get vOnboardingNext => 'Next';

  @override
  String get vOnboardingFinish => 'Finish';

  @override
  String get vOnboardingOpenHelp => 'Open Help Center';

  @override
  String get vHelpOpenLinkFailed =>
      'Could not open the link. Please try again later.';

  @override
  String get vPromotionTitle => 'Promotions';

  @override
  String get vPromotionMyEntryTitle => 'My promotions';

  @override
  String get vPromotionMyEntrySubtitle =>
      'View available, used, and expired offers';

  @override
  String get vPromotionPublicTitle => 'Current offers';

  @override
  String get vPromotionAutomaticBest =>
      'The server automatically applies your best available offer at checkout.';

  @override
  String get vPromotionBadge => 'Offer available';

  @override
  String get vPromotionApply => 'Apply code';

  @override
  String get vPromotionApplying => 'Getting quote…';

  @override
  String get vPromotionCodeHint => 'Coupon code (optional)';

  @override
  String get vPromotionQuoteBase => 'Original price';

  @override
  String get vPromotionQuoteDiscount => 'Promotion';

  @override
  String get vPromotionQuoteAfter => 'After promotion';

  @override
  String get vPromotionNoDiscount =>
      'No additional promotion applies to this plan.';

  @override
  String get vPromotionAvailable => 'Available';

  @override
  String get vPromotionUnavailable => 'Unavailable';

  @override
  String get vPromotionUsed => 'Used';

  @override
  String get vPromotionReleased => 'Released';

  @override
  String get vPromotionHeld => 'Processing';

  @override
  String get vPromotionEmpty =>
      'No visible promotions or redemption history yet.';

  @override
  String get vPromotionUnsupported =>
      'Promotions are not supported by this server version.';

  @override
  String vPromotionDiscountRecord(Object amount) {
    return 'Saved $amount';
  }

  @override
  String get vPromotionQuoteExpired => 'The quote expired. Refreshing it once…';

  @override
  String vPromotionQuoteFailed(Object error) {
    return 'Unable to get a promotion quote: $error';
  }

  @override
  String get vPayPromotionDiscountLabel => 'Promotion discount';

  @override
  String get vAcctPendingTitle => 'Received for pending orders';

  @override
  String get vAcctPendingSubtitle =>
      'These funds are reserved for their orders, not available for other purchases.';

  @override
  String get vAcctPendingReceived => 'Received';

  @override
  String get vAcctPendingRemaining => 'Remaining';

  @override
  String get vAcctPendingTransfer => 'Awaiting transfer to balance';

  @override
  String get vAcctPendingContinue => 'Continue payment';

  @override
  String get vAcctCreditError => 'Unable to load funds. Please retry';

  @override
  String get vPayLocalExpiryTitle => 'Payment window ended';

  @override
  String get vPayLocalExpiryDesc =>
      'Do not send more funds. Server confirmation is still pending. If you have already paid, submit the transaction ID for verification.';

  @override
  String get vAcctPurchaseBalanceSubtitle =>
      'Includes unspent order funds · balance is applied after any discount';

  @override
  String get vAcctReusablePendingSubtitle =>
      'Already included in the available balance above; do not add it again. Continue payment, or place a new order to close the old order and reuse the funds.';

  @override
  String get vAcctReusablePendingExpired =>
      'Included in available balance. This order has expired; do not send more funds.';

  @override
  String get vEntTitle => 'My plan entitlements';

  @override
  String get vEntService => 'Current applied service';

  @override
  String get vEntCurrent => 'Active entitlements';

  @override
  String get vEntPending => 'Scheduled or paused';

  @override
  String get vEntHistory => 'Past entitlements';

  @override
  String get vEntEmpty => 'No records';

  @override
  String get vEntError => 'Could not load entitlements. Retry';

  @override
  String get vEntMore => 'Load more history';

  @override
  String get vEntEstimate =>
      'Estimated order and dates may change after early exhaustion or a higher-tier purchase. Future traffic is not currently available.';

  @override
  String get vEntSource => 'Source';

  @override
  String get vEntOrder => 'Order';

  @override
  String get vEntCard => 'Membership card';

  @override
  String get vEntRemaining => 'Remaining traffic';

  @override
  String get vEntUsage => 'Used / total traffic';

  @override
  String get vEntSeconds => 'Remaining service seconds';

  @override
  String get vEntPeriod => 'Service period';

  @override
  String get vEntEstimated => 'Estimated';

  @override
  String get vEntDevices => 'Device limit';

  @override
  String get vEntManual => 'Manual node selection';

  @override
  String get vEntAutomatic => 'Automatic node selection';

  @override
  String get vEntActive => 'Active';

  @override
  String get vEntScheduled => 'Queued';

  @override
  String get vEntPaused => 'Paused';

  @override
  String get vEntExpired => 'Expired';

  @override
  String get vEntExhausted => 'Exhausted';

  @override
  String get vEntRevoked => 'Revoked';

  @override
  String get vEntProcessing => 'Configuration pending. Refresh to verify';

  @override
  String get vEntNone => 'No applied service';

  @override
  String get vEntUpgrade => 'Preview discounted upgrade';

  @override
  String get vEntIndependent => 'Buy independently (no conversion)';

  @override
  String get vEntTarget => 'Target tier';

  @override
  String get vEntQuote => 'Get read-only quote';

  @override
  String get vEntUnsupported =>
      'Reliable final metering is unavailable. Conversion cannot execute; no funds or entitlements are reserved.';

  @override
  String get vEntAdmissionClosed =>
      'New conversions are temporarily closed. Preview only; no funds or entitlements are reserved.';

  @override
  String get vEntComparison => 'Before / new cycles total';

  @override
  String get vEntCompareHint =>
      'Covering the value does not guarantee equal duration or traffic. New cycles activate sequentially, not all at once.';

  @override
  String get vEntPrice => 'Product price / discount / net price';

  @override
  String get vEntAmounts => 'Conversion value / account credit / due';

  @override
  String get vEntSources => 'Conversion sources and exclusions';

  @override
  String get vEntExcluded => 'Excluded';

  @override
  String get vEntEligible => 'Eligible';

  @override
  String get vEntQuoteError =>
      'Quote failed. Retry; no ordinary order was created';

  @override
  String get vEntNoTarget =>
      'No eligible plan covers the full conversion value';

  @override
  String get vEntQuantity =>
      'Plan version / quantity / total days / total traffic';

  @override
  String get vEntAsOf => 'Valuation time / expires';

  @override
  String get vEntCredit => 'Use account credit';

  @override
  String get vEntConfirmed =>
      'Payment confirmed; activation is determined by the entitlement snapshot';

  @override
  String get vEntHistoryError => 'Could not load history. Retry.';

  @override
  String get vEntServiceTime => 'Remaining service time';

  @override
  String get vEntOriginal => 'Product price';

  @override
  String get vEntDiscount => 'Marketing discount';

  @override
  String get vEntNet => 'Net product price';

  @override
  String get vEntValue => 'Total conversion value';

  @override
  String get vEntCreditApplied => 'Account credit';

  @override
  String get vEntDue => 'Amount due';

  @override
  String get vEntPurchaseValue => 'Verified purchase value';

  @override
  String get vEntApproxValue => 'Estimated residual value (approx.)';

  @override
  String get vEntDuration => 'Service duration';

  @override
  String get vEntTraffic => 'Total traffic';

  @override
  String get vEntBefore => 'Participating original entitlements';

  @override
  String get vEntAfter => 'New entitlement totals (sequential cycles)';

  @override
  String get vEntDetails => 'Valuation details';

  @override
  String get vEntRetained =>
      'No new entitlement or configuration task was created. Original entitlements remain unchanged.';

  @override
  String get vEntIfImmediate =>
      'If execution becomes available, the new cycle would start immediately; this is only a preview.';

  @override
  String get vEntIfQueued =>
      'If execution becomes available, new cycles would queue without resetting the active Pro plan.';

  @override
  String get vEntExcludedUnknown =>
      'Historical funding or purchase snapshot cannot be verified. Original entitlement is preserved.';

  @override
  String get vEntExcludedAdjusted =>
      'Refunds or adjustments prevent reliable valuation. Original entitlement is preserved.';

  @override
  String get vEntExcludedTier =>
      'Not a lower-tier entitlement; existing service is retained.';

  @override
  String get vEntExcludedState =>
      'This state cannot be converted. Original record is retained.';

  @override
  String get vEntExcludedTrial =>
      'Trial or promotional funding does not contribute conversion value.';

  @override
  String get vEntExcludedEmpty => 'No remaining service value is convertible.';

  @override
  String get vEntExcludedUnpaid =>
      'No verifiable paid funding for this card; excluded from conversion.';

  @override
  String get vEntRefresh => 'Refresh all entitlements';

  @override
  String get vEntHistoryChanged =>
      'History changed. Refresh all entitlements; loaded records are retained until refresh.';

  @override
  String get vEntNoEligible =>
      'No eligible lower-tier entitlements. Review the source exclusions.';

  @override
  String get vEntUnverified =>
      'Existing service has not been verified against entitlement records';

  @override
  String get vEntReview =>
      'Entitlements require review; applied access is not confirmed';

  @override
  String get vEntRefunded => 'Recovered by refund';

  @override
  String get vEntRefundNote =>
      'The remaining entitlement was recovered; this does not mean all cash was refunded.';

  @override
  String get vEntNoAvailable =>
      'No target plans are currently available for purchase. Try again later.';

  @override
  String get vConvCreate => 'Accept quote and create conversion';

  @override
  String get vConvRetryCreate => 'Retry the same creation request';

  @override
  String get vConvConfirm => 'Confirm and continue';

  @override
  String get vConvAcceptQuote => 'Accept new quote and payment order';

  @override
  String get vConvRequote => 'Refresh quote (no charge)';

  @override
  String get vConvRefresh => 'Refresh conversion status';

  @override
  String get vConvCancel => 'Cancel and release held funds';

  @override
  String get vConvOpenPayment => 'View payment / verify transfer';

  @override
  String get vConvUnknown =>
      'Result not confirmed. Refresh an existing conversion or retry the same creation request; do not pay again.';

  @override
  String get vConvHeld => 'Conversion funds held (not available balance)';

  @override
  String get vConvRecoverySource => 'Expired payment funds';

  @override
  String get vConvRecoveryNone => 'Do not use previous payment';

  @override
  String get vConvRecoveryHint =>
      'Choose funds received for an expired upgrade, then request a new quote. Only the upgrade difference is covered; any excess stays in your balance. The balance switch only controls other wallet funds.';

  @override
  String get vConvCarry => 'Funds carried from the previous payment';

  @override
  String get vConvAwaiting => 'Awaiting payment; existing service continues';

  @override
  String get vConvReconfirm =>
      'Review the current quote and funding before confirming';

  @override
  String get vConvSettling =>
      'Checking final usage; do not repeat the operation';

  @override
  String get vConvSync =>
      'Conversion committed; service configuration is syncing';

  @override
  String get vConvCompleted => 'Conversion completed';

  @override
  String get vConvCancelled =>
      'Conversion cancelled; received funds are released under the balance rules';

  @override
  String get vConvExpired =>
      'Conversion expired; do not continue paying the old order';

  @override
  String get vConvRecovery =>
      'Safety recovery in progress. Funds and entitlements are preserved; refresh or contact support';

  @override
  String get vConvQuoteExpired => 'Quote expired. Refresh the quote first';

  @override
  String get vConvNew => 'Start a new preview';

  @override
  String get vConvEndHint =>
      'Only included entitlements end after successful settlement; excluded entitlements remain. Payment does not mean service is active.';

  @override
  String get vConvLogin => 'Sign in to view conversions';

  @override
  String get vConvOpen => 'View conversion status';

  @override
  String get vConvIdentity => 'Conversion ID';

  @override
  String get vConvConverted => 'Converted';

  @override
  String get vConvSource => 'Conversion period';

  @override
  String get vPurchaseIndependentTitle => 'Independent purchase';

  @override
  String get vPurchaseReviewTitle => 'Review plan';

  @override
  String get vPurchaseRenewalTiming =>
      'The new plan will follow your existing plan in the queue.';

  @override
  String get vPurchaseQueueTiming =>
      'This plan will start after higher-tier entitlements end.';

  @override
  String get vPurchaseUpgradeTiming =>
      'Review how your existing entitlement is applied before you confirm the upgrade.';

  @override
  String get vPurchaseFirstTiming =>
      'Service starts once the new plan is activated.';

  @override
  String get vPurchaseQuoteRefresh =>
      'Could not get a current quote. Try again.';

  @override
  String get vPurchaseReviewChanged =>
      'Your entitlement changed. Review the plan again.';

  @override
  String get vPurchaseLoadRetry =>
      'Could not load your account or subscription. Try again.';

  @override
  String get vPurchaseSignInAgain => 'Sign in again to buy a plan.';

  @override
  String get vPurchaseNoPlans => 'No plans are available right now.';

  @override
  String get vPurchasePaymentEstimate =>
      'Payment is in USDT (TRC20). The invoice shows the exact amount after discounts and balance.';

  @override
  String get vPurchasePreviewUpgrade => 'Preview upgrade';

  @override
  String get vPurchaseConfirmOrder => 'Confirm order';

  @override
  String get vPurchaseAutomaticHint =>
      'Renewals queue. Upgrades show a conversion preview.';

  @override
  String get vPurchaseIndependentHint =>
      'Creates a separate order without converting your existing plan.';

  @override
  String get vPurchaseUpgradeRequired =>
      'Your entitlements now require an upgrade preview. Refresh and select the plan again; no order was created.';

  @override
  String get vPurchaseEntitlementsUnverified =>
      'Your entitlements could not be verified. Refresh and select the plan again; do not pay a new order.';

  @override
  String get vPurchaseHistoryReview =>
      'Your service history needs review. Confirm only if you want a new paid service without converting old value.';

  @override
  String get vPurchaseHistoryReviewTitle => 'Confirm independent repurchase';

  @override
  String get vPurchaseHistoryReviewBody =>
      'This opens a new paid service without converting previous entitlements. Independent purchase is never chosen automatically.';

  @override
  String get vPurchaseHistoryReviewOk => 'Pay for a new service';

  @override
  String get vPlanRenewalExpired =>
      'Your plan has expired. Buy again below. VPN connects only after the new plan is active.';

  @override
  String get vPlanRenewalExhausted =>
      'Your plan data is used up. Buy again below. VPN connects only after the new plan is active.';

  @override
  String get vPlanRenewalNone =>
      'You have no active plan. Choose a plan and pay to start.';

  @override
  String get vPromotionCreditBlocked =>
      'This promotion cannot be combined with balance. You pay the discounted price.';

  @override
  String get vPromotionCreditPreview => 'Estimated payable';

  @override
  String get vEntRenewPremium => 'Renew Pro';

  @override
  String get vEntRenewStandard => 'Renew Standard';

  @override
  String get vEntBuyPaidPlan => 'Buy a paid plan';

  @override
  String get vAcctOrdersEntitlements => 'Orders and entitlements';

  @override
  String get vAcctEntitlementTab => 'Entitlements';

  @override
  String get vAcctOrderTab => 'Orders';

  @override
  String get vPlanOtherPlans => 'Other plans';

  @override
  String get vPlanStandardAfterPremium =>
      'Starts only after all Pro entitlements end; it does not downgrade the current service immediately.';

  @override
  String get vEntResumeConversion => 'Resume pending upgrade';

  @override
  String get vEntUpgradePremium => 'Upgrade to Pro';

  @override
  String get vEntConvertStandardToPremium =>
      'Convert Standard entitlement to Pro renewal';

  @override
  String get vPlanTierUnknown => 'Plan capabilities pending confirmation';

  @override
  String get vPlanTierUnknownDesc =>
      'This plan tier is not recognized. Review the current server details before purchase.';

  @override
  String get vProxySelectionFailed =>
      'Couldn\'t apply the selected server. Please try again.';

  @override
  String get vConnectionStatusTitle => 'Connection status';
}
