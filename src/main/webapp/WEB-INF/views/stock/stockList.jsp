<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    库存管理：库存信息查询展示
    由 StockServlet.list() / warning() 转发：
      /stock/list    -> /stock/stockList.jsp
      /stock/warning -> /stock/stockList.jsp
    本页完全自包含（内嵌 CSS）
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
    <title>${warningOnly ? '库存预警' : '库存管理'} - 办公用品采购与领用管理系统</title>
    <style>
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
            font-size: 15px; line-height: 1.8;
            color: var(--text-body);
            background: var(--bg);
            padding-top: var(--nav-h);
            -webkit-font-smoothing: antialiased;
        }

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
        .site-nav-menu a:hover { background: rgba(255,255,255,.13); color: #ffffff; }
        .site-nav-menu a::after {
            content: ""; position: absolute; left: 16px; right: 16px; bottom: 5px;
            height: 2px; background: transparent;
            transition: background-color .18s ease;
        }
        .site-nav-menu a:hover::after { background: rgba(255, 255, 255, .85); }
        .site-nav-menu a.active {
            background: #ffffff; color: var(--primary); font-weight: 600;
        }
        .site-nav-menu a.active::after { background: transparent; }
        .site-nav-menu a.nav-logout {
            margin-left: 10px; padding: 7px 15px;
            border: 1px solid rgba(255,255,255,.55); line-height: 1.4;
        }
        .site-nav-menu a.nav-logout:hover {
            background: rgba(255,255,255,.16); border-color: #ffffff;
        }
        .site-nav-menu a.nav-logout::after { display: none; }

        /* ===== Banner ===== */
        .banner {
            position: relative; overflow: hidden;
            background: linear-gradient(135deg, #163a70 0%, #24549b 55%, #2f68b8 100%);
            color: #ffffff;
            padding: 58px 24px 60px;
        }
        .banner::after {
            content: ""; position: absolute; right: -140px; top: -120px;
            width: 420px; height: 420px; border-radius: 50%;
            background: rgba(255,255,255,.06); pointer-events: none;
        }
        .banner-inner { position: relative; z-index: 1; max-width: 1200px; margin: 0 auto; }
        .banner-title {
            margin: 0 0 12px;
            font-size: 30px; font-weight: 700; letter-spacing: 1.5px;
            line-height: 1.35; color: #ffffff;
        }
        .banner-sub {
            margin: 0; max-width: 780px;
            font-size: 15px; line-height: 1.95;
            color: rgba(255,255,255,.87);
        }

        /* ===== 主体 ===== */
        .main { max-width: 1200px; margin: 0 auto; padding: 52px 24px 48px; }

        .panel {
            margin-bottom: 26px; padding: 32px;
            background: #ffffff;
            border: 1px solid var(--border-light);
            border-radius: 12px;
            box-shadow: 0 4px 24px rgba(22,58,112,.07), 0 1px 4px rgba(22,58,112,.04);
        }
        .panel-title {
            margin: 0 0 24px; padding-bottom: 14px;
            border-bottom: 1px solid var(--border-light);
            font-size: 19px; font-weight: 700;
            color: var(--text-main); line-height: 1.4;
        }

        /* ===== 查询栏 ===== */
        .search-bar {
            display: flex; flex-wrap: wrap; align-items: center;
            gap: 12px; margin-bottom: 24px; padding: 18px;
            background: #fafbfc;
            border: 1px solid var(--border-light);
            border-radius: 8px;
        }
        .search-bar input[type=text] {
            height: 40px; padding: 0 12px; width: 220px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 14px; font-family: inherit;
            color: var(--text-body); background: #ffffff;
            outline: none;
            transition: border-color .18s ease, box-shadow .18s ease;
        }
        .search-bar input:hover { border-color: #b9c2cf; }
        .search-bar input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(22, 58, 112, .10);
        }

        /* ===== 表格 ===== */
        .data-table {
            width: 100%; border-collapse: separate; border-spacing: 0;
            font-size: 14px;
            border: 1px solid var(--border-light);
            border-radius: 8px; overflow: hidden;
            background: #ffffff;
        }
        .data-table th, .data-table td {
            padding: 13px 14px; text-align: left;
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
        .data-table tbody tr:last-child td { border-bottom: none; }

        /* 库存预警行：整行浅红 */
        .data-table tbody tr.warning-row td,
        .data-table tbody tr.warning-row:nth-child(even) td {
            background: #fff2f0 !important;
            color: #cf1322;
        }
        .data-table tbody tr.warning-row:hover td {
            background: #ffe9e6 !important;
        }
        .warning-tag {
            display: inline-block; margin-left: 6px;
            padding: 1px 8px; border-radius: 4px;
            background: #cf1322; color: #ffffff;
            font-size: 12px; line-height: 18px;
        }

        .tips {
            margin: 16px 0 0; font-size: 13px; line-height: 1.9;
            color: var(--text-muted);
        }

        /* ===== 分页 ===== */
        .pagination {
            margin-top: 24px;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: flex-end; gap: 6px;
            font-size: 14px;
        }
        .pagination .total {
            margin-right: 12px; color: var(--text-muted); font-size: 13px;
        }
        .pagination a, .pagination span.page-num {
            display: inline-flex; align-items: center; justify-content: center;
            min-width: 34px; height: 34px; padding: 0 10px;
            border: 1px solid var(--border);
            border-radius: 6px;
            background: #ffffff; color: var(--text-body);
            font-size: 14px;
            transition: all .18s ease;
        }
        .pagination a:hover {
            color: var(--primary); border-color: var(--primary);
            background: var(--primary-light);
        }
        .pagination .current {
            background: var(--primary); border-color: var(--primary);
            color: #ffffff;
        }
        .pagination .disabled {
            color: #c0c4cc; background: #f7f9fb; cursor: not-allowed;
        }

        /* ===== 按钮 ===== */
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
        .btn-default {
            background: #ffffff;
            border-color: var(--border);
            color: var(--text-body);
        }
        .btn-default:hover {
            background: #f7f9fb; border-color: #b9c2cf;
            color: var(--primary); box-shadow: none;
        }

        /* ===== 页脚 ===== */
        .footer {
            padding: 30px 24px 40px;
            border-top: 1px solid var(--border-light);
            background: #ffffff; text-align: center;
            font-size: 13px; line-height: 1.9; color: var(--text-muted);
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
            .banner { padding: 40px 20px 42px; }
            .banner-title { font-size: 22px; }
            .main { padding: 32px 16px; }
            .panel { padding: 22px; }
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
            <a href="${pageContext.request.contextPath}/index/welcome">首页</a>
            <c:if test="${sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/purchase/list">采购管理</a>
            </c:if>
            <c:if test="${sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/stock/list" class="active">库存管理</a>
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
        <h1 class="banner-title">${warningOnly ? '库存预警' : '库存管理'}</h1>
        <p class="banner-sub">
            ${warningOnly
              ? '仅显示当前库存低于安全阈值的物品，请及时采购补货。'
              : '查看物品库存台账，库存低于安全阈值的物品会整行标红提示。'}
        </p>
    </div>
</section>

<%-- ==================== 主体内容 ==================== --%>
<main class="main">
    <div class="panel">
        <h3 class="panel-title">${warningOnly ? '库存预警（库存低于安全阈值）' : '库存信息查询'}</h3>

        <form class="search-bar"
              action="${pageContext.request.contextPath}${warningOnly ? '/stock/warning' : '/stock/list'}"
              method="post">
            <input type="text" name="keyword" value="${keyword}" placeholder="物品编号 / 物品名称">
            <button class="btn" type="submit">查询</button>
            <a class="btn btn-default"
               href="${pageContext.request.contextPath}${warningOnly ? '/stock/warning' : '/stock/list'}">重置</a>

            <c:if test="${sessionScope.loginUser.roleCode eq 'STOCK' or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a class="btn" href="${pageContext.request.contextPath}/stock/toInbound">物品入库</a>
            </c:if>

            <c:choose>
                <c:when test="${warningOnly}">
                    <a class="btn btn-default" href="${pageContext.request.contextPath}/stock/list">查看全部库存</a>
                </c:when>
                <c:otherwise>
                    <a class="btn btn-default" href="${pageContext.request.contextPath}/stock/warning">只看预警物品</a>
                </c:otherwise>
            </c:choose>
        </form>

        <table class="data-table">
            <thead>
            <tr>
                <th style="width:50px">ID</th>
                <th style="width:100px">物品编号</th>
                <th>物品名称</th>
                <th style="width:110px">分类</th>
                <th style="width:100px">当前库存</th>
                <th style="width:90px">安全库存</th>
                <th style="width:70px">单位</th>
                <th style="width:120px">库存金额(元)</th>
                <th style="width:150px">最后更新时间</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${page.list}" var="s">
                <tr class="${s.warning ? 'warning-row' : ''}">
                    <td>${s.id}</td>
                    <td>${s.goodsNo}</td>
                    <td>${s.goodsName}</td>
                    <td>${s.typeName}</td>
                    <td>
                        <b>${s.stockNum}</b>
                        <c:if test="${s.warning}">
                            <span class="warning-tag">预警</span>
                        </c:if>
                    </td>
                    <td>${s.safeStock}</td>
                    <td>${s.unit}</td>
                    <td>
                        <c:if test="${not empty s.price and not empty s.stockNum}">
                            <fmt:formatNumber value="${s.price * s.stockNum}" pattern="0.00"/>
                        </c:if>
                    </td>
                    <td><fmt:formatDate value="${s.updateTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                </tr>
            </c:forEach>
            <c:if test="${empty page.list}">
                <tr><td colspan="9" style="text-align:center;color:#8c93a1">
                    <c:choose>
                        <c:when test="${warningOnly}">当前没有库存预警物品，库存状况良好</c:when>
                        <c:otherwise>暂无库存数据</c:otherwise>
                    </c:choose>
                </td></tr>
            </c:if>
            </tbody>
        </table>

        <p class="tips">
            提示：当前库存低于安全库存的物品会整行标红并显示「预警」标签，请及时采购补货。
        </p>

        <%@ include file="/common/page.jsp" %>
    </div>
</main>

<footer class="footer">
    办公用品采购与领用管理系统 · 采购 / 库存 / 领用 / 审批 一体化管理
</footer>

</body>
</html>
