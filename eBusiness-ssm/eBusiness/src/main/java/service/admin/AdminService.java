package service.admin;

import jakarta.servlet.http.HttpSession;
import model.admin.AdminUser;
import org.springframework.ui.Model;

public interface AdminService {
    String login(AdminUser adminUser, HttpSession session);

    String selectOrder(Model model, int currentPage);

    String selectOrderByMonth(Model model);

    String selectOrderByType(Model model);
}
