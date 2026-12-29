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
    <title>订单详情</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">订单详情</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>商品编号</th>
                        <th>商品图片</th>
                        <th>商品名称</th>
                        <th>商品购买价</th>
                        <th>购买数量</th>
                    </tr>
                    <c:forEach items="${orderDetail}" var="detail">
                        <tr>
                            <td>${detail.id}</td>
                            <td><img class="thumb" src="static/images/${detail.gpicture}" alt="${detail.gname}"></td>
                            <td><a href="index/goodsDetail?id=${detail.id}">${detail.gname}</a></td>
                            <td>${detail.grprice}</td>
                            <td>${detail.shoppingnum}</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty orderDetail}">
                        <tr>
                            <td colspan="5">暂无订单详情</td>
                        </tr>
                    </c:if>
                </table>
            </div>
            <div class="cart-actions">
                <a class="btn btn-default" href="cart/myOrder">返回订单列表</a>
            </div>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
