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
    <title>商品详情</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">商品详情</h3>
        </div>
        <div class="panel-body">
            <table class="table table-bordered">
                <tr>
                    <th class="w180">ID</th>
                    <td>${goods.id}</td>
                </tr>
                <tr>
                    <th>商品名称</th>
                    <td>${goods.gname}</td>
                </tr>
                <tr>
                    <th>商品原价</th>
                    <td>${goods.goprice}</td>
                </tr>
                <tr>
                    <th>商品折扣价</th>
                    <td>${goods.grprice}</td>
                </tr>
                <tr>
                    <th>商品库存</th>
                    <td>${goods.gstore}</td>
                </tr>
                <tr>
                    <th>商品图片</th>
                    <td><img class="thumb" src="static/images/${goods.gpicture}" alt="${goods.gname}"></td>
                </tr>
                <tr>
                    <th>商品类型</th>
                    <td>${goods.typename}</td>
                </tr>
                <tr>
                    <th>是否广告</th>
                    <td>${goods.isshow == 1 ? '是' : '否'}</td>
                </tr>
            </table>
            <div class="form-actions">
                <a href="goods/select?currentPage=1" class="btn btn-default">返回列表</a>
                <a href="goods/updateSelect?id=${goods.id}" class="btn btn-primary">修改商品</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>
