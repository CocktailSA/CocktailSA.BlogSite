<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="topbar">
    <div class="topbar-inner">
        <a class="brand" href="index?id=0">eBusiness</a>
        <span class="toplinks">
            <c:choose>
                <c:when test="${not empty sessionScope.buser}">
                    <span class="welcome">欢迎光临，${sessionScope.buser.bemail}</span>
                    <a href="cart/userInfo">个人信息</a>
                    <a href="cart/selectCart">我的购物车</a>
                    <a href="cart/myFocus">我的收藏</a>
                    <a href="cart/myOrder">我的订单</a>
                    <a href="user/logout">退出</a>
                </c:when>
                <c:otherwise>
                    <span class="welcome">欢迎光临eBusiness</span>
                    <a href="user/toLogin">登录</a>
                    <a href="user/toRegister">注册</a>
                    <a href="admin/toLogin">后台</a>
                </c:otherwise>
            </c:choose>
        </span>
    </div>
</div>
<div class="banner">
    <div class="banner-inner">
        <div class="banner-text">
            <h1>ROSE</h1>
            <p>精选好物 · 品质生活</p>
        </div>
        <div class="banner-ads">
            <c:forEach items="${adviseGoods}" var="ad" varStatus="status">
                <c:if test="${status.index < 2}">
                    <a class="banner-ad" href="index/goodsDetail?id=${ad.id}">
                        <img src="static/images/${ad.gpicture}" alt="${ad.gname}">
                        <span>${ad.gname}</span>
                    </a>
                </c:if>
            </c:forEach>
        </div>
    </div>
</div>
<div class="category-bar">
    <div class="category-inner">
        <a href="index?id=0">全部</a>
        <c:forEach items="${allTypes}" var="type">
            <a href="index?id=${type.id}">${type.typename}</a>
        </c:forEach>
        <form class="search-form" action="index/search" method="post">
            <input type="text" name="mykey" placeholder="请输入关键词">
            <button type="submit">搜索</button>
        </form>
    </div>
</div>
