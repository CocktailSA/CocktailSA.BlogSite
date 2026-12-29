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
    <title>我的收藏</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">收藏列表</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>商品图片</th>
                        <th>商品名称</th>
                        <th>原价</th>
                        <th>现价</th>
                        <th>操作</th>
                    </tr>
                    <c:forEach items="${myFocus}" var="focus">
                        <tr>
                            <td><img class="thumb" src="static/images/${focus.gpicture}" alt="${focus.gname}"></td>
                            <td><a href="index/goodsDetail?id=${focus.id}">${focus.gname}</a></td>
                            <td>${focus.goprice}</td>
                            <td>${focus.grprice}</td>
                            <td><a class="btn btn-primary btn-sm" href="cart/putCart?goodstable_id=${focus.id}&shoppingnum=1">加入购物车</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty myFocus}">
                        <tr>
                            <td colspan="5">暂无收藏</td>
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
