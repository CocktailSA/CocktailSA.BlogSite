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
    <title>个人信息</title>
    <link rel="stylesheet" href="static/css/app.css">
    <script src="static/js/app.js"></script>
</head>
<body>
<jsp:include page="header.jsp"/>
<div class="container">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">个人信息</h3>
        </div>
        <div class="panel-body">
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-danger">${errorMessage}</div>
            </c:if>
            <form action="cart/updatePWD" method="post" onsubmit="return checkPwd()" class="form-box">
                <div class="form-group">
                    <label>邮箱</label>
                    <input type="text" class="form-control" value="${sessionScope.buser.bemail}" readonly>
                </div>
                <div class="form-group">
                    <label>新密码</label>
                    <input type="password" class="form-control" id="pwd" name="bpwd" placeholder="请输入您的新密码" required>
                </div>
                <div class="form-group">
                    <label>确认密码</label>
                    <input type="password" class="form-control" id="confirmPwd" placeholder="请再次输入您的新密码" required>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">修改</button>
                    <button type="reset" class="btn btn-default">重置</button>
                </div>
            </form>
        </div>
    </div>
</div>
<div class="footer">eBusiness 电子商务平台</div>
</body>
</html>
