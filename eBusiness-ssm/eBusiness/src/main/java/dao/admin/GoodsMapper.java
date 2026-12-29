package dao.admin;

import model.admin.Goods;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface GoodsMapper {
    int add(Goods goods);

    int update(Goods goods);

    int delete(@Param("id") int id);

    List<Goods> select();

    List<Goods> selectByPage(@Param("startIndex") int startIndex, @Param("pageSize") int pageSize);

    Goods selectAgoods(@Param("id") int id);

    List<Map<String, Object>> selectCart(@Param("id") int id);

    List<Map<String, Object>> selectFocus(@Param("id") int id);

    List<Map<String, Object>> selectOrder(@Param("id") int id);
}
