package dao.before;

import model.admin.Order;
import model.before.Buser;
import model.before.Cart;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface CartMapper {
    List<Cart> isCart(Cart cart);

    int updateCart(Cart cart);

    int insertCart(Cart cart);

    List<Map<String, Object>> selectCart(@Param("busertable_id") int busertable_id);

    int deleteCart(@Param("id") int id);

    int clearCart(@Param("busertable_id") int busertable_id);

    int insertOrder(Order order);

    int insertOrderDetail(Order order);

    int updateStore(@Param("busertable_id") int busertable_id);

    int pay(@Param("id") int id);

    int updatePWD(Buser buser);

    List<Map<String, Object>> myFocus(@Param("busertable_id") int busertable_id);

    List<Order> myOrder(@Param("busertable_id") int busertable_id);

    List<Map<String, Object>> orderDetail(@Param("orderbasetable_id") int orderbasetable_id);
}
