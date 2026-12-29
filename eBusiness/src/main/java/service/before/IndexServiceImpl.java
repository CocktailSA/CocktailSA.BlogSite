package service.before;

import dao.admin.GoodsMapper;
import dao.admin.TypeMapper;
import dao.before.IndexMapper;
import jakarta.servlet.http.HttpSession;
import model.admin.Goods;
import model.before.Buser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.ui.Model;
import util.MyUtil;

@Service
public class IndexServiceImpl implements IndexService {
    @Autowired
    private IndexMapper indexMapper;

    @Autowired
    private GoodsMapper goodsMapper;

    @Autowired
    private TypeMapper typeMapper;

    @Override
    public void head(Model model) {
        model.addAttribute("adviseGoods", indexMapper.selectAdviseGoods());
        model.addAttribute("allTypes", typeMapper.selectAllGoodsType());
    }

    @Override
    public String index(Model model, int id) {
        head(model);
        model.addAttribute("lastedGoods", indexMapper.selectLastedGoods(id));
        return "before/index";
    }

    @Override
    public String search(String mykey, Model model) {
        head(model);
        model.addAttribute("lastedGoods", indexMapper.search(mykey));
        model.addAttribute("searchKey", mykey);
        return "before/index";
    }

    @Override
    public String goodsDetail(Model model, int id) {
        head(model);
        model.addAttribute("goods", goodsMapper.selectAgoods(id));
        return "before/goodsDetail";
    }

    @Override
    public String focus(Goods goods, HttpSession session) {
        Buser buser = MyUtil.getBuserFromSession(session);
        if (buser == null) {
            return "noLogin";
        }
        if (indexMapper.isFocus(goods.getId(), buser.getId()).size() > 0) {
            return "no";
        }
        if (indexMapper.focus(goods.getId(), buser.getId()) > 0) {
            return "ok";
        }
        return "fail";
    }
}
