package controller.before;

import jakarta.servlet.http.HttpSession;
import model.admin.Goods;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import service.before.IndexService;

@Controller
public class IndexController {
    @Autowired
    private IndexService indexService;

    @GetMapping("/index")
    public String index(Model model, @RequestParam(defaultValue = "0") int id) {
        return indexService.index(model, id);
    }

    @PostMapping("/index/search")
    public String search(String mykey, Model model) {
        return indexService.search(mykey, model);
    }

    @GetMapping("/index/goodsDetail")
    public String goodsDetail(Model model, int id) {
        return indexService.goodsDetail(model, id);
    }

    @PostMapping("/index/focus")
    @ResponseBody
    public String focus(@RequestBody Goods goods, HttpSession session) {
        return indexService.focus(goods, session);
    }
}
