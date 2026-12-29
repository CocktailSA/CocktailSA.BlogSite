package service.before;

import dao.before.UserMapper;
import jakarta.servlet.http.HttpSession;
import model.before.Buser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;
import util.MD5Util;

import java.util.List;

@Service
public class UserServiceImpl implements UserService {
    @Autowired
    private UserMapper userMapper;

    @Override
    public String isUse(Buser buser) {
        if (userMapper.selectBuserByEmail(buser).size() > 0) {
            return "no";
        }
        return "ok";
    }

    @Override
    public String register(Buser buser) {
        buser.setBpwd(MD5Util.MD5(buser.getBpwd()));
        if (userMapper.register(buser) > 0) {
            return "redirect:/user/toLogin";
        }
        return "before/register";
    }

    @Override
    public String login(Buser buser, Model model, HttpSession session) {
        String rand = (String) session.getAttribute("rand");
        if (rand == null || buser.getCode() == null || !rand.equalsIgnoreCase(buser.getCode())) {
            model.addAttribute("errorMessage", "验证码错误！");
            model.addAttribute("bemail", buser.getBemail());
            return "before/login";
        }
        buser.setBpwd(MD5Util.MD5(buser.getBpwd()));
        List<Buser> listBuser = userMapper.login(buser);
        if (listBuser.size() == 0) {
            model.addAttribute("errorMessage", "邮箱或密码错误！");
            model.addAttribute("bemail", buser.getBemail());
            return "before/login";
        }
        session.setAttribute("buser", listBuser.get(0));
        session.removeAttribute("rand");
        return "redirect:/index?id=0";
    }
}
