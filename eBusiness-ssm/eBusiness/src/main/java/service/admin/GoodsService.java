package service.admin;

import jakarta.servlet.http.HttpServletRequest;
import model.admin.Goods;
import org.springframework.ui.Model;

import java.util.Map;

public interface GoodsService {
    String toAdd(Model model);

    String add(Goods goods, HttpServletRequest request, Model model);

    String select(Model model, int currentPage);

    String detail(int id, Model model);

    String updateSelect(int id, Model model);

    String update(Goods goods, HttpServletRequest request, Model model);

    Map<String, Object> delete(int id);
}
