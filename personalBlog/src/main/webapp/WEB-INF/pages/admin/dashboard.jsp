<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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
    <title>控制台 · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">控制台</h1>
            <div class="admin-actions">
                <a class="btn btn-sm" href="${ctx}/admin/post/new">写文章 →</a>
                <a class="btn btn-sm btn-light" href="${ctx}/" target="_blank">查看博客 ↗</a>
            </div>
        </div>

        <div class="stat-grid">
            <div class="stat-card">
                <div class="stat-num">${stats.post_count}</div>
                <div class="stat-label">文章总数</div>
            </div>
            <div class="stat-card">
                <div class="stat-num">${stats.published_count}</div>
                <div class="stat-label">已发布文章</div>
            </div>
            <div class="stat-card">
                <div class="stat-num">${stats.message_count}</div>
                <div class="stat-label">留言总数</div>
            </div>
            <div class="stat-card">
                <div class="stat-num">${stats.view_count}</div>
                <div class="stat-label">总阅读量</div>
            </div>
        </div>

        <div class="admin-panel">
            <div class="panel-head">
                <h2 class="panel-title">最近文章</h2>
                <a class="btn btn-sm btn-light" href="${ctx}/admin/posts">全部文章 →</a>
            </div>
            <div class="table-wrap">
                <table class="admin-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>标题</th>
                        <th>分类</th>
                        <th>状态</th>
                        <th>阅读</th>
                        <th>创建时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${recentPosts}" var="post">
                        <tr>
                            <td>${post.id}</td>
                            <td><c:out value="${post.title}"/></td>
                            <td><c:out value="${post.categoryName}"/></td>
                            <td><span class="badge ${post.status == 1 ? 'black' : 'gray'}">${post.status == 1 ? '已发布' : '草稿'}</span></td>
                            <td>${post.views}</td>
                            <td><fmt:formatDate value="${post.createTime}" pattern="yyyy.MM.dd"/></td>
                            <td><a class="btn btn-sm btn-light" href="${ctx}/admin/post/edit/${post.id}">编辑</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty recentPosts}">
                        <tr><td colspan="7">暂无文章。</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="admin-panel">
            <div class="panel-head">
                <h2 class="panel-title">最近留言</h2>
                <a class="btn btn-sm btn-light" href="${ctx}/admin/messages">留言管理 →</a>
            </div>
            <div class="table-wrap">
                <table class="admin-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>昵称</th>
                        <th>内容</th>
                        <th>状态</th>
                        <th>时间</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${recentMessages}" var="message">
                        <tr>
                            <td>${message.id}</td>
                            <td><c:out value="${message.nickname}"/></td>
                            <td><c:out value="${message.content}"/></td>
                            <td><span class="badge ${message.status == 1 ? 'black' : 'gray'}">${message.status == 1 ? '公开' : '隐藏'}</span></td>
                            <td><fmt:formatDate value="${message.createTime}" pattern="yyyy.MM.dd HH:mm"/></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty recentMessages}">
                        <tr><td colspan="5">暂无留言。</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>
</body>
</html>
