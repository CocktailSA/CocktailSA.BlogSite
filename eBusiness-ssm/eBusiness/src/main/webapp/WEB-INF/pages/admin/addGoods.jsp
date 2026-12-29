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
    <title>新增商品</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">新增商品</h3>
        </div>
        <div class="panel-body">
            <form action="goods/add" method="post" enctype="multipart/form-data" class="form-box">
                <div class="form-group">
                    <label>商品名称</label>
                    <input type="text" class="form-control" name="gname" placeholder="商品名称" required>
                </div>
                <div class="form-group">
                    <label>商品原价</label>
                    <input type="number" step="0.01" min="0" class="form-control" name="goprice" placeholder="0.0" required>
                </div>
                <div class="form-group">
                    <label>商品折扣价</label>
                    <input type="number" step="0.01" min="0" class="form-control" name="grprice" placeholder="0.0" required>
                </div>
                <div class="form-group">
                    <label>商品库存</label>
                    <input type="number" min="0" class="form-control" name="gstore" placeholder="0" required>
                </div>
                <div class="form-group">
                    <label>商品图片</label>
                    <input type="file" class="form-control" name="pictureForm" accept="image/*">
                </div>
                <div class="form-group">
                    <label>商品类型</label>
                    <select class="form-control" name="goodstype_id">
                        <c:forEach items="${allTypes}" var="type">
                            <option value="${type.id}">${type.typename}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>是否广告</label>
                    <label class="radio-label"><input type="radio" name="isshow" value="1"> 是</label>
                    <label class="radio-label"><input type="radio" name="isshow" value="0" checked> 否</label>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">新增</button>
                    <button type="reset" class="btn btn-default">重置</button>
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>
