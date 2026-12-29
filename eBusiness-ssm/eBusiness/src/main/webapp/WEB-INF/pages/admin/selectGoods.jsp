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
    <title>商品列表</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/app.js"></script>
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">商品列表</h3>
        </div>
        <div class="panel-body">
            <div class="table-responsive">
                <table class="table table-bordered table-hover text-center">
                    <tr>
                        <th>商品ID</th>
                        <th>商品名称</th>
                        <th>商品类型</th>
                        <th>修改</th>
                        <th>删除</th>
                        <th>详情</th>
                    </tr>
                    <c:forEach items="${allGoods}" var="goods">
                        <tr>
                            <td>${goods.id}</td>
                            <td>${goods.gname}</td>
                            <td>${goods.typename}</td>
                            <td><a href="goods/updateSelect?id=${goods.id}">修改</a></td>
                            <td><a href="javascript:void(0)" onclick="deleteGoods(${goods.id})">删除</a></td>
                            <td><a href="goods/detail?id=${goods.id}">详情</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty allGoods}">
                        <tr>
                            <td colspan="6">暂无商品</td>
                        </tr>
                    </c:if>
                </table>
            </div>
            <div class="pagination">
                <span>第 ${currentPage} 页</span>
                <span>共 ${totalPage} 页</span>
                <c:if test="${currentPage != 1}">
                    <a href="goods/select?currentPage=${currentPage - 1}">上一页</a>
                </c:if>
                <c:if test="${currentPage != totalPage}">
                    <a href="goods/select?currentPage=${currentPage + 1}">下一页</a>
                </c:if>
            </div>
        </div>
    </div>
</div>
</body>
</html>
