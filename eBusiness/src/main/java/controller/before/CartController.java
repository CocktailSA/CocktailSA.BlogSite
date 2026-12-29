package controller.before;

import jakarta.servlet.http.HttpSession;
import model.admin.Order;
import model.before.Buser;
import model.before.Cart;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import service.before.CartService;

@Controller
@RequestMapping("/cart")
public class CartController {
    @Autowired
    private CartService cartService;

    @GetMapping("/putCart")
    public String putCart(Cart cart, HttpSession session) {
        return cartService.putCart(cart, session);
    }

    @GetMapping("/selectCart")
    public String selectCart(HttpSession session, Model model, @RequestParam(required = false) String act) {
        return cartService.selectCart(session, model, act);
    }

    @GetMapping("/deleteCart")
    public String deleteCart(@RequestParam int cid) {
        return cartService.deleteCart(cid);
    }

    @GetMapping("/clearCart")
    public String clearCart(HttpSession session) {
        return cartService.clearCart(session);
    }

    @PostMapping("/orderSubmit")
    public String orderSubmit(Order order, HttpSession session, Model model) {
        return cartService.orderSubmit(order, session, model);
    }

    @GetMapping("/pay")
    public String pay(int id) {
        return cartService.pay(id);
    }

    @GetMapping("/userInfo")
    public String userInfo(Model model) {
        return cartService.userInfo(model);
    }

    @PostMapping("/updatePWD")
    public String updatePWD(HttpSession session, Buser buser, Model model) {
        return cartService.updatePWD(session, buser, model);
    }

    @GetMapping("/myFocus")
    public String myFocus(HttpSession session, Model model) {
        return cartService.myFocus(session, model);
    }

    @GetMapping("/myOrder")
    public String myOrder(HttpSession session, Model model) {
        return cartService.myOrder(session, model);
    }

    @GetMapping("/orderDetail")
    public String orderDetail(int id, Model model) {
        return cartService.orderDetail(id, model);
    }
}
