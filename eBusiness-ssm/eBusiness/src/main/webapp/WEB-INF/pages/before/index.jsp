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
    <title>eBusiness 首页</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/app.js"></script>
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="section-title">
        <c:choose>
            <c:when test="${not empty searchKey}">搜索“${searchKey}”的结果</c:when>
            <c:otherwise>最新商品</c:otherwise>
        </c:choose>
    </div>
    <div class="goods-grid">
        <c:forEach items="${lastedGoods}" var="goods">
            <div class="goods-card">
                <a href="index/goodsDetail?id=${goods.id}">
                    <img class="goods-image" src="static/images/${goods.gpicture}" alt="${goods.gname}">
                </a>
                <div class="goods-name">
                    <a href="index/goodsDetail?id=${goods.id}">${goods.gname}</a>
                </div>
                <div class="goods-price">
                    ￥${goods.grprice}
                    <span class="old-price">￥${goods.goprice}</span>
                </div>
                <div class="goods-actions">
                    <button type="button" class="btn btn-default btn-sm" onclick="focusGoods(${goods.id})">加入收藏</button>
                    <a class="btn btn-primary btn-sm" href="cart/putCart?goodstable_id=${goods.id}&shoppingnum=1">加入购物车</a>
                </div>
            </div>
        </c:forEach>
        <c:if test="${empty lastedGoods}">
            <p class="empty">暂无商品</p>
        </c:if>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
