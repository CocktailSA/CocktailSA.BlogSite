package service.before;

import jakarta.servlet.http.HttpSession;
import model.before.Buser;
import org.springframework.ui.Model;

public interface UserService {
    String isUse(Buser buser);

    String register(Buser buser);

    String login(Buser buser, Model model, HttpSession session);
}
