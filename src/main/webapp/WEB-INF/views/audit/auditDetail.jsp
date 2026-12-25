<%@ include file="/common/taglib.jsp" %>
<%--
    审批管理：领用申请审批处理
    【改版】复用统一顶部导航（common/nav.jsp）
--%>
<c:set var="activeMenu" value="audit"/>
<%@ include file="/common/nav.jsp" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>审批处理 - 办公用品采购与领用管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="page-wrap">
    <div class="page-head">
        <h1>审批处理</h1>
        <p>选择「同意」系统将在事务中扣减库存（库存不足则整单不通过）；选择「驳回」仅更新状态。</p>
    </div>

<div class="panel">
    <h3 class="panel-title">领用申请审批处理</h3>


    <div class="alert alert-success">
        选择<b>同意</b>后，系统会在事务中扣减申请明细对应库存（库存不足则整单不通过）；选择<b>驳回</b>则仅更新状态，库存不变。
    </div>

    <table class="detail-table">
        <tr>
            <th>申请单号</th>
            <td><b>${apply.applyNo}</b></td>
            <th>申请人</th>
            <td>${apply.applyUserName}（${apply.deptName}）</td>
        </tr>
        <tr>
            <th>合计金额</th>
            <td style="color:#163a70">
                <fmt:formatNumber value="${apply.totalAmount}" pattern="0.00"/> 元
            </td>
            <th>当前状态</th>
            <td><span class="tag tag-wait">待审批</span></td>
        </tr>
        <tr>
            <th>申请事由</th>
            <td colspan="3">${empty apply.reason ? '-' : apply.reason}</td>
        </tr>
        <tr>
            <th>申请时间</th>
            <td colspan="3"><fmt:formatDate value="${apply.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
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

    <%-- 审批表单：同意 / 驳回 --%>
    <form action="${pageContext.request.contextPath}/audit/submit" method="post" style="margin-top:20px">
        <input type="hidden" name="applyId" value="${apply.id}">
        <table class="form-table">
            <tr>
                <th><span class="required">*</span>审批结果</th>
                <td>
                    <label style="margin-right:24px">
                        <input type="radio" name="auditResult" value="1" checked> 同意（扣减库存）
                    </label>
                    <label>
                        <input type="radio" name="auditResult" value="2"> 驳回（库存不变）
                    </label>
                </td>
            </tr>
            <tr>
                <th>审批意见</th>
                <td><textarea name="remark" placeholder="驳回时建议填写驳回原因"></textarea></td>
            </tr>
        </table>
        <div class="form-footer">
            <button class="btn" type="submit" onclick="return confirm('确认提交审批结果？');">提交审批</button>
            <a class="btn btn-default" href="${pageContext.request.contextPath}/audit/list">返回列表</a>
        </div>
    </form>
</div>
</div><%-- /.page-wrap --%>
</body>
</html>
