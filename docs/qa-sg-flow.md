# 固定 SG 标记流：仅本地候选

> 现场状态更新：9b3b按本人批准已安装固定26925并通过后置SHA/UID，READY放行未过，SG Activity/诊断连接/标记均未启动；保留26925/数据，旧批已闭窗不重试。以下未安装文字属于历史本地构建阶段，不作为当前状态。

> 2026-10-30后续：固定26925已从客户端源码0ff36566本地构建，SHA8fef40152fce397ad531318bec7183fd96b7ee676afb4130a8851fde24d4b8ab、51,743,188B，原测试签名/16KiB通过；未安装或实机运行。以下保留首次源码交付记录；整包单次执行器/审批由主仓sg-flow-package证据管理。

本实现新增默认关闭的独立 QA Activity/Provider，仅 dev 包、UID10404、DUMP 权限和原 QA build flag 可用。未构建/安装 APK、未运行手机；旧 NetworkControl/26924 原入口不改。生产构建沿原 false manifest placeholder 禁用入口。

SgFlowActivity 不启动 Flutter/MainActivity，不取账号或订阅，不切网或 VPN。App 可见网络资格已知、无可见 VPN、active 非 VPN/INTERNET/VALIDATED 才使用 active Network 创建 socket；最多两次快照，原10秒总预算/5秒 connect 上限/单次关闭，网络身份及 transport 前后稳定。WiFi或移动均可，不为本候选切换网络。

SgMarker 固定 IPv4 168.144.45.134:8443，没有 target 参数或 DNS。connect 返回后重新核同一截止/取消门，再仅一次 write ASCII `VSG1:` + 本批32位hex随机nonce（37字节）；无 TLS/HTTP/读取/重试。TCP协议自身可能重传，37仅为应用 write 字节预算。原端口不是标记协议服务，标记不是合法 Reality 握手，可能被服务正常拒绝并记录；不证明 Reality、出口或容量。

独立持久命名空间 verstro-sg-flow-candidate-v1：一次claim，单nonce、一次DUMP只读Provider取回≤8KiB，销毁回调仅说明本Activity回调。schema sg-flow-result/v1、sg-flow-envelope/v1，固定targetClass/port及实际BuildConfig.VERSION_CODE；不伪造固定APK版本。operationReturned是connect+marker操作；tcpConnectReturned、markerWriteInvoked、markerWritten分开，失败bodyBytes未知、上界37。watchdog所有marker派生字段null，不能事后补写成功。

主机测试：SgMarkerTest（16断言）、SgNetworkControlTest（51断言），旧NetworkControlTest（52断言）；Android31 javac包含全部QA类，仅编译stub BuildConfig，不冒完整Gradle/APK或实机结果。现场前必须构建固定签名APK、核版本/SHA/权限及一次执行器，并明确批准新更新、入口、37字节和观察范围；本候选没有现场授权。
