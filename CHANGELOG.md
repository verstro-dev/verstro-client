## v1.4.24

- 简化账号入口、独立购买和续购流程，先展示报价，再由用户确认下单。
- 升级至 FlClash 0.9.5 基线，更新移动端和桌面端导航，保留现有 Verstro 账号和订阅功能。

## 未发布（优化分支本地候选）

- 1.4.23 候选：失效登录可重新登录，普通网络错误保留重试；旧退出或旧用户刷新不会清除新登录。
- 购买页只显示一份可恢复付款的历史；“权益已入账”描述历史入账，当前可用状态由余额和连接资料单独显示。

- 认证服务器明确返回 Flex 服务时，账户展示记录余额、商业用完为止与退款恢复记录，并复用普通订阅导入路径；技术租约不显示为商品到期。订阅读取与恢复分页隔离旧会话和迟到响应。服务端默认未装配、销售关闭。

- Flex 显式回环预览接账户付款历史、退款与异常入款恢复记录，区分冻结、未知、完成及消费抵减；支持分页，切换账户和退出撤销旧记录。销售保持关闭。

## v1.4.21

- 试用开通中显示等待说明，并轮询订阅状态；就绪后再进入首页
- 权益卡与套餐页解耦，试用按首购展示，改善套餐信息刷新
- 使用应用命名空间哈希的系统设备身份，减少同设备重装后的重复登记；不自动删除无法确认同机的历史记录

## v1.4.19

- 过期复购按权益快照决定独立购买入口，无剩余权益时走续费主页
- 优惠后余额必抵扣；报价、发票和订单展示余额抵扣与新支付拆分
- 会员卡默认使用账户余额；营销余额可买卡、不可退现

## v1.4.18

- 准备 v1.4.18 多套餐展示优化版本

- 补齐未知套餐与窄屏交互验证

- 绑定套餐展示到账户权益快照

- 修正套餐展示身份与权益记录

- 优化多套餐权益与续购展示

## v1.4.17

- 分开展示当前、排队与历史套餐，清晰呈现各套餐剩余流量和有效期
- 完善同档续购与折价换购流程，展示服务端报价、抵扣及待付金额
- 区分换购入口暂时关闭与计量能力不足，改善相关操作提示

## v1.4.16

- fix(account): 展示待补款资金并同步付款和到期状态

## v1.4.15

- 支持同一订单拆分多笔 USDT 付款，按整数 cents 展示累计到账、剩余金额与完成后的超额余额
- 对链上待确认结果按服务端 `retry_after_seconds` 明确倒计时，避免重复付款或过早重试
- 将付款页与帮助中心的客服入口降级为公开群 `@verstro_chat`，并区分公开群与私下邮件的隐私边界

## v1.4.14

- release: 准备 v1.4.14 套餐支付修复

- fix(payment): 防止套餐报价请求被自动取消

## v1.4.13

- release: 准备 v1.4.13 分享文案修正

- task(marketing): 修正 MKT-FND-003 App 分享文案

## v1.4.12

- release: 准备 v1.4.12 促销分析体验

- feat(client): 采集可见促销曝光事件

## v1.4.11

- 在套餐页展示公开活动、我的优惠和服务端权威优惠明细
- 支持统一优惠码报价、报价过期自动刷新及旧后端安全降级
- 付款明细区分统一促销优惠与旧优惠券折扣

## v1.4.10

- 统一仪表盘右上角连接、编辑与帮助按钮的尺寸和点击区域，并将帮助入口调整到最右侧

## v1.4.9

- 修复启用“减少动态效果”时新手引导仍播放横向翻页动画的问题

- 修复键盘聚焦“跳过”“上一步”“打开帮助中心”或“完成”后，Enter 被全局下一步动作截获的问题

## v1.4.8

- fix(release): 兼容 Build-tools 37 签名输出

## v1.4.7

- ci: 保留 Android 预发布构建路径

