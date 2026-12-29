<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html>
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <title>查询订单</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">订单信息</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>ID</th>
                        <th>用户邮箱</th>
                        <th>订单金额</th>
                        <th>订单状态</th>
                        <th>下单日期</th>
                    </tr>
                    <c:forEach items="${allOrders}" var="order">
                        <tr>
                            <td>${order.id}</td>
                            <td>${order.bemail}</td>
                            <td>${order.amount}</td>
                            <td>${order.status == 1 ? '已支付' : '未支付'}</td>
                            <td>${order.orderdate}</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty allOrders}">
                        <tr>
                            <td colspan="5">暂无订单</td>
                        </tr>
                    </c:if>
                </table>
            </div>
            <div class="pagination">
                <span>第 ${currentPage} 页</span>
                <span>共 ${totalPage} 页</span>
                <c:if test="${currentPage != 1}">
                    <a href="admin/selectOrder?currentPage=${currentPage - 1}">上一页</a>
                </c:if>
                <c:if test="${currentPage != totalPage}">
                    <a href="admin/selectOrder?currentPage=${currentPage + 1}">下一页</a>
                </c:if>
            </div>
        </div>
    </div>
</div>
</body>
</html>
