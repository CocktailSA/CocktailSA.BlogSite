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
    <title>分类管理 · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">分类管理</h1>
            <div class="admin-actions">
                <a class="btn btn-sm" href="${ctx}/admin/post/new">写文章 →</a>
            </div>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-error"><c:out value="${error}"/></div>
        </c:if>
        <c:if test="${not empty notice}">
            <div class="alert alert-notice"><c:out value="${notice}"/></div>
        </c:if>

        <div class="admin-category-layout">
            <div class="admin-panel">
                <div class="panel-head">
                    <h2 class="panel-title">${empty editCategory ? '新增分类' : '编辑分类'}</h2>
                </div>
                <form class="admin-form" action="${ctx}/admin/category/save" method="post">
                    <input type="hidden" name="id" value="${empty editCategory ? 0 : editCategory.id}">
                    <div class="form-group">
                        <label for="name">分类名称 *</label>
                        <input class="input" id="name" type="text" name="name" maxlength="50" required value="${fn:escapeXml(editCategory.name)}" placeholder="例如：设计">
                    </div>
                    <div class="form-group">
                        <label for="slug">别名（英文）*</label>
                        <input class="input" id="slug" type="text" name="slug" maxlength="50" required value="${fn:escapeXml(editCategory.slug)}" placeholder="例如：design">
                    </div>
                    <div class="form-group">
                        <label for="description">描述</label>
                        <textarea class="input" id="description" name="description" maxlength="200" rows="3" placeholder="一句话描述这个分类">${fn:escapeXml(editCategory.description)}</textarea>
                    </div>
                    <div class="form-group">
                        <label for="sortOrder">排序值</label>
                        <input class="input" id="sortOrder" type="number" name="sortOrder" value="${empty editCategory ? 0 : editCategory.sortOrder}">
                    </div>
                    <div class="form-actions">
                        <button class="btn" type="submit">保存分类 →</button>
                        <c:if test="${not empty editCategory}">
                            <a class="btn btn-light" href="${ctx}/admin/categories">取消编辑</a>
                        </c:if>
                    </div>
                </form>
            </div>

            <div class="admin-panel">
                <div class="panel-head">
                    <h2 class="panel-title">分类列表</h2>
                </div>
                <div class="table-wrap">
                    <table class="admin-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>名称</th>
                            <th>别名</th>
                            <th>描述</th>
                            <th>文章数</th>
                            <th>排序</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${categories}" var="category">
                            <tr>
                                <td>${category.id}</td>
                                <td><c:out value="${category.name}"/></td>
                                <td><span class="badge gray"><c:out value="${category.slug}"/></span></td>
                                <td><c:out value="${category.description}"/></td>
                                <td>${category.postCount}</td>
                                <td>${category.sortOrder}</td>
                                <td>
                                    <div class="actions">
                                        <a class="btn btn-sm btn-light" href="${ctx}/admin/categories?editId=${category.id}">编辑</a>
                                        <form action="${ctx}/admin/category/delete/${category.id}" method="post" data-confirm="确定删除这个分类吗？">
                                            <button class="btn btn-sm btn-danger" type="submit">删除</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty categories}">
                            <tr><td colspan="7">暂无分类。</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>
</div>
</body>
</html>