- release: 加固 Android 正式包校验

- release: 准备 v1.4.7 帮助体验

- test(onboarding): 加固自动启动协调合同

- feat(onboarding): 首次进入仪表盘自动展示

- feat(onboarding): 添加一次性五步功能引导

- feat(help): 添加原生帮助中心双入口

- fix(help): 补全四语言 FAQ 排查边界

- feat(help): 添加四语言帮助内容模型

## v1.4.6

- fix(macos): 修复菜单栏模板图标显示

## v1.4.5

- fix(payment): 明确错额付款 TXID 认领流程

- docs: 记录 v1.4.4 发布验收

- fix(ci): 允许 changelog 写回并补齐 v1.4.4

## v1.4.4

- 同步 Mihomo 核心安全与稳定性更新，修复 SOCKS4、Vision TLS、Trojan UDP 与 QUIC 嗅探相关崩溃和边界问题

- 完成 Android 真机 TUN + VLESS-Reality 出口 IP 冒烟验证

## v1.4.3

- 新增会员卡与激活码：支持服务端实时报价、USDT 购买、脱敏库存、安全揭示与分享、兑换预览/确认及权益时间线

- 支持普通用户零售赠送卡和分级批发库存；批发购买者本人不可兑换，首触归因与既有推荐关系按平台规则处理

## v1.4.2

- 完善合作伙伴专属价闭环：分享链接注册归因、App 与网站统一展示专属价、下单确认价变更保护

- 认证分销与总代的套餐设价界面区分平台价、拿货价和最低可售价，避免错误估算收益

## v1.4.1

- 套餐价格策略更新；订单历史改为显示订单实际成交基价，调价前后的订单金额均准确保留

## v1.4.0

- 全面支持多语言（简体中文 / English / 日本語 / Русский）：应用界面、套餐名、付款结果、优惠码与错误提示均随系统语言自动切换

## v1.3.8

- 修复 Windows 覆盖安装升级后首次代理节点加载不出、需重启的问题

- 修复 Linux 覆盖安装升级后反复弹管理员密码框、无法输入的问题

- 修复 Linux 版无法用 apt / dnf 卸载 (包名规范化为小写 verstro)

## v1.3.7

- 修复系统托盘图标四角在深色背景下露出白色尖角 (Windows / macOS / Linux 三端托盘三态图标)

## v1.3.6

- 修复应用图标四角在深色背景下露出白色尖角 (Windows / macOS)

## v1.3.5

- Windows / Linux 桌面版首次发布支持

- 修复 Windows 版核心进程启动崩溃 (无法连接节点)

- 修复桌面端未登录时主窗口不显示

- Windows 应用图标 / 系统托盘图标品牌化

## v1.3.4

- 分享推广：分享海报（可存 PNG）+ 三风格推荐文案，账号页/推广中心双入口

- 付款兜底：USDT 多付自动成单差额入余额；少付/过期到账入余额引导重下单

- 付款页交易所提现手续费提醒

- 提现透明化：余额四态 + 提现记录 + 链上 TxID

- 过期订单一键重新下单（余额自动抵扣）

## v0.8.92

- Add sqlite store

- Optimize android quick action

- Optimize backup and restore

- Optimize more details

## v0.8.91

- Fix windows some issues

- Optimize overwrite handle

- Optimize access control page

- Optimize some details

## v0.8.90

- Fix android tile service

- Support append system DNS

- Fix some issues

- Update changelog

## v0.8.89

- Fix some issues

- Optimize Windows service mode

- Update core

- Update changelog

## v0.8.88

- Add android separates the core process

- Support core status check and force restart

- Optimize proxies page and access page

- Update flutter and pub dependencies

- Update go version

- Optimize more details

- Update changelog

## v0.8.87

- Optimize desktop view

- Optimize logs, requests, connection pages

- Optimize windows tray auto hide

- Optimize some details

- Update core

