package util;

import org.commonmark.Extension;
import org.commonmark.ext.gfm.tables.TablesExtension;
import org.commonmark.parser.Parser;
import org.commonmark.renderer.html.HtmlRenderer;

import java.util.List;

public class MarkdownUtil {
    private static final List<Extension> EXTENSIONS = List.of(TablesExtension.create());
    private static final Parser PARSER = Parser.builder().extensions(EXTENSIONS).build();
    private static final HtmlRenderer RENDERER = HtmlRenderer.builder()
            .extensions(EXTENSIONS)
            .escapeHtml(true)
            .build();

    public static String toHtml(String markdown) {
        if (markdown == null || markdown.trim().isEmpty()) {
            return "";
        }
        return RENDERER.render(PARSER.parse(markdown));
    }

    public static String plainText(String markdown) {
        if (markdown == null) {
            return "";
        }
        String text = markdown.replaceAll("(?s)```.*?```", " ");
        text = text.replaceAll("!\\[[^\\]]*\\]\\([^\\)]*\\)", " ");
        text = text.replaceAll("\\[([^\\]]*)\\]\\([^\\)]*\\)", "$1");
        text = text.replaceAll("(?m)^#{1,6}\\s*", "");
        text = text.replaceAll("[*_`>#\\-\\[\\]()!|]", " ");
        return text.replaceAll("\\s+", " ").trim();
    }

    public static String summary(String markdown) {
        String text = plainText(markdown);
        if (text.isEmpty()) {
            return "暂无摘要";
        }
        if (text.length() > 120) {
            return text.substring(0, 120) + "…";
        }
        return text;
    }

    public static int readingTime(String markdown) {
        int length = plainText(markdown).replaceAll("\\s+", "").length();
        if (length == 0) {
            return 1;
        }
        return Math.max(1, (length + 349) / 350);
    }
}
