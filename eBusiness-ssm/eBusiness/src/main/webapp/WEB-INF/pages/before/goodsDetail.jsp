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
    <title>${goods.gname}</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/app.js"></script>
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">商品详情</h3>
        </div>
        <div class="panel-body detail-box">
            <div class="detail-image">
                <img src="static/images/${goods.gpicture}" alt="${goods.gname}">
            </div>
            <div class="detail-info">
                <h2>${goods.gname}</h2>
                <p>商品分类：${goods.typename}</p>
                <p>商品原价：<span class="old-price">￥${goods.goprice}</span></p>
                <p>商品现价：<span class="price">￥${goods.grprice}</span></p>
                <p>库存：${goods.gstore}</p>
                <p>是否广告：${goods.isshow == 1 ? '是' : '否'}</p>
                <div class="goods-actions">
                    <button type="button" class="btn btn-default" onclick="focusGoods(${goods.id})">加入收藏</button>
                    <a class="btn btn-primary" href="cart/putCart?goodstable_id=${goods.id}&shoppingnum=1">加入购物车</a>
                </div>
            </div>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