- Update changelog

## v0.8.86

- Fix windows tun issues

- Optimize android get system dns

- Optimize more details

- Update changelog

## v0.8.85

- Support override script

- Support proxies search

- Support svg display

- Optimize config persistence

- Add some scenes auto close connections

- Update core

- Optimize more details

## v0.8.84

- Fix windows service verify issues

- Update changelog

## v0.8.83

- Add windows server mode start process verify

- Add linux deb dependencies

- Add backup recovery strategy select

- Support custom text scaling

- Optimize the display of different text scale

- Optimize windows setup experience

- Optimize startTun performance

- Optimize android tv experience

- Optimize default option

- Optimize computed text size

- Optimize hyperOS freeform window

- Add developer mode

- Update core

- Optimize more details

- Add issues template

- Update changelog

## v0.8.82

- Optimize android vpn performance

- Add custom primary color and color scheme

- Add linux nad windows arm release

- Optimize requests and logs page

- Fix map input page delete issues

- Update changelog

## v0.8.81

- Add rule override

- Update core

- Optimize more details

- Update changelog

## v0.8.80

- Optimize dashboard performance

- Fix some issues

- Fix unselected proxy group delay issues

- Fix asn url issues

- Update changelog

## v0.8.79

- Fix tab delay view issues

- Fix tray action issues

- Fix get profile redirect client ua issues

- Fix proxy card delay view issues

- Add Russian, Japanese adaptation

- Fix some issues

- Update changelog

## v0.8.78

- Fix list form input view issues

- Fix traffic view issues

- Update changelog

## v0.8.77

- Optimize performance

- Update core

- Optimize core stability

- Fix linux tun authority check error

- Fix some issues

- Fix scroll physics error

- Update changelog

## v0.8.75

- Add windows storage corruption detection

- Fix core crash caused by windows resource manager restart

- Optimize logs, requests, access to pages

- Fix macos bypass domain issues

- Update changelog

## v0.8.74

- Fix some issues

- Update changelog

## v0.8.73

- Update popup menu

- Add file editor

- Fix android service issues

- Optimize desktop background performance

- Optimize android main process performance

- Optimize delay test

- Optimize vpn protect

- Update changelog

## v0.8.72

- Update core

- Fix some issues

- Update changelog

## v0.8.71

- Remake dashboard

- Optimize theme

- Optimize more details

- Update flutter version

- Update changelog

## v0.8.70

- Support better window position memory

- Add windows arm64 and linux arm64 build script

- Optimize some details

## v0.8.69

- Remake desktop

- Optimize change proxy

- Optimize network check

- Fix fallback issues

- Optimize lots of details

- Update change.yaml

- Fix android tile issues

- Fix windows tray issues

- Support setting bypassDomain

- Update flutter version

- Fix android service issues

- Fix macos dock exit button issues

- Add route address setting

- Optimize provider view

- Update changelog

- Update CHANGELOG.md

## v0.8.67

- Add android shortcuts

- Fix init params issues

- Fix dynamic color issues

- Optimize navigator animate

- Optimize window init

- Optimize fab

- Optimize save

## v0.8.66

- Fix the collapse issues

- Add fontFamily options

## v0.8.65

- Update core version

- Update flutter version

- Optimize ip check

- Optimize url-test

## v0.8.64

- Update release message

- Init auto gen changelog

- Fix windows tray issues

- Fix urltest issues

- Add auto changelog

- Fix windows admin auto launch issues

- Add android vpn options

- Support proxies icon configuration

- Optimize android immersion display

- Fix some issues

- Optimize ip detection

- Support android vpn ipv6 inbound switch

- Support log export

- Optimize more details

- Fix android system dns issues

- Optimize dns default option

- Fix some issues

- Update readme

## v0.8.60

- Fix build error2

- Fix build error

- Support desktop hotkey

- Support android ipv6 inbound

- Support android system dns

- fix some bugs

