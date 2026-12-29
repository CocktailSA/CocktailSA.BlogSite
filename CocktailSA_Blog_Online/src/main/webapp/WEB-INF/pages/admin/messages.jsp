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
    <title>留言管理 · CocktailSA. 后台</title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<div class="admin-shell">
    <jsp:include page="nav.jsp"/>
    <main class="admin-main">
        <div class="admin-topbar">
            <h1 class="admin-title">留言管理</h1>
            <div class="admin-actions">
                <a class="btn btn-sm btn-light" href="${ctx}/guestbook" target="_blank">查看前台留言板 ↗</a>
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
                <h2 class="panel-title">全部留言</h2>
                <span class="badge gray">共 ${page.totalCount} 条</span>
            </div>

            <c:forEach items="${messages}" var="message">
                <div class="admin-message-card">
                    <div class="admin-message-head">
                        <div>
                            <strong>#${message.id} · <c:out value="${message.nickname}"/></strong>
                            <div class="admin-message-meta">
                                <fmt:formatDate value="${message.createTime}" pattern="yyyy.MM.dd HH:mm"/>
                                <c:if test="${not empty message.email}"> · <c:out value="${message.email}"/></c:if>
                                <c:if test="${not empty message.website}"> · <a href="${message.website}" target="_blank" rel="noopener"><c:out value="${message.website}"/></a></c:if>
                            </div>
                        </div>
                        <span class="badge ${message.status == 1 ? 'black' : 'gray'}">${message.status == 1 ? '公开' : '隐藏'}</span>
                    </div>

                    <p class="admin-message-body"><c:out value="${message.content}"/></p>

                    <c:if test="${not empty message.reply}">
                        <div class="admin-message-reply">
                            <strong>博主回复 · <fmt:formatDate value="${message.replyTime}" pattern="yyyy.MM.dd HH:mm"/></strong>
                            <c:out value="${message.reply}"/>
                        </div>
                    </c:if>

                    <div class="admin-message-forms">
                        <form class="inline-form" action="${ctx}/admin/message/reply" method="post">
                            <input type="hidden" name="id" value="${message.id}">
                            <textarea class="input" name="reply" rows="2" maxlength="1000" placeholder="输入回复内容..."><c:out value="${message.reply}"/></textarea>
                            <button class="btn btn-sm" type="submit">保存回复</button>
                        </form>
                        <div class="actions">
                            <form action="${ctx}/admin/message/status" method="post">
                                <input type="hidden" name="id" value="${message.id}">
                                <input type="hidden" name="status" value="${message.status == 1 ? 0 : 1}">
                                <button class="btn btn-sm btn-light" type="submit">${message.status == 1 ? '隐藏留言' : '公开留言'}</button>
                            </form>
                            <form action="${ctx}/admin/message/delete/${message.id}" method="post" data-confirm="确定删除这条留言吗？">
                                <button class="btn btn-sm btn-danger" type="submit">删除留言</button>
                            </form>
                        </div>
                    </div>
                </div>
            </c:forEach>

            <c:if test="${empty messages}">
                <div class="empty-state">
                    <strong>暂无留言</strong>
                    还没有访客留言。
                </div>
            </c:if>

            <div class="pagination">
                <c:url var="prevUrl" value="/admin/messages">
                    <c:param name="currentPage" value="${page.previousPage}"/>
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
                    <c:url var="pageUrl" value="/admin/messages">
                        <c:param name="currentPage" value="${p}"/>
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

                <c:url var="nextUrl" value="/admin/messages">
                    <c:param name="currentPage" value="${page.nextPage}"/>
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
