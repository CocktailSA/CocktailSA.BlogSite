package service.admin;

import dao.admin.TypeMapper;
import model.admin.GoodsType;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;

import java.util.HashMap;
import java.util.Map;

@Service
public class TypeServiceImpl implements TypeService {
    @Autowired
    private TypeMapper typeMapper;

    @Override
    public String add(GoodsType goodsType, Model model) {
        if (typeMapper.addType(goodsType) > 0) {
            return select(model, 1);
        }
        return "admin/addType";
    }

    @Override
    public String select(Model model, int currentPage) {
        int totalCount = typeMapper.selectAllGoodsType().size();
        int pageSize = 2;
        int totalPage = (int) Math.ceil(totalCount * 1.0 / pageSize);
        if (totalPage == 0) {
            totalPage = 1;
        }
        int startIndex = (currentPage - 1) * pageSize;
        model.addAttribute("totalPage", totalPage);
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("allTypes", typeMapper.selectByPage(startIndex, pageSize));
        return "admin/selectType";
    }

    @Override
    public String updateSelect(GoodsType goodsType, Model model) {
        model.addAttribute("goodsType", typeMapper.selectGoodsTypeByID(goodsType));
        return "admin/updateType";
    }

    @Override
    public String update(GoodsType goodsType, Model model) {
        if (typeMapper.updateType(goodsType) > 0) {
            return select(model, 1);
        }
        return updateSelect(goodsType, model);
    }

    @Override
    public Map<String, Object> delete(GoodsType goodsType) {
        Map<String, Object> result = new HashMap<>();
        if (typeMapper.selectGoodsByTypeID(goodsType).size() > 0) {
            result.put("msg", "id为" + goodsType.getId() + "的类型下有关联商品，不允许删除！");
        } else if (typeMapper.delete(goodsType) > 0) {
            result.put("msg", "成功删除id为" + goodsType.getId() + "的类型");
        } else {
            result.put("msg", "删除失败");
        }
        return result;
    }
}
