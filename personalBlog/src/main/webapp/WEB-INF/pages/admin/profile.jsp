<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    String path = request.getContextPath();
    String basePath = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + path + "/";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <base href="<%=basePath%>">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>站点资料 · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">站点资料</h1>
            <div class="admin-actions">
                <a class="btn btn-sm btn-light" href="${ctx}/" target="_blank">查看博客 ↗</a>
            </div>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>
        <c:if test="${not empty notice}">
            <div class="alert alert-notice"><c:out value="${notice}"/></div>
        </c:if>

        <div class="admin-panel">
            <div class="panel-head">
                <h2 class="panel-title">博主与站点信息</h2>
            </div>
            <form class="admin-form" action="${ctx}/admin/profile" method="post">
                <div class="form-row">
                    <div class="form-group">
                        <label for="siteName">站点名称 *</label>
                        <input class="input" id="siteName" type="text" name="siteName" maxlength="50" required value="${fn:escapeXml(profile.siteName)}">
                    </div>
                    <div class="form-group">
                        <label for="ownerName">博主名称 *</label>
                        <input class="input" id="ownerName" type="text" name="ownerName" maxlength="50" required value="${fn:escapeXml(profile.ownerName)}">
                    </div>
                </div>
                <div class="form-group">
                    <label for="tagline">站点标语 *</label>
                    <input class="input" id="tagline" type="text" name="tagline" maxlength="150" required value="${fn:escapeXml(profile.tagline)}">
                </div>
                <div class="form-group">
                    <label for="bio">个人简介 *</label>
                    <textarea class="input" id="bio" name="bio" maxlength="500" rows="4" required>${fn:escapeXml(profile.bio)}</textarea>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label for="email">邮箱</label>
                        <input class="input" id="email" type="email" name="email" maxlength="100" value="${fn:escapeXml(profile.email)}">
                    </div>
                    <div class="form-group">
                        <label for="location">所在地</label>
                        <input class="input" id="location" type="text" name="location" maxlength="100" value="${fn:escapeXml(profile.location)}">
                    </div>
                </div>
                <div class="form-group">
                    <label for="github">GitHub 地址</label>
                    <input class="input" id="github" type="text" name="github" maxlength="150" value="${fn:escapeXml(profile.github)}">
                </div>
                <div class="form-actions">
                    <button class="btn" type="submit">保存资料 →</button>
                    <a class="btn btn-light" href="${ctx}/admin">返回控制台</a>
                </div>
            </form>
        </div>
    </main>
</div>
</body>
</html>
