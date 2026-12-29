package service.admin;

import model.admin.GoodsType;
import org.springframework.ui.Model;

import java.util.Map;

public interface TypeService {
    String add(GoodsType goodsType, Model model);

    String select(Model model, int currentPage);

    String updateSelect(GoodsType goodsType, Model model);

    String update(GoodsType goodsType, Model model);

    Map<String, Object> delete(GoodsType goodsType);
}
