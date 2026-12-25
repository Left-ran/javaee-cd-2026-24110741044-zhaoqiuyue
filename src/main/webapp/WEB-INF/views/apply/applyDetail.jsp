<%@ include file="/common/taglib.jsp" %>
<%--
    领用管理：领用申请详情
    【改版】复用统一顶部导航（common/nav.jsp）
--%>
<c:set var="activeMenu" value="apply"/>
<%@ include file="/common/nav.jsp" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>领用申请详情 - 办公用品采购与领用管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="page-wrap">
    <div class="page-head">
        <h1>领用申请详情</h1>
        <p>查看申请单信息、审批记录与领用明细。</p>
    </div>

<div class="panel">
    <h3 class="panel-title">领用申请详情</h3>


    <table class="detail-table">
        <tr>
            <th>申请单号</th>
            <td><b>${apply.applyNo}</b></td>
            <th>申请人</th>
            <td>${apply.applyUserName}</td>
        </tr>
        <tr>
            <th>申请部门</th>
            <td>${apply.deptName}</td>
            <th>当前状态</th>
            <td>
                <c:choose>
                    <c:when test="${apply.status eq 0}"><span class="tag tag-wait">待审批</span></c:when>
                    <c:when test="${apply.status eq 1}"><span class="tag tag-ok">已通过</span></c:when>
                    <c:otherwise><span class="tag tag-reject">已驳回</span></c:otherwise>
                </c:choose>
            </td>
        </tr>
        <tr>
            <th>合计金额</th>
            <td colspan="3" style="color:#163a70">
                <fmt:formatNumber value="${apply.totalAmount}" pattern="0.00"/> 元
            </td>
        </tr>
        <tr>
            <th>申请事由</th>
            <td colspan="3">${empty apply.reason ? '-' : apply.reason}</td>
        </tr>
        <tr>
            <th>备注</th>
            <td colspan="3">${empty apply.remark ? '-' : apply.remark}</td>
        </tr>
        <tr>
            <th>申请时间</th>
            <td colspan="3"><fmt:formatDate value="${apply.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
        </tr>
    </table>

    <h4 class="section-title">审批记录</h4>
    <table class="detail-table">
        <tr>
            <th>审批人</th>
            <td>
                <c:choose>
                    <c:when test="${not empty apply.deptAuditId}">
                        ${apply.deptAuditName}
                        （<fmt:formatDate value="${apply.deptAuditTime}" pattern="yyyy-MM-dd HH:mm:ss"/>）
                    </c:when>
                    <c:otherwise><span style="color:#8c93a1">尚未审批</span></c:otherwise>
                </c:choose>
            </td>
        </tr>
        <tr>
            <th>审批意见</th>
            <td>
                <c:choose>
                    <c:when test="${not empty apply.deptRemark}">${apply.deptRemark}</c:when>
                    <c:otherwise><span style="color:#8c93a1">-</span></c:otherwise>
                </c:choose>
            </td>
        </tr>
    </table>

    <h4 class="section-title">领用明细</h4>
    <table class="data-table">
        <thead>
        <tr>
            <th style="width:60px">序号</th>
            <th>物品名称</th>
            <th style="width:110px">单价(元)</th>
            <th style="width:110px">申请数量</th>
            <th style="width:120px">小计(元)</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach items="${apply.itemList}" var="item" varStatus="st">
            <tr>
                <td>${st.index + 1}</td>
                <td>${item.goodsName}</td>
                <td><fmt:formatNumber value="${item.price}" pattern="0.00"/></td>
                <td>${item.num} ${item.unit}</td>
                <td><fmt:formatNumber value="${item.amount}" pattern="0.00"/></td>
            </tr>
        </c:forEach>
        <c:if test="${empty apply.itemList}">
            <tr><td colspan="5" style="text-align:center;color:#8c93a1">暂无领用明细</td></tr>
        </c:if>
        </tbody>
    </table>

    <div style="margin-top:20px">
        <a class="btn btn-default" href="${pageContext.request.contextPath}/apply/list">返回列表</a>
        <c:if test="${apply.status eq 0 and (sessionScope.loginUser.roleCode eq 'DEPT'
            <a class="btn" href="${pageContext.request.contextPath}/audit/detail?id=${apply.id}">前往审批</a>
        </c:if>
    </div>
</div>
</div><%-- /.page-wrap --%>
</body>
</html>
