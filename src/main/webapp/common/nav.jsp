<%--
    公共顶部导航片段（只输出 <header>，必须被包含在 <body> 内部）
    ============================================================
    【重要】本片段严禁放在 <!DOCTYPE html> 之前 include。
    否则会先输出 <header> HTML，导致 DOCTYPE 不在文档首行，
    浏览器进入怪异模式（quirks mode），页面排版会全部错乱。

    正确用法：
        <body>
            <%@ include file="/common/nav.jsp" %>
            ... 页面内容 ...
        </body>

    跳转约定：所有菜单指向 Servlet 路径，禁止写 xxx.jsp。
    写成 /purchase/purchaseList.jsp 会被 PurchaseServlet 的 /purchase/*
    接管，BaseServlet 把 pathInfo 当方法名反射查找，报
    "请求的方法不存在：purchaseList.jsp"。

    依赖变量（可选）：activeMenu，用于高亮当前菜单
    --%>
<header class="site-nav">
    <div class="site-nav-inner">
        <%-- 左侧系统名称：指向首页 Servlet --%>
        <a class="site-logo" href="${pageContext.request.contextPath}/index/welcome">
            办公用品采购与领用管理系统
        </a>

        <%-- 右侧横向菜单：全部指向 Servlet，由 Servlet 转发视图 --%>
        <nav class="site-nav-menu">
            <a href="${pageContext.request.contextPath}/index/welcome"
               class="${activeMenu eq 'home' ? 'active' : ''}">首页</a>

            <c:if test="${sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/purchase/list"
                   class="${activeMenu eq 'purchase' ? 'active' : ''}">采购管理</a>
            </c:if>

            <c:if test="${sessionScope.loginUser.roleCode eq 'STOCK'
                        or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/stock/list"
                   class="${activeMenu eq 'stock' ? 'active' : ''}">库存管理</a>
            </c:if>

            <a href="${pageContext.request.contextPath}/apply/list"
               class="${activeMenu eq 'apply' ? 'active' : ''}">领用管理</a>

            <c:if test="${sessionScope.loginUser.roleCode eq 'DEPT'
                        or sessionScope.loginUser.roleCode eq 'PURCH'
                        or sessionScope.loginUser.roleCode eq 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/audit/list"
                   class="${activeMenu eq 'audit' ? 'active' : ''}">审批管理</a>
            </c:if>

            <%-- 退出登录：LogoutServlet 跳回 login.jsp?msg=logout 并提示"您已安全退出系统" --%>
            <a class="nav-logout" href="${pageContext.request.contextPath}/logout">退出登录</a>
        </nav>
    </div>
</header>

