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
    <title>留言板 · <c:out value="${profile.siteName}"/></title>
    <link rel="icon" href="static/images/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="static/css/blog.css?v=20261228-4">
    <script src="static/js/blog.js?v=20261228-4" defer></script>
</head>
<body>
<jsp:include page="header.jsp"/>

<section class="page-hero">
    <div class="page-hero-inner">
        <div>
            <div class="page-kicker">GUESTBOOK / 公开留言</div>
            <h1 class="page-title">留言板</h1>
            <p class="page-desc">不用登录，直接留言。留言通过内容审核后公开展示，邮箱只有 CocktailSA. 能看到。</p>
        </div>
        <div class="page-count">共 ${page.totalCount} 条留言</div>
    </div>
</section>

<div class="guestbook-layout">
    <aside class="guest-form-card">
        <h2>写留言</h2>
        <p class="sub">留下你的想法、建议或只是想打个招呼。</p>
        <c:if test="${not empty error}">
            <div class="flash flash-error"><c:out value="${error}"/></div>
        </c:if>
        <c:if test="${not empty notice}">
            <div class="flash flash-notice"><c:out value="${notice}"/></div>
        </c:if>
        <form id="guestbookForm" action="${ctx}/guestbook/add" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label for="nickname">昵称 *</label>
                    <input class="input" id="nickname" type="text" name="nickname" maxlength="30" required placeholder="怎么称呼你" value="${fn:escapeXml(form.nickname)}">
                </div>
                <div class="form-group">
                    <label for="email">邮箱（不公开）</label>
                    <input class="input" id="email" type="email" name="email" maxlength="80" placeholder="可选" value="${fn:escapeXml(form.email)}">
                </div>
            </div>
            <div class="form-group">
                <label for="website">个人网站</label>
                <input class="input" id="website" type="text" name="website" maxlength="120" placeholder="https://（可选）" value="${fn:escapeXml(form.website)}">
            </div>
            <div class="form-group">
                <label for="messageContent">留言内容 *</label>
                <textarea class="input" id="messageContent" name="content" maxlength="500" required placeholder="写下你想说的话..."><c:out value="${form.content}"/></textarea>
                <div class="char-count"><span id="charCount">0</span> / 500</div>
            </div>
            <button class="btn btn-block" type="submit">发布留言 →</button>
            <p class="form-hint">留言提交后需通过内容审核。请勿填写隐私信息。</p>
        </form>
    </aside>

    <main>
        <div class="message-list">
            <c:forEach items="${messages}" var="message">
                <article class="message-card reveal" id="message-${message.id}">
                    <div class="message-head">
                        <div>
                            <div class="message-author"><c:out value="${message.nickname}"/></div>
                            <div class="message-meta"><fmt:formatDate value="${message.createTime}" pattern="yyyy.MM.dd HH:mm"/></div>
                        </div>
                        <div class="message-index"><c:if test="${message.id < 10}">0</c:if>${message.id}</div>
                    </div>
                    <p class="message-content"><c:out value="${message.content}"/></p>
                    <c:if test="${not empty message.reply}">
                        <div class="message-reply">
                            <span class="reply-label">博主回复 · <fmt:formatDate value="${message.replyTime}" pattern="yyyy.MM.dd"/></span>
                            <c:out value="${message.reply}"/>
                        </div>
                    </c:if>
                </article>
            </c:forEach>
        </div>

        <c:if test="${empty messages}">
            <div class="empty-state">
                <strong>暂无留言</strong>
                还没有人留言。
            </div>
        </c:if>

        <c:if test="${page.totalCount > 0}">
        <div class="pagination">
            <c:url var="prevUrl" value="/guestbook">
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
                <c:url var="pageUrl" value="/guestbook">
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

            <c:url var="nextUrl" value="/guestbook">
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
        </c:if>
    </main>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>
