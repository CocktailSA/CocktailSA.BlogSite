package service.admin;

import dao.admin.GoodsMapper;
import dao.admin.TypeMapper;
import jakarta.servlet.http.HttpServletRequest;
import model.admin.Goods;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@Service
public class GoodsServiceImpl implements GoodsService {
    @Autowired
    private GoodsMapper goodsMapper;

    @Autowired
    private TypeMapper typeMapper;

    @Override
    public String toAdd(Model model) {
        model.addAttribute("allTypes", typeMapper.selectAllGoodsType());
        model.addAttribute("goods", new Goods());
        return "admin/addGoods";
    }

    @Override
    public String add(Goods goods, HttpServletRequest request, Model model) {
        uploadPicture(goods, request);
        if (goods.getGpicture() == null || goods.getGpicture().length() == 0) {
            goods.setGpicture("default.svg");
        }
        if (goodsMapper.add(goods) > 0) {
            return select(model, 1);
        }
        return toAdd(model);
    }

    @Override
    public String select(Model model, int currentPage) {
        int totalCount = goodsMapper.select().size();
        int pageSize = 2;
        int totalPage = (int) Math.ceil(totalCount * 1.0 / pageSize);
        if (totalPage == 0) {
            totalPage = 1;
        }
        int startIndex = (currentPage - 1) * pageSize;
        model.addAttribute("totalPage", totalPage);
        model.addAttribute("currentPage", currentPage);
        model.addAttribute("allGoods", goodsMapper.selectByPage(startIndex, pageSize));
        return "admin/selectGoods";
    }

    @Override
    public String detail(int id, Model model) {
        model.addAttribute("goods", goodsMapper.selectAgoods(id));
        return "admin/goodsDetail";
    }

    @Override
    public String updateSelect(int id, Model model) {
        model.addAttribute("goods", goodsMapper.selectAgoods(id));
        model.addAttribute("allTypes", typeMapper.selectAllGoodsType());
        return "admin/goodsUpdate";
    }

    @Override
    public String update(Goods goods, HttpServletRequest request, Model model) {
        Goods old = goodsMapper.selectAgoods(goods.getId());
        uploadPicture(goods, request);
        if (goods.getGpicture() == null || goods.getGpicture().length() == 0) {
            goods.setGpicture(old.getGpicture());
        }
        if (goodsMapper.update(goods) > 0) {
            return select(model, 1);
        }
        return updateSelect(goods.getId(), model);
    }

    @Override
    public Map<String, Object> delete(int id) {
        Map<String, Object> result = new HashMap<>();
        if (goodsMapper.selectCart(id).size() > 0
                || goodsMapper.selectFocus(id).size() > 0
                || goodsMapper.selectOrder(id).size() > 0) {
            result.put("msg", "id为" + id + "的商品有关联数据，不允许删除！");
        } else if (goodsMapper.delete(id) > 0) {
            result.put("msg", "成功删除id为" + id + "的商品");
        } else {
            result.put("msg", "删除失败");
        }
        return result;
    }

    private void uploadPicture(Goods goods, HttpServletRequest request) {
        MultipartFile file = goods.getPictureForm();
        if (file == null || file.getOriginalFilename() == null || file.getOriginalFilename().length() == 0) {
            return;
        }
        String originalName = file.getOriginalFilename();
        String suffix = originalName.lastIndexOf(".") > 0
                ? originalName.substring(originalName.lastIndexOf(".")) : ".jpg";
        String newName = util.MyUtil.getRandomStr(10) + suffix;
        String realPath = request.getServletContext().getRealPath("/static/images");
        File directory = new File(realPath);
        if (!directory.exists()) {
            directory.mkdirs();
        }
        try {
            file.transferTo(new File(directory, newName));
            goods.setGpicture(newName);
        } catch (IOException | IllegalStateException e) {
            throw new IllegalStateException(e);
        }
    }
}
