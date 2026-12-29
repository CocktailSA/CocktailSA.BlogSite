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
    <title>购物车</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">购物车列表</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>商品信息</th>
                        <th>单价（元）</th>
                        <th>数量</th>
                        <th>小计</th>
                        <th>操作</th>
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
                            <td><a class="btn btn-danger btn-sm" href="cart/deleteCart?cid=${cart.cid}">删除</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty cartlist}">
                        <tr>
                            <td colspan="5">购物车为空</td>
                        </tr>
                    </c:if>
                </table>
            </div>
            <div class="order-total">购物金额总计（不含运费）：￥${total}元</div>
            <div class="cart-actions">
                <a class="btn btn-default" href="index?id=0">继续购物</a>
                <a class="btn btn-danger" href="cart/clearCart">清空购物车</a>
                <a class="btn btn-primary" href="cart/selectCart?act=toCount">去结算</a>
            </div>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
