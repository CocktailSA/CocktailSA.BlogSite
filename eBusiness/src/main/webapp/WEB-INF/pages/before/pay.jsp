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
    <title>订单提交成功</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">订单提交成功</h3>
        </div>
        <div class="panel-body">
            <div class="alert alert-success">您的订单编号为 ${order.id}。</div>
            <div class="cart-actions">
                <a class="btn btn-primary" href="cart/pay?id=${order.id}">去支付</a>
                <a class="btn btn-default" href="cart/myOrder">我的订单</a>
                <a class="btn btn-default" href="index?id=0">继续购物</a>
            </div>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
