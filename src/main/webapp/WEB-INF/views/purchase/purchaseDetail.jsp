<%@ include file="/common/taglib.jsp" %>
<%--
    采购管理：采购单详情
    【改版】复用统一顶部导航（common/nav.jsp）
--%>
<c:set var="activeMenu" value="purchase"/>
<%@ include file="/common/nav.jsp" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>采购单详情 - 办公用品采购与领用管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="page-wrap">
    <div class="page-head">
        <h1>采购单详情</h1>
        <p>查看采购单基本信息与采购明细，仓库管理员可对「待入库」的采购单执行入库。</p>
    </div>

<div class="panel">
    <h3 class="panel-title">采购单详情</h3>


    <table class="detail-table">
        <tr>
            <th>采购单号</th>
            <td><b>${order.orderNo}</b></td>
            <th>供应商</th>
            <td>${order.supplierName}</td>
        </tr>
        <tr>
            <th>制单人</th>
            <td>${order.applyUserName}</td>
            <th>采购总金额</th>
            <td style="color:#163a70">
                <fmt:formatNumber value="${order.totalAmount}" pattern="0.00"/> 元
            </td>
        </tr>
        <tr>
            <th>当前状态</th>
            <td>
                <c:choose>
                    <c:when test="${order.status eq 0}"><span class="tag tag-wait">待入库</span></c:when>
                    <c:otherwise><span class="tag tag-ok">已入库</span></c:otherwise>
                </c:choose>
            </td>
            <th>创建时间</th>
            <td><fmt:formatDate value="${order.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
        </tr>
        <tr>
            <th>入库时间</th>
            <td colspan="3">
                <c:choose>
                    <c:when test="${not empty order.inTime}">
                        <fmt:formatDate value="${order.inTime}" pattern="yyyy-MM-dd HH:mm:ss"/>
                    </c:when>
                    <c:otherwise><span style="color:#8c93a1">未入库</span></c:otherwise>
                </c:choose>
            </td>
        </tr>
        <tr>
            <th>备注</th>
            <td colspan="3">${empty order.remark ? '-' : order.remark}</td>
        </tr>
    </table>

    <h4 class="section-title">采购明细</h4>
    <table class="data-table">
        <thead>
        <tr>
            <th style="width:60px">序号</th>
            <th>物品名称</th>
            <th style="width:110px">采购单价(元)</th>
            <th style="width:90px">数量</th>
            <th style="width:110px">小计(元)</th>
            <th style="width:70px">单位</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach items="${order.itemList}" var="item" varStatus="st">
            <tr>
                <td>${st.index + 1}</td>
                <td>${item.goodsName}</td>
                <td><fmt:formatNumber value="${item.price}" pattern="0.00"/></td>
                <td>${item.num}</td>
                <td><fmt:formatNumber value="${item.amount}" pattern="0.00"/></td>
                <td>${item.unit}</td>
            </tr>
        </c:forEach>
        <c:if test="${empty order.itemList}">
            <tr><td colspan="6" style="text-align:center;color:#8c93a1">暂无采购明细</td></tr>
        </c:if>
        </tbody>
    </table>
    <div style="margin-top:20px">
        <a class="btn btn-default" href="${pageContext.request.contextPath}/purchase/list">返回列表</a>
        <c:if test="${order.status eq 0 and (sessionScope.loginUser.roleCode eq 'STOCK'
                    or sessionScope.loginUser.roleCode eq 'ADMIN')}">
            <a class="btn"
               href="${pageContext.request.contextPath}/purchase/inbound?id=${order.id}"
               onclick="return confirm('确认到货并执行入库？');">执行入库</a>
        </c:if>
    </div>
</div>
</div><%-- /.page-wrap --%>
</body>
</html>
