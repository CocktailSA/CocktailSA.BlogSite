package service.admin;

import dao.admin.AdminMapper;
import jakarta.servlet.http.HttpSession;
import model.admin.AdminUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
public class AdminServiceImpl implements AdminService {
    @Autowired
    private AdminMapper adminMapper;

    @Override
    public String login(AdminUser adminUser, HttpSession session) {
        if (adminMapper.login(adminUser).size() > 0) {
            session.setAttribute("aname", adminUser.getAname());
            session.removeAttribute("adminError");
            return "redirect:/goods/select?currentPage=1";
        }
        session.setAttribute("adminError", "用户名或密码错误！");
        return "redirect:/admin/toLogin";
    }

    @Override
    public String selectOrder(Model model, int currentPage) {
        int totalCount = adminMapper.selectAllOrder();
        int pageSize = 2;
        int totalPage = (int) Math.ceil(totalCount * 1.0 / pageSize);
        if (totalPage == 0) {
            totalPage = 1;
        }
        int startIndex = (currentPage - 1) * pageSize;
        model.addAttribute("totalPage", totalPage);
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("allOrders", adminMapper.selectOrderByPage(startIndex, pageSize));
        return "admin/orderManage";
    }

    @Override
    public String selectOrderByMonth(Model model) {
        List<Map<String, Object>> list = adminMapper.selectOrderByMonth();
        List<String> months = new ArrayList<>();
        List<Double> totalAmount = new ArrayList<>();
        for (Map<String, Object> map : list) {
            months.add("\"" + map.get("months") + "\"");
            totalAmount.add(toDouble(map.get("totalamount")));
        }
        model.addAttribute("months", months);
        model.addAttribute("totalAmount", totalAmount);
        return "admin/selectOrderByMonth";
    }

    @Override
    public String selectOrderByType(Model model) {
        List<Map<String, Object>> list = adminMapper.selectOrderByType();
        List<String> typenames = new ArrayList<>();
        List<Double> totalAmount = new ArrayList<>();
        for (Map<String, Object> map : list) {
            typenames.add("\"" + map.get("name") + "\"");
            totalAmount.add(toDouble(map.get("totalamount")));
        }
        model.addAttribute("typenames", typenames);
        model.addAttribute("totalAmount", totalAmount);
        return "admin/selectOrderByType";
    }

    private double toDouble(Object value) {
        return value == null ? 0D : ((Number) value).doubleValue();
    }
}
