package service.before;

import dao.before.CartMapper;
import jakarta.servlet.http.HttpSession;
import model.admin.Order;
import model.before.Buser;
import model.before.Cart;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.Model;
import util.MD5Util;
import util.MyUtil;

import java.util.List;
import java.util.Map;

@Service
public class CartServiceImpl implements CartService {
    @Autowired
    private CartMapper cartMapper;

    @Autowired
    private IndexService indexService;

    @Override
    public String putCart(Cart cart, HttpSession session) {
        Buser buser = MyUtil.getBuserFromSession(session);
        cart.setBusertable_id(buser.getId());
        if (cartMapper.isCart(cart).size() > 0) {
            cartMapper.updateCart(cart);
        } else {
            cartMapper.insertCart(cart);
        }
        return "forward:/cart/selectCart";
    }

    @Override
    public String selectCart(HttpSession session, Model model, String act) {
        Buser buser = MyUtil.getBuserFromSession(session);
        List<Map<String, Object>> cartlist = cartMapper.selectCart(buser.getId());
        double total = 0;
        for (Map<String, Object> map : cartlist) {
            total = total + ((Number) map.get("smallsum")).doubleValue();
        }
        model.addAttribute("total", total);
        model.addAttribute("cartlist", cartlist);
        indexService.head(model);
        if ("toCount".equals(act)) {
            return "before/count";
        }
        return "before/cart";
    }

    @Override
    public String deleteCart(int cid) {
        cartMapper.deleteCart(cid);
        return "forward:/cart/selectCart";
    }

    @Override
    public String clearCart(HttpSession session) {
        Buser buser = MyUtil.getBuserFromSession(session);
        cartMapper.clearCart(buser.getId());
        return "forward:/cart/selectCart";
    }

    @Override
    @Transactional
    public String orderSubmit(Order order, HttpSession session, Model model) {
        Buser buser = MyUtil.getBuserFromSession(session);
        List<Map<String, Object>> cartlist = cartMapper.selectCart(buser.getId());
        if (cartlist.size() == 0) {
            return "redirect:/cart/selectCart";
        }
        double total = 0;
        for (Map<String, Object> map : cartlist) {
            total = total + ((Number) map.get("smallsum")).doubleValue();
        }
        order.setBusertable_id(buser.getId());
        order.setAmount(total);
        order.setStatus(0);
        cartMapper.insertOrder(order);
        cartMapper.insertOrderDetail(order);
        cartMapper.updateStore(buser.getId());
        cartMapper.clearCart(buser.getId());
        model.addAttribute("order", order);
        indexService.head(model);
        return "before/pay";
    }

    @Override
    public String pay(int id) {
        cartMapper.pay(id);
        return "redirect:/index?id=0";
    }

    @Override
    public String userInfo(Model model) {
        indexService.head(model);
        return "before/userInfo";
    }

    @Override
    public String updatePWD(HttpSession session, Buser buser, Model model) {
        Buser current = MyUtil.getBuserFromSession(session);
        if (buser.getBpwd() == null || buser.getBpwd().length() < 6) {
            model.addAttribute("errorMessage", "新密码长度不能少于6位！");
            indexService.head(model);
            return "before/userInfo";
        }
        buser.setId(current.getId());
        buser.setBpwd(MD5Util.MD5(buser.getBpwd()));
        if (cartMapper.updatePWD(buser) > 0) {
            session.invalidate();
            return "redirect:/user/toLogin";
        }
        model.addAttribute("errorMessage", "修改失败！");
        indexService.head(model);
        return "before/userInfo";
    }

    @Override
    public String myFocus(HttpSession session, Model model) {
        Buser buser = MyUtil.getBuserFromSession(session);
        indexService.head(model);
        model.addAttribute("myFocus", cartMapper.myFocus(buser.getId()));
        return "before/myFocus";
    }

    @Override
    public String myOrder(HttpSession session, Model model) {
        Buser buser = MyUtil.getBuserFromSession(session);
        indexService.head(model);
        model.addAttribute("myOrder", cartMapper.myOrder(buser.getId()));
        return "before/myOrder";
    }

    @Override
    public String orderDetail(int id, Model model) {
        indexService.head(model);
        model.addAttribute("orderDetail", cartMapper.orderDetail(id));
        return "before/orderDetail";
    }
}
