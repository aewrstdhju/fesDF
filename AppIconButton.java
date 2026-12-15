package com.vpncraft.client.gui.widget;

import com.vpncraft.data.AppDefinition;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.text.Text;
import net.minecraft.util.Identifier;

/**
 * Иконка одного приложения на главном экране. Рисует текстуру
 * assets/vpncraft/textures/item/app_<id>.png (см. скрипт генерации иконок
 * в README) вместо плоского цвета; заблокированные приложения — тусклее,
 * с полупрозрачным оверлеем-замком, а не просто текстом.
 *
 * ВНИМАНИЕ: точная сигнатура DrawContext.drawTexture (аргументы, порядок,
 * необходимость RenderLayer) менялась в последних версиях Minecraft.
 * Ниже — "классический" вызов (Identifier, x, y, u, v, width, height,
 * textureWidth, textureHeight); для 26.3 сверьте актуальную сигнатуру
 * в маппингах Yarn и поправьте при необходимости.
 */
public class AppIconButton extends ButtonWidget {

    private final AppDefinition app;
    private final boolean unlocked;
    private final Identifier texture;

    public AppIconButton(int x, int y, int size, AppDefinition app, boolean unlocked, PressAction onPress) {
        super(x, y, size, size, Text.literal(app.displayName()), onPress, DEFAULT_NARRATION_SUPPLIER);
        this.app = app;
        this.unlocked = unlocked;
        this.texture = Identifier.of("vpncraft", "textures/item/app_" + app.id() + ".png");
    }

    @Override
    protected void renderWidget(DrawContext context, int mouseX, int mouseY, float delta) {
        // Фон под иконкой: лёгкая подложка, чтобы кнопка читалась на любом фоне
        int bg = unlocked ? 0x332B6CB0 : 0x55141414;
        context.fill(getX(), getY(), getX() + getWidth(), getY() + getHeight(), bg);

        int iconSize = getWidth() - 4;
        int ix = getX() + 2;
        int iy = getY() + 2;

        context.drawTexture(texture, ix, iy, 0, 0, iconSize, iconSize, 32, 32);

        if (!unlocked) {
            // Затемнение + замочек поверх иконки — показывает блокировку,
            // не пряча саму иконку приложения.
            context.fill(getX(), getY(), getX() + getWidth(), getY() + getHeight(), 0x99000000);
            context.drawText(
                    net.minecraft.client.MinecraftClient.getInstance().textRenderer,
                    Text.literal("🔒"),
                    getX() + getWidth() - 10,
                    getY() + 2,
                    0xFFFFFFFF,
                    true
            );
        }

        if (isHovered()) {
            context.fill(getX(), getY(), getX() + getWidth(), getY() + getHeight(), 0x33FFFFFF);
        }
    }

    public AppDefinition getApp() {
        return app;
    }
}
