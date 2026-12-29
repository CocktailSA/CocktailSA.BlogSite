package dao.before;

import model.before.Buser;

import java.util.List;

public interface UserMapper {
    List<Buser> selectBuserByEmail(Buser buser);

    int register(Buser buser);

    List<Buser> login(Buser buser);
}
