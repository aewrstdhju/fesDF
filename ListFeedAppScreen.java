package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.AppScreen;
import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.text.Text;

/**
 * Общая база для приложений с простой вертикальной лентой записей
 * (видео, посты, треки, вакансии и т.д.). Каждое из 23 приложений
 * наследует этот класс и даёт свой список записей и префикс-иконку,
 * вместо одной общей заглушки.
 */
public abstract class ListFeedAppScreen extends AppScreen {

    public ListFeedAppScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    /** Строки ленты, сверху вниз (квесты/контент этого приложения). */
    protected abstract String[] entries();

    /** Короткий символ-иконка перед каждой записью (▶, ✉, ★...). */
    protected String entryPrefix() {
        return "•";
    }

    /** Подпись под заголовком — что это за приложение по смыслу. */
    protected String subtitle() {
        return "";
    }

    @Override
    protected void renderFeed(DrawContext context, int mouseX, int mouseY, float delta) {
        int y = 58;
        String sub = subtitle();
        if (!sub.isEmpty()) {
            context.drawCenteredTextWithShadow(textRenderer, Text.literal(sub), width / 2, y, 0x999999);
            y += 18;
        }

        for (String entry : entries()) {
            context.fill(20, y, width - 20, y + 26, 0xFF242424);
            context.drawTextWithShadow(textRenderer, Text.literal(entryPrefix() + " " + entry), 28, y + 9, 0xFFFFFF);
            y += 32;
        }
    }
}
