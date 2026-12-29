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
    <title>订单确认</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">订单确认</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>商品信息</th>
                        <th>单价（元）</th>
                        <th>数量</th>
                        <th>小计</th>
                    </tr>
                    <c:forEach items="${cartlist}" var="cart">
                        <tr>
                            <td class="cart-goods">
                                <img class="thumb" src="static/images/${cart.gpicture}" alt="${cart.gname}">
                                <a href="index/goodsDetail?id=${cart.gid}">${cart.gname}</a>
                            </td>
                            <td>${cart.grprice}</td>
                            <td>${cart.shoppingnum}</td>
                            <td>${cart.smallsum}</td>
                        </tr>
                    </c:forEach>
                </table>
            </div>
            <form action="cart/orderSubmit" method="post">
                <input type="hidden" name="amount" value="${total}">
                <div class="order-total">购物金额总计（不含运费）：￥${total}元</div>
                <div class="cart-actions">
                    <a class="btn btn-default" href="cart/selectCart">返回购物车</a>
                    <button type="submit" class="btn btn-primary">提交订单</button>
                </div>
            </form>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
