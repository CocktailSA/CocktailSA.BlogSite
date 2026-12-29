<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<footer class="site-footer">
    <div class="footer-grid"></div>
    <div class="footer-inner">
        <div>
            <h2 class="footer-brand"><c:out value="${empty profile.siteName ? 'CocktailSA.' : profile.siteName}"/></h2>
            <p class="footer-tagline"><c:out value="${profile.tagline}"/></p>
        </div>
        <div class="footer-col">
            <h4>Navigate</h4>
            <a href="${ctx}/">首页</a>
            <a href="${ctx}/posts">文章</a>
            <a href="${ctx}/guestbook">留言板</a>
            <a href="${ctx}/about">关于</a>
        </div>
        <c:if test="${not empty profile.email or not empty profile.github or not empty profile.location}">
            <div class="footer-col">
                <h4>Contact</h4>
                <c:if test="${not empty profile.email}">
                    <a href="mailto:${profile.email}"><c:out value="${profile.email}"/></a>
                </c:if>
                <c:if test="${not empty profile.github}">
                    <a href="${profile.github}" target="_blank" rel="noopener">GitHub</a>
                </c:if>
                <c:if test="${not empty profile.location}">
                    <span><c:out value="${profile.location}"/></span>
                </c:if>
            </div>
        </c:if>
    </div>
    <div class="footer-bottom">
        <span>© 2026 <c:out value="${empty profile.ownerName ? 'CocktailSA.' : profile.ownerName}"/></span>
        <span>Built with Spring + Spring MVC + MyBatis</span>
    </div>
</footer>
