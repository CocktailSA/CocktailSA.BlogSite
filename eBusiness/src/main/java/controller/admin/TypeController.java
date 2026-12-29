package controller.admin;

import model.admin.GoodsType;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import service.admin.TypeService;

import java.util.Map;

@Controller
@RequestMapping("/type")
public class TypeController {
    @Autowired
    private TypeService typeService;

    @GetMapping("/toAdd")
    public String toAdd() {
        return "admin/addType";
    }

    @PostMapping("/add")
    public String add(GoodsType goodsType, Model model) {
        return typeService.add(goodsType, model);
    }

    @GetMapping("/select")
    public String select(Model model, @RequestParam(defaultValue = "1") int currentPage) {
        return typeService.select(model, currentPage);
    }

    @GetMapping("/updateSelect")
    public String updateSelect(GoodsType goodsType, Model model) {
        return typeService.updateSelect(goodsType, model);
    }

    @PostMapping("/update")
    public String update(GoodsType goodsType, Model model) {
        return typeService.update(goodsType, model);
    }

    @DeleteMapping("/delete")
    @ResponseBody
    public Map<String, Object> delete(@RequestBody GoodsType goodsType) {
        return typeService.delete(goodsType);
    }
}
