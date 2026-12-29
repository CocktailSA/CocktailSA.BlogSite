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
    <title>${post.id == 0 ? '写文章' : '编辑文章'} · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">${post.id == 0 ? '写文章' : '编辑文章'}</h1>
            <div class="admin-actions">
                <a class="btn btn-sm btn-light" href="${ctx}/admin/posts">← 返回列表</a>
            </div>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>

        <div class="admin-panel">
            <form class="admin-form" action="${ctx}/admin/post/save" method="post">
                <input type="hidden" name="id" value="${post.id}">
                <div class="form-group">
                    <label for="title">标题 *</label>
                    <input class="input" id="title" type="text" name="title" maxlength="150" required value="${fn:escapeXml(post.title)}" placeholder="给文章起一个标题">
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label for="categoryId">分类 *</label>
                        <select class="input" id="categoryId" name="categoryId" required>
                            <option value="">请选择分类</option>
                            <c:forEach items="${categories}" var="category">
                                <option value="${category.id}" ${post.categoryId == category.id ? 'selected' : ''}><c:out value="${category.name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="status">状态</label>
                        <select class="input" id="status" name="status">
                            <option value="1" ${post.status == 1 ? 'selected' : ''}>已发布</option>
                            <option value="0" ${post.status == 0 ? 'selected' : ''}>草稿</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label for="summary">摘要</label>
                    <textarea class="input" id="summary" name="summary" maxlength="300" rows="3" placeholder="留空将自动从正文提取摘要">${fn:escapeXml(post.summary)}</textarea>
                </div>
                <div class="form-group">
                    <label for="tags">标签</label>
                    <input class="input" id="tags" type="text" name="tags" maxlength="120" value="${fn:escapeXml(post.tags)}" placeholder="用逗号分隔，例如：设计,几何,极简">
                </div>
                <div class="form-group">
                    <label for="content">正文（支持 Markdown）*</label>
                    <textarea class="input content-editor" id="content" name="content" required placeholder="支持标题、列表、引用、代码块和表格..."><c:out value="${post.content}"/></textarea>
                </div>
                <div class="form-group">
                    <label class="check-label"><input type="checkbox" name="featured" value="1" ${post.featured == 1 ? 'checked' : ''}> 推荐到首页精选</label>
                </div>
                <div class="form-actions">
                    <button class="btn" type="submit">保存文章 →</button>
                    <a class="btn btn-light" href="${ctx}/admin/posts">取消</a>
                </div>
            </form>
        </div>
    </main>
</div>
</body>
</html>