## v0.8.59

- Fix delete profile error

## v0.8.58

- Fix submit error 2

- Fix submit error

- Optimize DNS strategy

- Fix the problem that the tray is not displayed in some cases

- Optimize tray

- Update core

- Fix some error

## v0.8.57

- Fix tun update issues

- Add DNS override
- Fixed some bugs
- Optimize more detail

- Add Hosts override

## v0.8.56

- fix android tip error
- fix windows auto launch error

## v0.8.55

- Fix windows tray issues

- Optimize windows logic

- Optimize app logic

- Support windows administrator auto launch

- Support android close vpn

## v0.8.53

- Change flutter version

- Support profiles sort

- Support windows country flags display

- Optimize proxies page and profiles page columns

## v0.8.52

- Update flutter version

- Update version

- Update timeout time

- Update access control page

- Fix bug

## v0.8.51

- Optimize provider page

- Optimize delay test

- Support local backup and recovery

- Fix android tile service issues

## v0.8.49

- Fix linux core build error

- Add proxy-only traffic statistics

- Update core

- Optimize more details

- Merge pull request #140 from txyyh/main

- 添加自建 F-Droid 仓库相关 workflow
- Rename readme fingerprint

- Rename workflow deploy repo name

- Add download guide to README

- Add push release files to fdroid-repo

## v0.8.48

- Optimize proxies page

- Fix ua issues

- Optimize more details

## v0.8.47

- Fix windows build error

## v0.8.46

- Update app icon

- Fix desktop backup error

- Optimize request ua

- Change android icon

- Optimize dashboard

## v0.8.44

- Remove request validate certificate

- Sync core

## v0.8.43

- Fix windows error

## v0.8.42

- Fix setup.dart error

- Fix android system proxy not effective

- Add macos arm64

## v0.8.41

- Optimize proxies page

- Support mouse drag scroll

- Adjust desktop ui

- Revert "Fix android vpn issues"

- This reverts commit 891977408e6938e2acd74e9b9adb959c48c79988.

## v0.8.40

- Fix android vpn issues

- Fix android vpn issues

- Rollback partial modification

## v0.8.39

- Fix the problem that ui can't be synchronized when android vpn is occupied by an external

- Override default socksPort,port

## v0.8.38

- Fix fab issues

## v0.8.37

- Update version

- Fix the problem that vpn cannot be started in some cases

- Fix the problem that geodata url does not take effect

## v0.8.36

- Update ua

- Fix change outbound mode without check ip issues

- Separate android ui and vpn

- Fix url validate issues 2

- Add android hidden from the recent task

- Add geoip file

- Support modify geoData URL

## v0.8.35

- Fix url validate issues

- Fix check ip performance problem

- Optimize resources page

## v0.8.34

- Add ua selector

- Support modify test url

- Optimize android proxy

- Fix the error that async proxy provider could not selected the proxy

## v0.8.33

- Fix android proxy error

- Fix submit error

- Add windows tun

- Optimize android proxy

- Optimize change profile

- Update application ua

- Optimize delay test

## v0.8.32

- Fix android repeated request notification issues

## v0.8.31

- Fix memory overflow issues

## v0.8.30

- Optimize proxies expansion panel 2

- Fix android scan qrcode error

## v0.8.29

- Optimize proxies expansion panel

- Fix text error

## v0.8.28

- Optimize proxy

- Optimize delayed sorting performance

- Add expansion panel proxies page

- Support to adjust the proxy card size

- Support to adjust proxies columns number

- Fix autoRun show issues

- Fix Android 10 issues

- Optimize ip show

## v0.8.26

- Add intranet IP display

- Add connections page

- Add search in connections, requests

- Add keyword search in connections, requests, logs

- Add basic viewing editing capabilities

- Optimize update profile

## v0.8.25

- Update version

- Fix the problem of excessive memory usage in traffic usage.

- Add lightBlue theme color

