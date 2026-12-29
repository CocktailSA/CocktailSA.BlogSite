<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html>
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <title>新增类型</title>
    <link rel="stylesheet" href="static/css/app.css">
</head>
<body>
<jsp:include page="nav.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">新增商品类型</h3>
        </div>
        <div class="panel-body">
            <form action="type/add" method="post" class="form-box">
                <div class="form-group">
                    <label>类型名称</label>
                    <input type="text" class="form-control" name="typename" placeholder="类型名称" required>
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
