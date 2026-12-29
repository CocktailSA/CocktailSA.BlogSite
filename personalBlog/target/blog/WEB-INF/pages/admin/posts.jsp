<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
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
    <title>文章管理 · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">文章管理</h1>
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

        <div class="admin-panel">
            <form class="admin-filter" action="${ctx}/admin/posts" method="get">
                <input class="filter-input" type="text" name="keyword" value="${fn:escapeXml(keyword)}" placeholder="搜索标题、摘要、正文或标签">
                <select class="input" name="category">
                    <option value="">全部分类</option>
                    <c:forEach items="${categories}" var="category">
                        <option value="${category.id}" ${categoryId == category.id ? 'selected' : ''}><c:out value="${category.name}"/></option>
                    </c:forEach>
                </select>
                <select class="input" name="status">
                    <option value="" ${empty status ? 'selected' : ''}>全部状态</option>
                    <option value="1" ${status == 1 ? 'selected' : ''}>已发布</option>
                    <option value="0" ${status == 0 ? 'selected' : ''}>草稿</option>
                </select>
                <button class="btn btn-sm" type="submit">筛选 →</button>
                <a class="btn btn-sm btn-light" href="${ctx}/admin/posts">重置</a>
            </form>

            <div class="table-wrap">
                <table class="admin-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>标题</th>
                        <th>分类</th>
                        <th>状态</th>
                        <th>推荐</th>
                        <th>阅读</th>
                        <th>创建时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${posts}" var="post">
                        <tr>
                            <td>${post.id}</td>
                            <td>
                                <a href="${ctx}/post/${post.id}" target="_blank"><c:out value="${post.title}"/></a>
                            </td>
                            <td><c:out value="${post.categoryName}"/></td>
                            <td><span class="badge ${post.status == 1 ? 'black' : 'gray'}">${post.status == 1 ? '已发布' : '草稿'}</span></td>
                            <td>${post.featured == 1 ? '是' : '否'}</td>
                            <td>${post.views}</td>
                            <td><fmt:formatDate value="${post.createTime}" pattern="yyyy.MM.dd HH:mm"/></td>
                            <td>
                                <div class="actions">
                                    <a class="btn btn-sm btn-light" href="${ctx}/admin/post/edit/${post.id}">编辑</a>
                                    <form action="${ctx}/admin/post/delete/${post.id}" method="post" data-confirm="确定删除这篇文章吗？">
                                        <button class="btn btn-sm btn-danger" type="submit">删除</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty posts}">
                        <tr><td colspan="8">没有找到文章。</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>

            <div class="pagination">
                <c:url var="prevUrl" value="/admin/posts">
                    <c:param name="currentPage" value="${page.previousPage}"/>
                    <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                    <c:if test="${status != null}"><c:param name="status" value="${status}"/></c:if>
                </c:url>
                <c:choose>
                    <c:when test="${page.hasPrevious}">
                        <a class="page-link" href="${prevUrl}">← 上一页</a>
                    </c:when>
                    <c:otherwise>
                        <span class="page-link disabled">← 上一页</span>
                    </c:otherwise>
                </c:choose>

                <c:forEach begin="1" end="${page.totalPage}" var="p">
                    <c:url var="pageUrl" value="/admin/posts">
                        <c:param name="currentPage" value="${p}"/>
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                        <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                        <c:if test="${status != null}"><c:param name="status" value="${status}"/></c:if>
                    </c:url>
                    <c:choose>
                        <c:when test="${p == page.currentPage}">
                            <span class="page-link active">${p}</span>
                        </c:when>
                        <c:otherwise>
                            <a class="page-link" href="${pageUrl}">${p}</a>
                        </c:otherwise>
                    </c:choose>
                </c:forEach>

                <c:url var="nextUrl" value="/admin/posts">
                    <c:param name="currentPage" value="${page.nextPage}"/>
                    <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    <c:if test="${not empty categoryId}"><c:param name="category" value="${categoryId}"/></c:if>
                    <c:if test="${status != null}"><c:param name="status" value="${status}"/></c:if>
                </c:url>
                <c:choose>
                    <c:when test="${page.hasNext}">
                        <a class="page-link" href="${nextUrl}">下一页 →</a>
                    </c:when>
                    <c:otherwise>
                        <span class="page-link disabled">下一页 →</span>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </main>
</div>
</body>
</html>
