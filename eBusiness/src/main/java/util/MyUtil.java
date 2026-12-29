package util;

import jakarta.servlet.http.HttpSession;
import model.before.Buser;

import java.util.Random;

public class MyUtil {
    private static final String CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    private static final Random RANDOM = new Random();

    public static String getRandomStr(int length) {
        StringBuilder builder = new StringBuilder();
        for (int i = 0; i < length; i++) {
            builder.append(CHARS.charAt(RANDOM.nextInt(CHARS.length())));
        }
        return builder.toString();
    }

    public static Buser getBuserFromSession(HttpSession session) {
        Object buser = session.getAttribute("buser");
        return buser == null ? null : (Buser) buser;
    }
}
