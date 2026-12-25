# 企业办公用品采购与领用管理系统（office-supply-system）

原生 JavaEE 课程设计项目，不使用 SSM 框架。
**已精简为四个核心模块：采购管理、库存管理、领用管理、审批管理。**

## 技术栈

| 项目 | 说明 |
| --- | --- |
| 框架 | 原生 JavaEE：Servlet 3.1 + JSP 2.3 + JSTL 1.2 |
| 持久层 | Apache Commons DbUtils 1.7 |
| 连接池 | Druid 1.2.8 |
| 数据库 | MySQL 5.7 / 8.x |
| 构建 | Maven（打包方式 war） |
| 服务器 | Tomcat 8.5 |
| JDK | JDK 8 |
| 测试 | JUnit 4.13.2 |

## 四个核心模块

| 模块 | 功能 | 可用角色 |
| --- | --- | --- |
| 采购管理 | 新增采购单、查看采购记录、采购单入库 | 采购管理员、仓库管理员、系统管理员 |
| 库存管理 | 物品入库、库存信息查询展示（低库存标红预警） | 仓库管理员、采购管理员、系统管理员 |
| 领用管理 | 员工提交物品领用申请、查看申请记录 | 全部角色 |
| 审批管理 | 管理人员对领用申请执行同意或驳回 | 部门主管、采购管理员、系统管理员 |

## 目录结构（精简后）

```
final assignment/
├── AI_LOG.md
├── README.md
├── build.bat
├── pom.xml
├── docs/
│   └── requirements.md
├── sql/
│   ├── office_supply.sql
│   └── fix_login_status.sql
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   ├── HelloServlet.java
│   │   │   └── com/office/
│   │   │       ├── dao/
│   │   │       ├── entity/
│   │   │       ├── filter/
│   │   │       ├── service/
│   │   │       ├── servlet/
│   │   │       └── util/
│   │   ├── resources/
│   │   │   └── druid.properties
│   │   └── webapp/
│   │       ├── index.jsp
│   │       ├── login.jsp
│   │       ├── noPermission.jsp
│   │       ├── common/
│   │       │   ├── message.jsp
│   │       │   ├── nav.jsp
│   │       │   ├── page.jsp
│   │       │   └── taglib.jsp
│   │       ├── css/
│   │       │   └── style.css
│   │       └── WEB-INF/
│   │           ├── web.xml
│   │           ├── error/
│   │           │   ├── 404.jsp
│   │           │   └── 500.jsp
│   │           └── views/
│   │               ├── welcome.jsp
│   │               ├── apply/
│   │               │   ├── applyDetail.jsp
│   │               │   ├── applyForm.jsp
│   │               │   └── applyList.jsp
│   │               ├── audit/
│   │               │   ├── auditDetail.jsp
│   │               │   └── auditList.jsp
│   │               ├── purchase/
│   │               │   ├── purchaseDetail.jsp
│   │               │   ├── purchaseForm.jsp
│   │               │   └── purchaseList.jsp
│   │               └── stock/
│   │                   ├── inboundForm.jsp
│   │                   └── stockList.jsp
│   └── test/
│       └── java/
│           └── com/office/
│               ├── service/
│               │   └── LoginTest.java
│               └── util/
│                   └── UtilTest.java
└── 赵秋月24110741044实验1.docx
    赵秋月24110741044实验2.docx
    赵秋月24110741044实验3.docx
    赵秋月24110741044实验4.docx
    赵秋月24110741044实验5.docx
    赵秋月24110741044实验6.docx
    赵秋月24110741044实验7.docx
    赵秋月24110741044实验8.docx

```

## 已删除的模块（相比完整版）

部门管理、角色管理、用户管理、用品分类管理、物品信息管理、供应商管理页面、
库存安全阈值设置、领用出库、借用归还登记、物品报废登记、操作日志页面、报表导出。

> 数据表仍保留，历史数据不受影响；供应商作为采购单的下拉数据源保留在 DAO 层。

## 核心流程（精简后）

**领用 → 审批**

```
员工提交领用申请  ──►  待审批(0)
                          ├─ 管理人员同意 ──► 事务扣减库存 ──► 已通过(1)
                          └─ 管理人员驳回 ──► 库存不变   ──► 已驳回(2)
```

**采购 → 入库**

```
新增采购单 ──► 待入库(0) ──► 仓库管理员执行入库 ──► 事务增加库存 ──► 已入库(3)
```

## 部署步骤

1. **初始化数据库**

   ```bash
   mysql -uroot -p < sql/office_supply.sql
   ```

2. **修改连接池配置**

   编辑 `src/main/resources/druid.properties`（该文件注释为纯 ASCII，避免 properties 编码问题）：

   ```properties
   driverClassName=com.mysql.jdbc.Driver
   url=jdbc:mysql://localhost:3306/office_supply?useUnicode=true&characterEncoding=utf8&useSSL=false
   username=root
   password=root
   ```

3. **构建 war 包**

   ```bash
   mvn clean package
   ```

4. **部署到 Tomcat 8.5**

   将 `target/office-supply-system.war` 放入 `%CATALINA_HOME%/webapps`，
   访问 `http://localhost:8080/office-supply-system/login.jsp`。

> 若数据库已存在且登录提示“该账号已被禁用”，执行：
> `mysql -uroot -p < sql/fix_login_status.sql`

## 演示账号（密码均为 123456，全部可正常登录）

