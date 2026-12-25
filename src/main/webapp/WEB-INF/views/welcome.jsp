<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    首页（原「首页看板」，已按需求改名为「首页」）
    ============================================================
    由 IndexServlet.welcome() 转发：/index/welcome -> /welcome.jsp

    页面结构顺序（按需求）：
      1. 顶部固定横向导航栏
      2. Banner 区域
      3. 数据统计卡片（待审批领用申请 / 待入库采购单 / 库存物品种类 / 库存预警数量）
      4. 系统功能说明表格
      5. 快捷操作按钮组（已移动到页面最底部）

    编码：首行 page 指令 + head 内 meta charset 双保险，中文不会乱码
    注意：本页完全自包含（内嵌 CSS），不使用 include 片段，
          避免片段被展开到 <!DOCTYPE> 之前导致浏览器怪异模式、排版错乱
--%>
<c:if test="${empty sessionScope.loginUser}">
    <c:redirect url="/login.jsp?msg=timeout"/>
</c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>首页 - 办公用品采购与领用管理系统</title>
    <style>
        /* ===== 全局主题（与登录页一致） ===== */
        :root {
            --primary: #163a70;
            --primary-dark: #0f2b56;
            --primary-light: #eef3fa;
            --border: #dfe3e8;
            --border-light: #eef1f5;
            --bg: #f5f7fa;
            --text-main: #163a70;
            --text-body: #374151;
            --text-muted: #8c93a1;
            --nav-h: 62px;
        }

        * { box-sizing: border-box; }
        html, body { margin: 0; padding: 0; }

        body {
            font-family: "Microsoft YaHei", "微软雅黑", "PingFang SC",
                         "Helvetica Neue", Arial, sans-serif;
            font-size: 15px;
            line-height: 1.8;
            color: var(--text-body);
            background: var(--bg);
            padding-top: var(--nav-h);
            -webkit-font-smoothing: antialiased;
        }

        /* 清除 a 标签默认蓝色与下划线 */
        a { color: var(--text-muted); text-decoration: none; }
        a:hover { color: var(--primary); text-decoration: none; }

        /* ===== 顶部固定导航栏 ===== */
        .site-nav {
            position: fixed; top: 0; left: 0; right: 0; z-index: 999;
            height: var(--nav-h);
            background: var(--primary);
            box-shadow: 0 2px 12px rgba(22, 58, 112, .18);
        }

        .site-nav-inner {
            max-width: 1200px; margin: 0 auto; height: 100%;
            padding: 0 24px;
            display: flex; align-items: center; justify-content: space-between;
            gap: 24px;
        }

        .site-logo {
            flex: 0 0 auto;
            color: #ffffff; font-size: 17px; font-weight: 700;
            letter-spacing: .5px; white-space: nowrap;
        }
        .site-logo:hover { color: #ffffff; }

        .site-nav-menu {
            flex: 1 1 auto;
            display: flex; align-items: center; justify-content: flex-end;
            gap: 4px; overflow-x: auto;
        }

        .site-nav-menu a {
            position: relative;
            display: block; padding: 9px 16px;
            border-radius: 6px;
            color: rgba(255, 255, 255, .9);
            font-size: 15px; white-space: nowrap;
            transition: background-color .18s ease, color .18s ease;
        }

        /* hover：底色变化 */
        .site-nav-menu a:hover {
            background: rgba(255, 255, 255, .13);
            color: #ffffff;
        }

        /* hover：底部下划线 */
        .site-nav-menu a::after {
            content: "";
            position: absolute; left: 16px; right: 16px; bottom: 5px;
            height: 2px; background: transparent;
            transition: background-color .18s ease;
        }
        .site-nav-menu a:hover::after { background: rgba(255, 255, 255, .85); }

        /* 当前页高亮：白底深蓝字 */
        .site-nav-menu a.active {
            background: #ffffff; color: var(--primary); font-weight: 600;
        }
        .site-nav-menu a.active::after { background: transparent; }

        /* 退出登录：描边按钮 */
        .site-nav-menu a.nav-logout {
            margin-left: 10px; padding: 7px 15px;
            border: 1px solid rgba(255, 255, 255, .55); line-height: 1.4;
        }
        .site-nav-menu a.nav-logout:hover {
            background: rgba(255, 255, 255, .16); border-color: #ffffff;
        }
        .site-nav-menu a.nav-logout::after { display: none; }

        /* ===== Banner ===== */
        .banner {
            position: relative; overflow: hidden;
            background: linear-gradient(135deg, #163a70 0%, #24549b 55%, #2f68b8 100%);
            color: #ffffff;
            padding: 74px 24px 78px;
        }
        .banner::after {
            content: ""; position: absolute; right: -140px; top: -120px;
            width: 460px; height: 460px; border-radius: 50%;
            background: rgba(255, 255, 255, .06); pointer-events: none;
        }
        .banner-inner {
            position: relative; z-index: 1;
            max-width: 1200px; margin: 0 auto;
        }
        .banner-title {
            margin: 0 0 16px;
            font-size: 36px; font-weight: 700; letter-spacing: 2px;
            line-height: 1.35; color: #ffffff;
        }
        .banner-sub {
            margin: 0; max-width: 760px;
            font-size: 16px; line-height: 2;
            color: rgba(255, 255, 255, .87);
        }

        /* ===== 主体容器 ===== */
        .main {
            max-width: 1200px; margin: 0 auto;
            padding: 64px 24px 48px;
        }

        .section-head { margin-bottom: 26px; }

        .section-title {
            position: relative; margin: 0 0 12px; padding-bottom: 14px;
            font-size: 24px; font-weight: 700; letter-spacing: 1px;
            color: var(--text-main); line-height: 1.4;
        }
        .section-title::after {
            content: ""; position: absolute; left: 0; bottom: 0;
            width: 48px; height: 3px; background: var(--primary);
        }
        .section-desc {
            margin: 0; font-size: 14px; line-height: 1.9; color: var(--text-muted);
        }

        /* ===== 白色圆角卡片 ===== */
        .panel {
            margin-bottom: 26px;
            padding: 32px;
            background: #ffffff;
            border: 1px solid var(--border-light);
            border-radius: 12px;
            box-shadow: 0 4px 24px rgba(22, 58, 112, .07), 0 1px 4px rgba(22, 58, 112, .04);
        }

        .panel-title {
            margin: 0 0 24px; padding-bottom: 14px;
            border-bottom: 1px solid var(--border-light);
            font-size: 19px; font-weight: 700;
            color: var(--text-main); line-height: 1.4;
        }

        /* ===== 数据统计卡片：flex 横向 ===== */
        .stat-row {
            display: flex; flex-wrap: wrap; gap: 22px;
            margin-bottom: 26px;
        }
        .stat-card {
            flex: 1 1 220px;
            padding: 26px 24px;
            background: #ffffff;
            border: 1px solid var(--border-light);
            border-left: 4px solid var(--primary);
            border-radius: 12px;
            box-shadow: 0 4px 24px rgba(22, 58, 112, .07);
            transition: box-shadow .18s ease, transform .18s ease;
        }
        .stat-card:hover {
            box-shadow: 0 10px 28px rgba(22, 58, 112, .13);
            transform: translateY(-3px);
        }
        .stat-label {
            font-size: 14px; color: var(--text-muted); line-height: 1.7;
        }
        .stat-value {
            margin-top: 10px;
            font-size: 32px; font-weight: 700; line-height: 1.2;
            color: var(--primary);
        }
        .stat-card.warn { border-left-color: #b26a00; }
        .stat-card.warn .stat-value { color: #b26a00; }
        .stat-card.danger { border-left-color: #cf1322; }
        .stat-card.danger .stat-value { color: #cf1322; }
        .stat-card.success { border-left-color: #1a7f37; }
        .stat-card.success .stat-value { color: #1a7f37; }

        /* ===== 表格 ===== */
        .data-table {
            width: 100%; border-collapse: separate; border-spacing: 0;
            font-size: 14px;
            border: 1px solid var(--border-light);
            border-radius: 8px; overflow: hidden;
            background: #ffffff;
        }
        .data-table th, .data-table td {
            padding: 13px 16px; text-align: left;
            border-bottom: 1px solid var(--border-light);
            line-height: 1.7;
        }
        .data-table th {
            background: var(--primary-light);
            color: var(--text-main);
            font-size: 14px; font-weight: 700;
            border-bottom: 1px solid #dde6f2;
            white-space: nowrap;
        }
        .data-table tbody tr:nth-child(even) td { background: #fafbfd; }
        .data-table tbody tr:hover td { background: var(--primary-light); }
        .data-table tbody tr:last-child th,
        .data-table tbody tr:last-child td { border-bottom: none; }

        .tips {
            margin: 16px 0 0; font-size: 13px; line-height: 1.9;
            color: var(--text-muted);
        }

        /* ===== 按钮（与登录页统一：圆角 6px、深蓝、hover 加深） ===== */
        .btn {
            display: inline-block;
            height: 40px; padding: 0 20px;
            border: 1px solid var(--primary);
            border-radius: 6px;
            background: var(--primary);
            color: #ffffff;
            font-size: 14px; font-weight: 600; line-height: 38px;
            text-align: center; cursor: pointer;
            transition: background-color .18s ease, border-color .18s ease,
                        box-shadow .18s ease;
        }
        .btn:hover {
            background: var(--primary-dark);
            border-color: var(--primary-dark);
            color: #ffffff;
            box-shadow: 0 4px 14px rgba(22, 58, 112, .24);
        }
        /* 次要按钮：白底描边 */
        .btn-default {
            background: #ffffff;
            border-color: var(--border);
            color: var(--text-body);
        }
        .btn-default:hover {
            background: #f7f9fb;
            border-color: #b9c2cf;
            color: var(--primary);
            box-shadow: none;
        }

        /* 快捷操作按钮组 */
        .quick-actions {
            display: flex; flex-wrap: wrap; gap: 12px;
        }

        /* ===== 页脚 ===== */
        .footer {
            padding: 30px 24px 40px;
            border-top: 1px solid var(--border-light);
            background: #ffffff;
            text-align: center;
            font-size: 13px; line-height: 1.9;
            color: var(--text-muted);
        }

        /* ===== 小屏适配 ===== */
        @media (max-width: 900px) {
            .site-nav { height: auto; }
            .site-nav-inner {
                height: auto; padding: 10px 16px;
                flex-wrap: wrap; gap: 8px;
            }
            .site-nav-menu {
                order: 3; width: 100%;
                justify-content: flex-start; gap: 0;
            }
            .site-nav-menu a { padding: 8px 11px; font-size: 14px; }
            body { padding-top: 108px; }
            .banner { padding: 48px 20px 54px; }
            .banner-title { font-size: 24px; letter-spacing: 1px; }
            .main { padding: 40px 16px 32px; }
            .panel { padding: 24px; }
            .stat-card { flex: 1 1 100%; }
        }
    </style>
</head>
<body>

<%-- ==================== 顶部固定导航栏 ==================== --%>
<header class="site-nav">
    <div class="site-nav-inner">
        <a class="site-logo" href="${pageContext.request.contextPath}/index/welcome">
            办公用品采购与领用管理系统
        </a>
        <nav class="site-nav-menu">
            <a href="${pageContext.request.contextPath}/index/welcome" class="active">首页</a>
            <c:if test="${sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/purchase/list">采购管理</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/stock/list">库存管理</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/apply/list">领用管理</a>
            <c:if test="${sessionScope.loginUser.roleCode eq 'DEPT'
                        or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/audit/list">审批管理</a>
            </c:if>
            <a class="nav-logout" href="${pageContext.request.contextPath}/logout">退出登录</a>
        </nav>
    </div>
</header>

<%-- ==================== Banner ==================== --%>
<section class="banner">
    <div class="banner-inner">
        <h1 class="banner-title">办公用品采购与领用管理系统</h1>
        <p class="banner-sub">
            企业办公用品采购与领用管理平台，采购、库存、领用、审批全流程线上管理。
        </p>
    </div>
</section>

<%-- ==================== 主体内容 ==================== --%>
<main class="main">

    <%-- ---------- 1. 数据统计卡片 ---------- --%>
    <div class="section-head">
        <h2 class="section-title">数据概览</h2>
        <p class="section-desc">
            当前登录：${sessionScope.loginUser.realName}
            （${sessionScope.loginUser.roleName} · ${sessionScope.loginUser.deptName}）
        </p>
    </div>

    <div class="stat-row">
        <div class="stat-card ${pendingCount > 0 ? 'warn' : ''}">
            <div class="stat-label">待审批领用申请</div>
            <div class="stat-value">${pendingCount}</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">待入库采购单</div>
            <div class="stat-value">${pendingInbound}</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">库存物品种类</div>
            <div class="stat-value">${stockKinds}</div>
        </div>
        <div class="stat-card ${warningCount > 0 ? 'danger' : 'success'}">
            <div class="stat-label">库存预警数量</div>
            <div class="stat-value">${warningCount}</div>
        </div>
    </div>

    <%-- ---------- 2. 系统功能说明表格 ---------- --%>
    <div class="panel">
        <h3 class="panel-title">系统功能说明</h3>
        <table class="data-table">
            <thead>
            <tr>
                <th style="width:160px">功能模块</th>
                <th>功能说明</th>
            </tr>
            </thead>
            <tbody>
            <tr>
                <td>采购管理</td>
                <td>新增采购单、查看采购记录；采购单入库后自动增加库存</td>
            </tr>
            <tr>
                <td>库存管理</td>
                <td>物品入库登记、库存信息查询展示，低于安全库存自动标红预警</td>
            </tr>
            <tr>
                <td>领用管理</td>
                <td>员工提交物品领用申请、查看申请记录与审批进度</td>
            </tr>
            <tr>
                <td>审批管理</td>
                <td>管理人员对领用申请执行同意或驳回；同意时自动扣减库存</td>
            </tr>
            </tbody>
        </table>
        <p class="tips">
            提示：不同角色仅显示其权限范围内的模块菜单，无权限访问将被权限过滤器拦截。
        </p>
    </div>

    <%-- ---------- 3. 快捷操作按钮组（放在页面最底部） ---------- --%>
    <div class="panel">
        <h3 class="panel-title">快捷操作</h3>
        <div class="quick-actions">
            <a class="btn" href="${pageContext.request.contextPath}/apply/toAdd">提交领用申请</a>
            <a class="btn btn-default" href="${pageContext.request.contextPath}/apply/list">领用申请记录</a>
            <c:if test="${sessionScope.loginUser.roleCode eq 'ADMIN' or sessionScope.loginUser.roleCode eq 'PURCH'}">
                <a class="btn btn-default" href="${pageContext.request.contextPath}/purchase/toAdd">新增采购单</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'ADMIN' or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'STOCK'}">
                <a class="btn btn-default" href="${pageContext.request.contextPath}/purchase/list">采购记录</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'ADMIN' or sessionScope.loginUser.roleCode eq 'STOCK'}">
                <a class="btn btn-default" href="${pageContext.request.contextPath}/stock/toInbound">物品入库</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'ADMIN' or sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'PURCH'}">
                <a class="btn btn-default" href="${pageContext.request.contextPath}/stock/list">库存信息查询</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'ADMIN' or sessionScope.loginUser.roleCode eq 'DEPT'
                        or sessionScope.loginUser.roleCode eq 'PURCH'}">
                <a class="btn btn-default" href="${pageContext.request.contextPath}/audit/list">领用申请审批</a>
            </c:if>
        </div>
    </div>
</main>

<%-- ==================== 页脚 ==================== --%>
<footer class="footer">
    办公用品采购与领用管理系统 · 采购 / 库存 / 领用 / 审批 一体化管理
</footer>

</body>
</html>
