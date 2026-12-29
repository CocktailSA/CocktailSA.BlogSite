package dao.admin;

import model.admin.Goods;
import model.admin.GoodsType;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface TypeMapper {
    int addType(GoodsType goodsType);

    List<GoodsType> selectAllGoodsType();

    List<GoodsType> selectByPage(@Param("startIndex") int startIndex, @Param("pageSize") int pageSize);

    GoodsType selectGoodsTypeByID(GoodsType goodsType);

    int updateType(GoodsType goodsType);

    int delete(GoodsType goodsType);

    List<Goods> selectGoodsByTypeID(GoodsType goodsType);
}
