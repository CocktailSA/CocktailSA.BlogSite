<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request"/>
<c:set var="uri" value="${pageContext.request.requestURI}" scope="request"/>
<c:set var="isDashboard" value="${uri == ctx or uri == ctx.concat('/admin') or fn:endsWith(uri, '/admin/') or fn:endsWith(uri, '/admin/index')}" scope="request"/>
<c:set var="isPosts" value="${fn:contains(uri, '/admin/post')}"/>
<c:set var="isCategories" value="${fn:contains(uri, '/admin/categories')}" scope="request"/>
<c:set var="isMessages" value="${fn:contains(uri, '/admin/messages')}" scope="request"/>
<c:set var="isProfile" value="${fn:contains(uri, '/admin/profile')}" scope="request"/>
<aside class="admin-side">
    <div class="admin-brand">
        <span class="brand-mark">C</span>
        <span class="brand-text">CocktailSA.<small>ADMIN</small></span>
    </div>
    <nav class="admin-nav">
        <a class="${isDashboard ? 'active' : ''}" href="${ctx}/admin">控制台</a>
        <a class="${isPosts ? 'active' : ''}" href="${ctx}/admin/posts">文章管理</a>
        <a class="${isCategories ? 'active' : ''}" href="${ctx}/admin/categories">分类管理</a>
        <a class="${isMessages ? 'active' : ''}" href="${ctx}/admin/messages">留言管理</a>
        <a class="${isProfile ? 'active' : ''}" href="${ctx}/admin/profile">站点资料</a>
    </nav>
    <div class="admin-side-footer">
        <span>当前管理员</span>
        <strong><c:out value="${empty sessionScope.admin.nickname ? sessionScope.admin.username : sessionScope.admin.nickname}"/></strong>
        <a href="${ctx}/" target="_blank">查看博客 ↗</a>
        <a href="${ctx}/admin/logout">退出登录 →</a>
    </div>
</aside>
