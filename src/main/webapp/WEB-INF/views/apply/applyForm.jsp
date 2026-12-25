<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
    提交领用申请
    由 ApplyServlet.toAdd() 转发：/apply/toAdd -> /apply/applyForm.jsp
    本页完全自包含（内嵌 CSS），页面结构与全站统一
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
    <title>提交领用申请 - 办公用品采购与领用管理系统</title>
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
            margin: 0; max-width: 720px;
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

        .alert {
            margin-bottom: 24px; padding: 14px 18px;
            border-radius: 6px;
            font-size: 14px; line-height: 1.8;
        }
        .alert-info {
            background: var(--primary-light);
            border: 1px solid #d8e4f4;
            color: var(--primary);
        }

        /* ===== 表单 ===== */
        .form-table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 14px; }
        .form-table th {
            width: 150px; padding: 14px 16px;
            background: #fafbfc; color: var(--text-main);
            text-align: right; font-size: 14px; font-weight: 700;
            vertical-align: top;
            border-bottom: 1px solid var(--border-light);
        }
        .form-table td {
            padding: 14px 16px;
            border-bottom: 1px solid var(--border-light);
        }
        .form-table tr:last-child th,
        .form-table tr:last-child td { border-bottom: none; }

        /* 输入框：与登录页统一，圆角 6px，hover 变色，focus 深蓝 + 外发光 */
        .form-table input[type=text],
        .form-table input[type=number],
        .form-table select,
        .form-table textarea {
            width: 340px; max-width: 100%;
            padding: 10px 14px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 14px; font-family: inherit;
            color: var(--text-body);
            background: #ffffff;
            outline: none;
            transition: border-color .18s ease, box-shadow .18s ease, background-color .18s ease;
        }
        .form-table textarea { height: 88px; resize: vertical; line-height: 1.7; }
        .form-table input:hover,
        .form-table select:hover,
        .form-table textarea:hover { border-color: #b9c2cf; }
        .form-table input:focus,
        .form-table select:focus,
        .form-table textarea:focus {
            border-color: var(--primary);
            background: #fdfefe;
            box-shadow: 0 0 0 3px rgba(22, 58, 112, .10);
        }
        .form-table input::placeholder,
        .form-table textarea::placeholder { color: #a8b0bd; }

        /* ===== 明细表 ===== */
        .item-table {
            width: 100%; border-collapse: separate; border-spacing: 0;
            font-size: 14px;
            border: 1px solid var(--border-light);
            border-radius: 8px; overflow: hidden;
            background: #ffffff;
        }
        .item-table th, .item-table td {
            padding: 11px 12px; text-align: left;
            border-bottom: 1px solid var(--border-light);
        }
        .item-table th {
            background: var(--primary-light); color: var(--text-main);
            font-size: 14px; font-weight: 700;
            border-bottom: 1px solid #dde6f2;
        }
        .item-table tbody tr:nth-child(even) td { background: #fafbfd; }
        .item-table tbody tr:hover td { background: var(--primary-light); }
        .item-table tbody tr:last-child td { border-bottom: none; }
        .item-table input[type=number],
        .item-table input[type=text],
        .item-table select {
            width: 100%; padding: 8px 10px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font-size: 14px; font-family: inherit;
            color: var(--text-body); outline: none;
            transition: border-color .18s ease, box-shadow .18s ease;
        }
        .item-table input:hover,
        .item-table select:hover { border-color: #b9c2cf; }
        .item-table input:focus,
        .item-table select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(22, 58, 112, .10);
        }

        .total-line {
            margin-top: 16px;
            font-size: 14px; color: var(--text-muted); line-height: 1.9;
        }
        .total-line b { color: var(--primary); font-size: 16px; }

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

        .form-footer {
            padding: 26px 0 0 166px;
            display: flex; flex-wrap: wrap; gap: 12px;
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
            .form-table th { width: 110px; }
            .form-footer { padding-left: 0; }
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
                <a href="${pageContext.request.contextPath}/stock/list">库存管理</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/apply/list" class="active">领用管理</a>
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
        <h1 class="banner-title">提交领用申请</h1>
        <p class="banner-sub">
            填写申请事由并添加领用物品明细，提交后由管理人员审批。
        </p>
    </div>
</section>

<%-- ==================== 主体内容 ==================== --%>
<main class="main">
    <div class="panel">
        <h3 class="panel-title">领用申请信息</h3>

        <div class="alert alert-info">
            提交后将进入<b>待审批</b>状态；管理人员在【审批管理】中同意后系统自动扣减库存，驳回则库存不变。
        </div>

        <form action="${pageContext.request.contextPath}/apply/submit" method="post"
              onsubmit="return validateForm();">
            <table class="form-table">
                <tr>
                    <th>申请事由</th>
                    <td><textarea name="reason" placeholder="请简要说明领用用途"></textarea></td>
                </tr>
                <tr>
                    <th>备注</th>
                    <td><textarea name="remark" placeholder="其他需要说明的信息"></textarea></td>
                </tr>
            </table>

            <h3 class="panel-title" style="margin-top:28px">领用明细</h3>
            <table class="item-table" id="itemTable">
                <thead>
                <tr>
                    <th style="width:46%">物品</th>
                    <th style="width:14%">单价(元)</th>
                    <th style="width:14%">申请数量</th>
                    <th style="width:16%">小计(元)</th>
                    <th style="width:10%">操作</th>
                </tr>
                </thead>
                <tbody id="itemBody"></tbody>
            </table>

            <div style="margin-top:14px">
                <button type="button" class="btn btn-default" onclick="addRow()">+ 添加明细行</button>
            </div>

            <div class="total-line">
                合计金额：<b id="totalAmount">0.00</b> 元
            </div>

            <div class="form-footer">
                <button class="btn" type="submit">提交申请</button>
                <a class="btn btn-default" href="${pageContext.request.contextPath}/apply/list">返回列表</a>
            </div>
        </form>
    </div>
</main>

<footer class="footer">
    办公用品采购与领用管理系统 · 采购 / 库存 / 领用 / 审批 一体化管理
</footer>

<script>
    var goodsData = [
        <c:forEach items="${goodsList}" var="g" varStatus="st">
        {
            id: ${g.id},
            name: '${g.goodsName}',
            price: ${empty g.price ? 0 : g.price},
            unit: '${g.unit}',
            stock: ${empty g.stockNum ? 0 : g.stockNum}
        }${st.last ? '' : ','}
        </c:forEach>
    ];

    function addRow() {
        var tbody = document.getElementById('itemBody');
        var tr = document.createElement('tr');
        var options = '<option value="">请选择物品</option>';
        for (var i = 0; i < goodsData.length; i++) {
            var g = goodsData[i];
            options += '<option value="' + g.id + '">'
                    + g.name + '（' + g.unit + '，库存 ' + g.stock + '）</option>';
        }
        tr.innerHTML = '<td><select name="goodsId" onchange="onGoodsChange(this)">' + options + '</select></td>'
                + '<td><span class="rowPrice">0.00</span></td>'
                + '<td><input type="number" name="num" value="1" min="1" oninput="calcRow(this)"></td>'
                + '<td><span class="rowAmount">0.00</span></td>'
                + '<td><a href="javascript:void(0)" style="color:#cf1322" onclick="removeRow(this)">删除</a></td>';
        tbody.appendChild(tr);
    }

    function onGoodsChange(select) {
        var goodsId = parseInt(select.value, 10);
        var tr = select.closest('tr');
        for (var i = 0; i < goodsData.length; i++) {
            if (goodsData[i].id === goodsId) {
                tr.querySelector('.rowPrice').innerText = goodsData[i].price.toFixed(2);
                break;
            }
        }
        calcRow(select);
    }

    function calcRow(element) {
        var tr = element.closest('tr');
        var price = parseFloat(tr.querySelector('.rowPrice').innerText) || 0;
        var num = parseInt(tr.querySelector('input[name=num]').value, 10) || 0;
        tr.querySelector('.rowAmount').innerText = (price * num).toFixed(2);
        calcTotal();
    }

    function calcTotal() {
        var rows = document.querySelectorAll('#itemBody tr');
        var total = 0;
        for (var i = 0; i < rows.length; i++) {
            total += parseFloat(rows[i].querySelector('.rowAmount').innerText) || 0;
        }
        document.getElementById('totalAmount').innerText = total.toFixed(2);
    }

    function removeRow(link) {
        var tr = link.closest('tr');
        tr.parentNode.removeChild(tr);
        calcTotal();
    }

    function validateForm() {
        var rows = document.querySelectorAll('#itemBody tr');
        if (rows.length === 0) {
            alert('请至少添加一条领用明细');
            return false;
        }
        for (var i = 0; i < rows.length; i++) {
            var goodsId = rows[i].querySelector('select[name=goodsId]').value;
            var num = parseInt(rows[i].querySelector('input[name=num]').value, 10);
            if (!goodsId) {
                alert('第 ' + (i + 1) + ' 行请选择物品');
                return false;
            }
            if (isNaN(num) || num <= 0) {
                alert('第 ' + (i + 1) + ' 行申请数量必须大于 0');
                return false;
            }
        }
        return true;
    }

    window.onload = function () {
        addRow();
    };
</script>
</body>
</html>
