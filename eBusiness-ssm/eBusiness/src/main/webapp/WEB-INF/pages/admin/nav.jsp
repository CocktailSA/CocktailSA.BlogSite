<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="topbar admin-topbar">
    <div class="topbar-inner">
        <span class="brand">eBusiness 后台管理</span>
        <span class="toplinks">
            <a href="goods/select?currentPage=1">商品管理</a>
            <a href="goods/toAdd">新增商品</a>
            <a href="type/select?currentPage=1">类型管理</a>
            <a href="type/toAdd">新增类型</a>
            <a href="admin/selectOrder?currentPage=1">查询订单</a>
            <a href="admin/selectOrderByMonth">按月统计</a>
            <a href="admin/selectOrderByType">按类型统计</a>
            <a href="admin/logout">安全退出</a>
        </span>
        <span class="admin-user">管理员：${sessionScope.aname}</span>
    </div>
</div>
