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
    <title>我的订单</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">订单列表</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>订单编号</th>
                        <th>订单金额</th>
                        <th>订单状态</th>
                        <th>下单时间</th>
                        <th>查看详情</th>
                    </tr>
                    <c:forEach items="${myOrder}" var="order">
                        <tr>
                            <td>${order.id}</td>
                            <td>${order.amount}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${order.status == 1}">已支付</c:when>
                                    <c:otherwise>
                                        未支付 <a href="cart/pay?id=${order.id}">去支付</a>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>${order.orderdate}</td>
                            <td><a href="cart/orderDetail?id=${order.id}">查看详情</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty myOrder}">
                        <tr>
                            <td colspan="5">暂无订单</td>
                        </tr>
                    </c:if>
                </table>
            </div>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
