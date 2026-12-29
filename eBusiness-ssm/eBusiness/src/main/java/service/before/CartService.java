package service.before;

import jakarta.servlet.http.HttpSession;
import model.admin.Order;
import model.before.Buser;
import model.before.Cart;
import org.springframework.ui.Model;

public interface CartService {
    String putCart(Cart cart, HttpSession session);

    String selectCart(HttpSession session, Model model, String act);

    String deleteCart(int cid);

    String clearCart(HttpSession session);

    String orderSubmit(Order order, HttpSession session, Model model);

    String pay(int id);

    String userInfo(Model model);

    String updatePWD(HttpSession session, Buser buser, Model model);

    String myFocus(HttpSession session, Model model);

    String myOrder(HttpSession session, Model model);

    String orderDetail(int id, Model model);
}