| 账号 | 角色 | 可用模块 |
| --- | --- | --- |
| admin | 系统管理员 | 采购管理、库存管理、领用管理、审批管理（全部） |
| purch | 采购管理员 | 采购管理、库存查询、领用管理、审批管理 |
| stock | 仓库管理员 | 采购记录、库存管理（入库）、领用管理 |
| dept1 / dept2 | 部门主管 | 领用管理、审批管理（本部门） |
| emp1 / emp2 | 普通员工 | 领用管理（提交与查看自己的申请） |

> **登录说明**：`UserService.login` 已移除账号 `status` 禁用校验，
> 仅校验「账号存在 + 密码 MD5 正确」。未登录访问任意功能页会被 `LoginFilter` 拦截并跳回登录页；
> 已登录但角色无权限时由 `PermissionFilter` 拦截并跳转 `noPermission.jsp`。

## 权限矩阵（PermissionFilter）

| URL 前缀 | 允许角色 |
| --- | --- |
| `/purchase/` | ADMIN、PURCH、STOCK |
| `/stock/` | ADMIN、STOCK、PURCH |
| `/apply/` | ADMIN、EMP、DEPT、PURCH、STOCK |
| `/audit/` | ADMIN、DEPT、PURCH |

## UI 统一主题（商务蓝）

全站复用 `css/style.css`，各页面无需重复定义样式。

**配色**：主色 `#1677ff`、hover `#0958d9`、浅蓝 `#e8f3ff`、边框 `#e5e7eb`、背景 `#f5f7fa`、主文字 `#1f2937`、提示灰 `#6b7280`

**字体层级**

| 层级 | 字号 | 用法 |
| --- | --- | --- |
| 页面主标题 | 28px 加粗 | `h1`、首页问候 |
| 模块 / 卡片标题 | 20px 加粗 | `.panel-title`、`.section-title` |
| 表单 label、表头 | 16px | `.form-table th`、`.data-table th` |
| 正文、表格内容 | 15px | `body`、`.data-table td` |
| 提示 / 备注小字 | 13px 灰 | `.tips`、`.pagination .total`、`.tag` |

**布局与组件**

- 功能区块统一卡片：圆角 8px + 柔和阴影 + 内边距 24px（`.panel`）
- 顶部固定蓝色导航栏（`.layout-header`，`position: fixed`），白字显示系统名 + 账号 + 角色 + 部门 + 退出
- 侧边菜单选中项浅蓝高亮 + 左侧蓝色竖条（`.layout-side a.active`，由 `index.jsp` JS 切换）
- 表格：表头浅蓝、隔行浅底、hover 整行浅蓝高亮、圆角 8px
- 库存预警行：`.warning-row` 浅红底 + `.warning-tag` 标签
- 按钮：`.btn`（主操作，蓝）/ `.btn-default`（重置、取消，灰）/ `.btn-danger`（删除，红）/ `.btn-success`（新增、提交，主题蓝）
- 登录页：居中卡片、蓝色 28px 标题、输入框圆角 8px、登录按钮全屏宽蓝底 hover 变色
- 交互仅保留轻微 hover 变化，无花哨动画

## 本次精简改造涉及文件

| 类型 | 文件 / 目录 | 说明 |
| --- | --- | --- |
| 删除 | `servlet/` 下 10 个 Servlet | Dept、Role、User、GoodsType、Goods、Log、Export、ReturnRecord、Scrap、Outbound、Supplier |
| 删除 | `service/` 下 6 个 Service | Dept、Goods、GoodsType、Role、Scrap、Supplier、Stat |
| 删除 | `webapp/` 下 10 个 JSP 目录 | dept、role、user、type、goods、supplier、log、outbound、returnRecord、scrap |
| 重写 | `util/Constants.java` | 状态常量精简为 待审批/已通过/已驳回、待入库/已入库 |
| 重写 | `service/ApplyService.java` | 提交 + 单级审批（同意时事务扣库存） |
| 重写 | `service/PurchaseService.java` | 去掉审批，提交即待入库 |
| 重写 | `service/StockService.java` | 新增 `manualInbound()` 物品入库 |
| 重写 | `service/UserService.java` | 仅保留登录与查询 |
| 重写 | `dao/ApplyDao.java` | `updateAudit()` 替代原多级审批方法 |
| 重写 | `dao/PurchaseOrderDao.java` | 入库条件由 `status=1` 改为 `status=0` |
| 重写 | `filter/PermissionFilter.java` | 权限矩阵只保留四模块 |
| 重写 | `servlet/IndexServlet.java` | 去掉 StatService，改为四模块统计 |
| 重写 | `servlet/PurchaseServlet.java` | 去掉审批方法，改 DAO 取下拉数据 |
| 重写 | `servlet/StockServlet.java` | 新增 `toInbound` / `inbound` |
| 重写 | `servlet/ApplyServlet.java` | 去掉 GoodsService 依赖 |
| 重写 | `servlet/AuditServlet.java` | 双 scope 合并为单一 `submit` |
| 新增 | `webapp/stock/inboundForm.jsp` | 物品入库表单 |
| 重写 | `index.jsp`、`welcome.jsp` | 只保留四模块菜单与统计 |
| 重写 | 各模块 8 个 JSP | 去掉已裁剪功能与失效链接 |
| 更新 | `css/style.css` | 商务蓝主题 + 字体层级（全站复用） |
| 更新 | `resources/druid.properties` | 注释改为纯 ASCII，保证 Druid 启动正常 |
