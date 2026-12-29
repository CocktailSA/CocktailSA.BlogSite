package dao.before;

import model.admin.Goods;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface IndexMapper {
    List<Goods> selectAdviseGoods();

    List<Goods> selectLastedGoods(@Param("id") int id);

    List<Goods> search(@Param("mykey") String mykey);

    List<Map<String, Object>> isFocus(@Param("goodstable_id") int goodstable_id, @Param("busertable_id") int busertable_id);

    int focus(@Param("goodstable_id") int goodstable_id, @Param("busertable_id") int busertable_id);
}
