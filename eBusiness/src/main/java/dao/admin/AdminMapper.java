package dao.admin;

import model.admin.AdminUser;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

public interface AdminMapper {
    List<AdminUser> login(AdminUser adminUser);

    int selectAllOrder();

    List<Map<String, Object>> selectOrderByPage(@Param("startIndex") int startIndex, @Param("pageSize") int pageSize);

    List<Map<String, Object>> selectOrderByMonth();

    List<Map<String, Object>> selectOrderByType();
}
