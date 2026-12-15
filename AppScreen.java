package com.vpncraft.client.gui;

import com.vpncraft.data.AppDefinition;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.text.Text;

/**
 * Базовый экран открытого (разблокированного) приложения. Для демонстрации
 * показывает заглушку-ленту; реальные приложения-наследники (MuTubeScreen,
 * TelegaScreen и т.д.) переопределяют renderFeed/getFeedEntries.
 */
public class AppScreen extends Screen {

    protected final PhoneScreen parent;
    protected final AppDefinition app;

    public AppScreen(PhoneScreen parent, AppDefinition app) {
        super(Text.literal(app.displayName()));
        this.parent = parent;
        this.app = app;
    }

    @Override
    protected void init() {
        addDrawableChild(ButtonWidget.builder(Text.literal("< Назад"), b -> close())
                .dimensions(8, 8, 60, 20)
                .build());
    }

    @Override
    public void close() {
        this.client.setScreen(parent);
    }

    @Override
    public void render(DrawContext context, int mouseX, int mouseY, float delta) {
        context.fill(0, 0, width, height, 0xFF1A1A1A);
        super.render(context, mouseX, mouseY, delta);

        context.drawCenteredTextWithShadow(textRenderer, Text.literal(app.displayName()), width / 2, 40, 0xFFFFFF);
        context.drawCenteredTextWithShadow(textRenderer,
                Text.literal("(заглушка ленты — переопределите renderFeed в наследнике)"),
                width / 2, 60, 0xAAAAAA);

        renderFeed(context, mouseX, mouseY, delta);
    }

    /** Переопределяется под конкретное приложение (MuTube, Telega, ...). */
    protected void renderFeed(DrawContext context, int mouseX, int mouseY, float delta) {
    }

    @Override
    public boolean shouldPause() {
        return false;
    }
}
