<%@ include file="/common/taglib.jsp" %>
<%--
    采购管理：新增采购单（可动态增删采购明细行）
    【改版】复用统一顶部导航（common/nav.jsp）
--%>
<c:set var="activeMenu" value="purchase"/>
<%@ include file="/common/nav.jsp" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>新增采购单 - 办公用品采购与领用管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<div class="page-wrap">
    <div class="page-head">
        <h1>新增采购单</h1>
        <p>选择供应商并添加采购明细，提交后采购单进入「待入库」状态，等待仓库执行入库。</p>
    </div>

<div class="panel">
    <h3 class="panel-title">新建采购单</h3>

            <tr>
                <th><span class="required">*</span>供应商</th>
                <td>
                    <select name="supplierId" required>
                        <option value="">请选择供应商</option>
                        <c:forEach items="${supplierList}" var="s">
                            <option value="${s.id}">${s.supplierName}</option>
                        </c:forEach>
                    </select>
                </td>
            </tr>
            <tr>
                <th>备注</th>
                <td><textarea name="remark" placeholder="如到货要求、采购用途等"></textarea></td>
            </tr>
        </table>

        <h4 class="section-title">采购明细</h4>
        <table class="item-table" id="itemTable">
            <thead>
            <tr>
                <th style="width:46%">物品</th>
                <th style="width:16%">采购单价(元)</th>
                <th style="width:14%">数量</th>
                <th style="width:16%">小计(元)</th>
                <th style="width:8%">操作</th>
            </tr>
            </thead>
            <tbody id="itemBody">
            <%-- 默认一行明细，由 JS 动态添加 --%>
            </tbody>
        </table>
        <div style="margin-top:10px">
            <button type="button" class="btn btn-default" onclick="addRow()">+ 添加明细行</button>
            <span style="margin-left:16px;color:#8c93a1;font-size:14px">
                采购总金额：<b id="totalAmount" style="color:#163a70">0.00</b> 元
            </span>
        </div>

        <div class="form-footer" style="padding-left:0;margin-top:20px">
            <button class="btn" type="submit">提交采购单</button>
            <a class="btn btn-default" href="${pageContext.request.contextPath}/purchase/list">返回列表</a>
        </div>
    </form>
</div>

<script>
    // 物品基础数据（从后端带入，id/名称/单价）
    var goodsData = [
        <c:forEach items="${goodsList}" var="g" varStatus="st">
        {id: ${g.id}, name: '${g.goodsName}', price: ${g.price}, unit: '${g.unit}'}${st.last ? '' : ','}
        </c:forEach>
    ];

    /** 新增一行采购明细 */
    function addRow() {
        var tbody = document.getElementById('itemBody');
        var tr = document.createElement('tr');

        // 物品下拉
        var options = '<option value="">请选择物品</option>';
        for (var i = 0; i < goodsData.length; i++) {
            options += '<option value="' + goodsData[i].id + '">'
                    + goodsData[i].name + '（' + goodsData[i].unit + '）</option>';
        }

        tr.innerHTML = '<td><select name="goodsId" onchange="onGoodsChange(this)">' + options + '</select></td>'
                + '<td><input type="text" name="price" value="0.00" oninput="calcRow(this)"></td>'
                + '<td><input type="number" name="num" value="1" min="1" oninput="calcRow(this)"></td>'
                + '<td><span class="rowAmount">0.00</span></td>'
                + '<td><a href="javascript:void(0)" style="color:#cf1322" onclick="removeRow(this)">删除</a></td>';
        tbody.appendChild(tr);
    }

    /** 选择物品后自动带出单价 */
    function onGoodsChange(select) {
        var goodsId = parseInt(select.value, 10);
        var tr = select.closest('tr');
        var priceInput = tr.querySelector('input[name=price]');
        for (var i = 0; i < goodsData.length; i++) {
            if (goodsData[i].id === goodsId) {
                priceInput.value = goodsData[i].price;
                break;
            }
        }
        calcRow(select);
    }

    /** 计算小计与总金额 */
    function calcRow(element) {
        var tr = element.closest('tr');
        var price = parseFloat(tr.querySelector('input[name=price]').value) || 0;
        var num = parseInt(tr.querySelector('input[name=num]').value, 10) || 0;
        var amount = price * num;
        tr.querySelector('.rowAmount').innerText = amount.toFixed(2);
        calcTotal();
    }

    /** 汇总总金额 */
    function calcTotal() {
        var rows = document.querySelectorAll('#itemBody tr');
        var total = 0;
        for (var i = 0; i < rows.length; i++) {
            var price = parseFloat(rows[i].querySelector('input[name=price]').value) || 0;
            var num = parseInt(rows[i].querySelector('input[name=num]').value, 10) || 0;
            total += price * num;
        }
        document.getElementById('totalAmount').innerText = total.toFixed(2);
    }

    /** 删除明细行 */
    function removeRow(link) {
        var tr = link.closest('tr');
        tr.parentNode.removeChild(tr);
        calcTotal();
    }

    // 页面加载时默认添加一行
    window.onload = function () {
        addRow();
    };
</script>
</div><%-- /.page-wrap --%>
</body>
</html>
