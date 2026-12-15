package com.vpncraft.client.gui;

import com.vpncraft.client.PhoneClientCache;
import com.vpncraft.client.gui.apps.*;
import com.vpncraft.client.gui.widget.AppIconButton;
import com.vpncraft.data.AppDefinition;
import com.vpncraft.data.AppRegistry;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.text.Text;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.function.BiFunction;

/**
 * Главный экран телефона: сетка иконок всех 23 приложений + почта/настройки,
 * статус батареи и активного VPN-слота сверху.
 */
public class PhoneScreen extends Screen {

    private static final int COLS = 5;
    private static final int ICON_SIZE = 40;
    private static final int GAP = 6;

    /** Фабрики конкретных экранов приложений, по id из AppRegistry. */
    private static final Map<String, BiFunction<PhoneScreen, AppDefinition, AppScreen>> APP_SCREENS = Map.ofEntries(
            Map.entry("mutube", MuTubeScreen::new),
            Map.entry("telega", TelegaScreen::new),
            Map.entry("cloudbox", CloudBoxScreen::new),
            Map.entry("instagrust", InstaGrustScreen::new),
            Map.entry("vatsapp", VatsAppScreen::new),
            Map.entry("toptok", TopTokScreen::new),
            Map.entry("chirper", ChirperScreen::new),
            Map.entry("facebloc", FaceBlokScreen::new),
            Map.entry("zvukify", ZvukifyScreen::new),
            Map.entry("flicknet", FlickNetScreen::new),
            Map.entry("threadit", ThreaditScreen::new),
            Map.entry("rabotin", RabotInScreen::new),
            Map.entry("pinboard", PinBoardScreen::new),
            Map.entry("snapghost", SnapGhostScreen::new),
            Map.entry("streamit", StreamItScreen::new),
            Map.entry("drivebox", DriveBoxScreen::new),
            Map.entry("viborok", ViborOkScreen::new),
            Map.entry("signull", SigNullScreen::new),
            Map.entry("behansbox", BehansBoxScreen::new),
            Map.entry("sredaread", SredaReadScreen::new),
            Map.entry("kursogo", KursoGoScreen::new),
            Map.entry("zvonok", ZvonOkScreen::new),
            Map.entry("hubgit", HubGitScreen::new)
    );

    private String toastText = null;
    private boolean toastSuccess = false;
    private int toastTicks = 0;

    public PhoneScreen() {
        super(Text.literal("Телефон"));
    }

    @Override
    protected void init() {
        super.init();
        rebuildIcons();
    }

    public void refreshFromCache() {
        clearChildren();
        rebuildIcons();
    }

    private void rebuildIcons() {
        List<AppDefinition> apps = new ArrayList<>(AppRegistry.all());
        int startX = (width - COLS * (ICON_SIZE + GAP)) / 2;
        int startY = 46;
        long clientTick = net.minecraft.client.MinecraftClient.getInstance().world != null
                ? net.minecraft.client.MinecraftClient.getInstance().world.getTime()
                : 0;

        for (int i = 0; i < apps.size(); i++) {
            AppDefinition app = apps.get(i);
            int col = i % COLS;
            int row = i / COLS;
            int x = startX + col * (ICON_SIZE + GAP);
            int y = startY + row * (ICON_SIZE + GAP);

            boolean unlocked = PhoneClientCache.isAppUnlocked(app.id(), clientTick);

            addDrawableChild(new AppIconButton(x, y, ICON_SIZE, app, unlocked, btn ->
                    openApp(app, unlocked)));
        }
    }

    private void openApp(AppDefinition app, boolean unlocked) {
        if (!unlocked) {
            this.client.setScreen(new LockedAppScreen(this, app));
            return;
        }

        BiFunction<PhoneScreen, AppDefinition, AppScreen> factory = APP_SCREENS.get(app.id());
        AppScreen screen = (factory != null) ? factory.apply(this, app) : new AppScreen(this, app);
        this.client.setScreen(screen);
    }

    public void showToast(boolean success, String message) {
        this.toastSuccess = success;
        this.toastText = message;
        this.toastTicks = 60; // ~3 секунды при 20 тиках/сек
    }

    @Override
    public void render(DrawContext context, int mouseX, int mouseY, float delta) {
        context.fill(0, 0, width, height, 0xC0101010);
        super.render(context, mouseX, mouseY, delta);

        context.drawTextWithShadow(textRenderer,
                Text.literal("SIM-коины: " + PhoneClientCache.simCoins),
                12, 12, 0xFFFFFF);

        context.drawTextWithShadow(textRenderer,
                Text.literal("Активных VPN-слотов: " + PhoneClientCache.slots.size() + "/" + PhoneClientCache.phoneLevel),
                12, 24, 0xFFFFFF);

        if (toastText != null && toastTicks > 0) {
            int color = toastSuccess ? 0xFF55FF55 : 0xFFFF5555;
            context.drawCenteredTextWithShadow(textRenderer, Text.literal(toastText), width / 2, height - 20, color);
            toastTicks--;
        }
    }

    @Override
    public boolean shouldPause() {
        return false;
    }
}
