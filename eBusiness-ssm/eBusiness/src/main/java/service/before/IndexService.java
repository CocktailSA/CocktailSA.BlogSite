package service.before;

import jakarta.servlet.http.HttpSession;
import model.admin.Goods;
import org.springframework.ui.Model;

public interface IndexService {
    void head(Model model);

    String index(Model model, int id);

    String search(String mykey, Model model);

    String goodsDetail(Model model, int id);

    String focus(Goods goods, HttpSession session);
}
