package controller.before;

import jakarta.servlet.http.HttpSession;
import model.before.Buser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import service.before.UserService;

@Controller
@RequestMapping("/user")
public class UserController {
    @Autowired
    private UserService userService;

    @GetMapping("/toLogin")
    public String toLogin() {
        return "before/login";
    }

    @GetMapping("/toRegister")
    public String toRegister() {
        return "before/register";
    }

    @PostMapping("/register")
    public String register(Buser buser, Model model) {
        if ("no".equals(userService.isUse(buser))) {
            model.addAttribute("errorMessage", "该邮箱已注册！");
            model.addAttribute("bemail", buser.getBemail());
            return "before/register";
        }
        return userService.register(buser);
    }

    @PostMapping("/login")
    public String login(Buser buser, Model model, HttpSession session) {
        return userService.login(buser, model, session);
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/index?id=0";
    }
}