- Fix start unable to update profile issues

- Fix flashback caused by process

## v0.8.23

- Add build version

- Optimize quick start

- Update system default option

## v0.8.22

- Update build.yml

- Fix android vpn close issues

- Add requests page

- Fix checkUpdate dark mode style error

- Fix quickStart error open app

- Add memory proxies tab index

- Support hidden group

- Optimize logs

- Fix externalController hot load error

## v0.8.21

- Add tcp concurrent switch

- Add system proxy switch

- Add geodata loader switch

- Add external controller switch

- Add auto gc on trim memory

- Fix android notification error

## v0.8.20

- Fix ipv6 error

- Fix android udp direct error

- Add ipv6 switch

- Add access all selected button

- Remove android low version splash

## v0.8.19

- Update version

- Add allowBypass

- Fix Android only pick .text file issues

## v0.8.18

- Fix search issues

## v0.8.17

- Fix LoadBalance, Relay load error

- Fix build.yml4

- Fix build.yml3

- Fix build.yml2

- Fix build.yml

- Add search function at access control

- Fix the issues with the profile add button to cover the edit button

- Adapt LoadBalance and Relay

- Add arm

- Fix android notification icon error

## v0.8.16

- Add one-click update all profiles
- Add expire show

## v0.8.15

- Temp remove tun mode

- Remove macos in workflow

- Change go version

## v0.8.14

- Update Version

- Fix tun unable to open

## v0.8.13

- Optimize delay test2

- Optimize delay test

- Add check ip

- add check ip request

## v0.8.12

- Fix the problem that the download of remote resources failed after GeodataMode was turned on, which caused the
  application to flash back.

- Fix edit profile error

- Fix quickStart change proxy error

- Fix core version

## v0.8.10

- Fix core version

## v0.8.9

- Update file_picker

- Add resources page

- Optimize more detail

- Add access selected sorted

- Fix notification duplicate creation issue

- Fix AccessControl click issue

## v0.8.7

- Fix Workflow

- Fix Linux unable to open

- Update README.md 3

- Create LICENSE
- Update README.md 2

- Update README.md

- Optimize workFlow

## v0.8.6

- optimize checkUpdate

## v0.8.5

- Fix submit error

## v0.8.4

- add WebDAV

- add Auto check updates

- Optimize more details

- optimize delayTest

## v0.8.2

- upgrade flutter version

## v0.8.1

- Update kernel
- Add import profile via QR code image

## v0.8.0

- Add compatibility mode and adapt clash scheme.

## v0.7.14

- update Version

- Reconstruction application proxy logic

## v0.7.13

- Fix Tab destroy error

## v0.7.12

- Optimize repeat healthcheck

## v0.7.11

- Optimize Direct mode ui

## v0.7.10

- Optimize Healthcheck

- Remove proxies position animation, improve performance
- Add Telegram Link

- Update healthcheck policy

- New Check URLTest

- Fix the problem of invalid auto-selection

## v0.7.8

- New Async UpdateConfig

- add changeProfileDebounce

- Update Workflow

- Fix ChangeProfile block

- Fix Release Message Error

## v0.7.7

- Update Selector 2

## v0.7.6

- Update Version

- Fix Proxies Select Error

## v0.7.5

- Fix the problem that the proxy group is empty in global mode.

- Fix the problem that the proxy group is empty in global mode.

## v0.7.4

- Add ProxyProvider2

## v0.7.3

- Add ProxyProvider

- Update Version

- Update ProxyGroup Sort

- Fix Android quickStart VpnService some problems

## v0.7.1

- Update version

- Set Android notification low importance

- Fix the issue that VpnService can't be closed correctly in special cases

- Fix the problem that TileService is not destroyed correctly in some cases

- Adjust tab animation defaults

- Add Telegram in README_zh_CN.md

- Add Telegram

## v0.7.0

- update mobile_scanner

- Initial commit
