package interceptor;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.before.Buser;
import org.springframework.web.servlet.HandlerInterceptor;

public class BuserIsLoginInterceptor implements HandlerInterceptor {
    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        HttpSession session = request.getSession();
        Buser buser = (Buser) session.getAttribute("buser");
        if (buser == null) {
            response.sendRedirect(request.getContextPath() + "/user/toLogin?nologin=1");
            return false;
        }
        return true;
    }
}
