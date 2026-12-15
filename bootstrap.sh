#!/usr/bin/env bash
#
# bootstrap.sh — воссоздаёт весь проект vpncraft (каркас Fabric-мода)
# в текущей папке. Вставлено одним файлом через 'Create new file' на GitHub,
# затем запускается в терминале (например, в GitHub Codespaces) командой:
#
#   bash bootstrap.sh
#
# После этого можно закоммитить результат обычным образом:
#
#   git add -A && git commit -m 'VPNCraft: каркас мода' && git push
#
set -euo pipefail

echo "==> Создаю структуру проекта vpncraft/"

mkdir -p "vpncraft"
cat > "vpncraft/README.md" << 'FILEEOF'
# VPNCraft — каркас Fabric-мода

Телефон-предмет с 23 вымышленными приложениями (аналоги реальных сервисов под
другими именами: MuTube, Telega, OblakoBox и т.д.). 21 из них "заблокированы"
и открываются только через игровой VPN-слот (1 слот = 1 приложение за раз),
2 всегда свободны. Полная механика, список всех 23 приложений, квесты по
категориям и баланс экономики — в дизайн-документе, который был отдан
отдельно.

Это **демонстрационный каркас**, а не готовый к релизу мод, но на этот раз
доведён до конца-в-конец по всем 23 приложениям: у каждого свой экран с
собственной лентой контента (а не общая заглушка), плюс более детализированные
процедурные иконки вместо плоских квадратов.

## Важные ограничения, о которых нужно знать

1. **Версия Minecraft 26.3 вышла позже среза моих знаний (январь 2026).**
   Я не мог проверить актуальные номера сборок Yarn-маппингов, Fabric Loader
   и Fabric API, а также не мог убедиться, что сигнатуры API (`PersistentState`,
   `ItemStack`/компоненты, `appendTooltip`, `DrawContext.drawTexture`, формат
   JSON рецептов) не изменились между версиями. В коде оставлены комментарии
   `ВАЖНО:` в местах, где это особенно вероятно (`PhoneDataState.java`,
   `VpnCardItem.java`, `AppIconButton.java`).
2. **Сборку в этой песочнице я не запускал.** Для Bash-инструмента здесь
   отключён сетевой доступ к серверам Mojang/Fabric, а Gradle/Loom обязательно
   скачивает оттуда Minecraft, маппинги и Fabric API при первой сборке —
   без сети `./gradlew build` гарантированно упадёт прямо здесь. Соберите
   проект на своей машине с обычным интернетом.
3. **Иконки — процедурно сгенерированные плейсхолдеры** (32×32 PNG: скруглённый
   фон своего цвета под категорию + белый глиф-символ + лёгкий блик), без
   логотипов реальных сервисов. Детальнее прежних плоских квадратов, но всё
   равно не финальный арт — замените на свои текстуры при желании.
   Скрипт генерации — в истории чата (Python + Pillow), при необходимости
   попросите его снова, чтобы перегенерировать с другими цветами/глифами.
4. **Все 23 экрана приложений реализованы** через общую базу
   `client/gui/apps/ListFeedAppScreen` — у каждого своя лента (4 записи,
   свой префикс-иконка, свой текст), не просто общая заглушка.

## Как собрать

```bash
./gradlew build
```
(или `gradle build`, если не генерировали wrapper). Готовый джар — в
`build/libs/vpncraft-0.1.0.jar`, положить в `mods/` рядом с Fabric Loader и
Fabric API нужной версии.

## Структура

- `item/` — PhoneItem, VpnCardItem, регистрация предметов.
- `data/` — AppRegistry (список 23 приложений, 21 заблокировано / 2 свободны),
  AppCategory (11 категорий для группировки квестов и Flex-VPN-карт),
  PhoneState/PhoneDataState (баланс SIM-коинов и активные VPN-слоты,
  сохраняются в мире), VpnTier (пробный/стандартный/премиум/групповой).
- `network/` — пакеты клиент↔сервер: запрос состояния, синхронизация,
  активация VPN-карты.
- `client/gui/` — PhoneScreen (главный экран, сетка 5×5 иконок),
  AppScreen (база для приложения), LockedAppScreen (экран "доступ ограничен"),
  `apps/ListFeedAppScreen` — общая база ленты, `apps/*Screen` — все 23
  конкретных приложения (MuTubeScreen, TelegaScreen, ... HubGitScreen),
  подключены через `PhoneScreen.APP_SCREENS`.

## Что доделать для полной игры

- Реальные квесты (не просто текст в ленте) — привязать записи к игровым
  событиям/наградам, как описано в разделе "Квесты по категориям" документа.
- Рецепты и NPC для Flex-VPN-карт по категориям (см. "Баланс VPN" в документе).
- Апгрейд телефона до 2 уровня (второй независимый VPN-слот).
- Финальные (не процедурные) иконки/текстуры под свой арт-стиль.
FILEEOF

mkdir -p "vpncraft"
cat > "vpncraft/build.gradle" << 'FILEEOF'
plugins {
    id 'fabric-loom' version '1.9-SNAPSHOT'
    id 'maven-publish'
}

version = project.mod_version
group = project.maven_group

repositories {
    // Для будущих зависимостей (например, Cardinal Components API)
    maven { url = "https://maven.shedaniel.me/" }
    maven { url = "https://maven.terraformersmc.com/releases/" }
}

loom {
    splitEnvironmentSourceSets()

    mods {
        "vpncraft" {
            sourceSet sourceSets.main
            sourceSet sourceSets.client
        }
    }
}

dependencies {
    minecraft "com.mojang:minecraft:${project.minecraft_version}"
    mappings "net.fabricmc:yarn:${project.yarn_mappings}:v2"
    modImplementation "net.fabricmc:fabric-loader:${project.loader_version}"
    modImplementation "net.fabricmc.fabric-api:fabric-api:${project.fabric_version}"
}

processResources {
    inputs.property "version", project.version

    filesMatching("fabric.mod.json") {
        expand "version": project.version
    }
}

tasks.withType(JavaCompile).configureEach {
    it.options.release = 21
}

java {
    withSourcesJar()
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
}

jar {
    from("LICENSE") {
        rename { "${it}_${project.base.archivesName.get()}" }
    }
}
FILEEOF

mkdir -p "vpncraft"
cat > "vpncraft/gradle.properties" << 'FILEEOF'
# Основные версии сборки.
org.gradle.jvmargs=-Xmx2G
org.gradle.parallel=true

# ВАЖНО: версия 26.3 вышла позже моего среза знаний (январь 2026), поэтому
# точные номера сборки Yarn/Loader/Fabric API ниже — ПЛЕЙСХОЛДЕРЫ.
# Перед первой сборкой зайдите на https://fabricmc.net/develop/ и подставьте
# актуальные значения для Minecraft 26.3 (или той версии, под которую реально
# собираете мод).
minecraft_version=26.3
yarn_mappings=26.3+build.1
loader_version=0.16.10

# Mod Properties
mod_version=0.1.0
maven_group=com.vpncraft
archives_base_name=vpncraft

# Dependencies
fabric_version=0.100.0+26.3
FILEEOF

mkdir -p "vpncraft"
cat > "vpncraft/settings.gradle" << 'FILEEOF'
pluginManagement {
    repositories {
        maven {
            name = "Fabric"
            url = "https://maven.fabricmc.net/"
        }
        mavenCentral()
        gradlePluginPortal()
    }
}

rootProject.name = "vpncraft"
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client"
cat > "vpncraft/src/client/java/com/vpncraft/client/PhoneClientCache.java" << 'FILEEOF'
package com.vpncraft.client;

import com.vpncraft.network.VpnPackets;

import java.util.List;

/**
 * Клиентский кэш состояния телефона — обновляется пакетами с сервера,
 * читается открытым PhoneScreen.
 */
public final class PhoneClientCache {

    public static int simCoins = 0;
    public static int phoneLevel = 1;
    public static List<VpnPackets.SlotData> slots = List.of();
    public static String lastMessage = "";

    private PhoneClientCache() {}

    public static void update(VpnPackets.SyncStatePayload payload) {
        simCoins = payload.simCoins();
        phoneLevel = payload.phoneLevel();
        slots = payload.slots();
        PhoneClientHandler.onStateUpdated();
    }

    public static void onVpnResult(VpnPackets.VpnResultPayload payload) {
        lastMessage = payload.message();
        PhoneClientHandler.onVpnResult(payload.success(), payload.message());
    }

    public static boolean isAppUnlocked(String appId, long currentClientTick) {
        if (!com.vpncraft.data.AppRegistry.isBlocked(appId)) return true;
        return slots.stream().anyMatch(s -> s.appId().equals(appId) && s.expiresAtTick() > currentClientTick);
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client"
cat > "vpncraft/src/client/java/com/vpncraft/client/PhoneClientHandler.java" << 'FILEEOF'
package com.vpncraft.client;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.network.VpnPackets;
import net.fabricmc.fabric.api.client.networking.v1.ClientPlayNetworking;
import net.minecraft.client.MinecraftClient;

/** Точка входа для открытия GUI телефона и реакций на ответы сервера. */
public final class PhoneClientHandler {

    private PhoneClientHandler() {}

    public static void openPhoneScreen() {
        MinecraftClient client = MinecraftClient.getInstance();
        ClientPlayNetworking.send(new VpnPackets.RequestStatePayload());
        client.setScreen(new PhoneScreen());
    }

    public static void onStateUpdated() {
        if (MinecraftClient.getInstance().currentScreen instanceof PhoneScreen screen) {
            screen.refreshFromCache();
        }
    }

    public static void onVpnResult(boolean success, String message) {
        if (MinecraftClient.getInstance().currentScreen instanceof PhoneScreen screen) {
            screen.showToast(success, message);
        }
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client"
cat > "vpncraft/src/client/java/com/vpncraft/client/VPNCraftClient.java" << 'FILEEOF'
package com.vpncraft.client;

import com.vpncraft.network.VpnPackets;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.networking.v1.ClientPlayNetworking;

public class VPNCraftClient implements ClientModInitializer {

    @Override
    public void onInitializeClient() {
        ClientPlayNetworking.registerGlobalReceiver(VpnPackets.SyncStatePayload.ID, (payload, context) ->
                context.client().execute(() -> PhoneClientCache.update(payload)));

        ClientPlayNetworking.registerGlobalReceiver(VpnPackets.VpnResultPayload.ID, (payload, context) ->
                context.client().execute(() -> PhoneClientCache.onVpnResult(payload)));
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/AppScreen.java" << 'FILEEOF'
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
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/LockedAppScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui;

import com.vpncraft.data.AppDefinition;
import com.vpncraft.item.ModItems;
import com.vpncraft.item.VpnCardItem;
import com.vpncraft.network.VpnPackets;
import net.fabricmc.fabric.api.client.networking.v1.ClientPlayNetworking;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.item.ItemStack;
import net.minecraft.text.Text;

/**
 * Экран "Доступ ограничен" — показывается при клике на заблокированное
 * приложение. Ищет VPN-карту в инвентаре игрока и предлагает подключить.
 */
public class LockedAppScreen extends Screen {

    private final PhoneScreen parent;
    private final AppDefinition app;

    public LockedAppScreen(PhoneScreen parent, AppDefinition app) {
        super(Text.literal("Доступ ограничен"));
        this.parent = parent;
        this.app = app;
    }

    @Override
    protected void init() {
        addDrawableChild(ButtonWidget.builder(Text.literal("< Назад"), b -> close())
                .dimensions(8, 8, 60, 20)
                .build());

        int cardSlot = findVpnCardSlot();
        boolean hasCard = cardSlot >= 0;

        ButtonWidget connectBtn = ButtonWidget.builder(
                        hasCard ? Text.literal("Подключить VPN") : Text.literal("Нет VPN-карты"),
                        b -> {
                            if (cardSlot >= 0) {
                                ClientPlayNetworking.send(new VpnPackets.ActivateVpnPayload(app.id(), cardSlot));
                            }
                        })
                .dimensions(width / 2 - 70, height / 2 + 20, 140, 20)
                .build();
        connectBtn.active = hasCard;
        addDrawableChild(connectBtn);
    }

    private int findVpnCardSlot() {
        var inventory = this.client.player.getInventory();
        for (int i = 0; i < inventory.size(); i++) {
            ItemStack stack = inventory.getStack(i);
            if (stack.getItem() == ModItems.VPN_CARD) {
                return i;
            }
        }
        return -1;
    }

    @Override
    public void close() {
        this.client.setScreen(parent);
    }

    @Override
    public void render(DrawContext context, int mouseX, int mouseY, float delta) {
        context.fill(0, 0, width, height, 0xFF1A1A1A);
        super.render(context, mouseX, mouseY, delta);

        context.drawCenteredTextWithShadow(textRenderer,
                Text.literal(app.displayName() + " заблокирован"),
                width / 2, height / 2 - 30, 0xFFAA55);
        context.drawCenteredTextWithShadow(textRenderer,
                Text.literal("Нужен активный VPN-слот на это приложение"),
                width / 2, height / 2 - 14, 0xCCCCCC);
    }

    @Override
    public boolean shouldPause() {
        return false;
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/PhoneScreen.java" << 'FILEEOF'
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
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/BehansBoxScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Портфолио: галерея построек других игроков, заказы на дизайн. */
public class BehansBoxScreen extends ListFeedAppScreen {

    public BehansBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Портфолио построек, заказы на дизайн";
    }

    @Override
    protected String entryPrefix() {
        return "🎨";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Портфолио 'АрхитекторMax' — 18 проектов",
                "Заказ: спроектировать фасад таверны (25 монет)",
                "Конкурс порталов — приём работ до пятницы",
                "Разместить свою постройку в портфолио"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ChirperScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Микроблог: лента новостей сервера, бот-инфлюенсеры. */
public class ChirperScreen extends ListFeedAppScreen {

    public ChirperScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Новости сервера";
    }

    @Override
    protected String entryPrefix() {
        return "🐦";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "@admin_server: сегодня в 19:00 рейд на босса",
                "@fermer_42: подсказка — тыквы растут быстрее у воды",
                "@stroitel_bot: конкурс построек, приз 100 монет",
                "Тренд: #заброшенныйшахтёр"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/CloudBoxScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Облачное хранилище: бэкап инвентаря и координат. */
public class CloudBoxScreen extends ListFeedAppScreen {

    public CloudBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Бэкапы инвентаря и координат";
    }

    @Override
    protected String entryPrefix() {
        return "☁";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Бэкап инвентаря — вчера, 21:14",
                "Координаты базы 'Шахта' сохранены",
                "Координаты базы 'Ферма' сохранены",
                "Восстановить последний бэкап"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/DriveBoxScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Общий доступ к картам баз союзников. */
public class DriveBoxScreen extends ListFeedAppScreen {

    public DriveBoxScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Общие карты баз союзников";
    }

    @Override
    protected String entryPrefix() {
        return "🗂";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Карта базы клана 'Северный форпост'",
                "Карта общего склада ресурсов",
                "План подземного метро между базами",
                "Загрузить новую карту"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/FaceBlokScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Соцсеть: группы по интересам, барахолка предметов. */
public class FaceBlokScreen extends ListFeedAppScreen {

    public FaceBlokScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Группы и барахолка";
    }

    @Override
    protected String entryPrefix() {
        return "👥";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Группа 'Фермеры сервера' — 230 участников",
                "Барахолка: меняю 10 алмазов на незерит",
                "Группа 'Строители' — обсуждение темы недели",
                "Объявление: продаю зачарованную книгу"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/FlickNetScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Сериалы-лорбук: подсказки к сюжетным квестам. */
public class FlickNetScreen extends ListFeedAppScreen {

    public FlickNetScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Сериалы-лорбук";
    }

    @Override
    protected String entryPrefix() {
        return "🎞";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "'Падение Края' — сезон 1, серия 3",
                "'Хроники Нижнего мира' — новая серия",
                "'Последний крафтер' — финал сезона",
                "Документалка: 'Тайны старых шахт'"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/HubGitScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Свободное приложение: открытые редстоун-чертежи сообщества. */
public class HubGitScreen extends ListFeedAppScreen {

    public HubGitScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Открытые чертежи (всегда доступно)";
    }

    @Override
    protected String entryPrefix() {
        return "⌨";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "redstone/auto-sorter — 340 звёзд",
                "farms/golem-farm-v2 — 212 звёзд",
                "builds/medieval-castle-schematic — 189 звёзд",
                "Опубликовать свою схему"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/InstaGrustScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Фотолента: скриншоты построек, лайки = репутация. */
public class InstaGrustScreen extends ListFeedAppScreen {

    public InstaGrustScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Фото построек, лайки = репутация";
    }

    @Override
    protected String entryPrefix() {
        return "📷";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Ваш замок — 128 лайков",
                "Ферма 'Золотой урожай' — 64 лайка",
                "Подземная база — 302 лайка",
                "Новый пост: ферма зельеварения"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/KursoGoScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Курсы, дающие временные бонусы к навыкам. */
public class KursoGoScreen extends ListFeedAppScreen {

    public KursoGoScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Курсы — временные бонусы к навыкам";
    }

    @Override
    protected String entryPrefix() {
        return "🎓";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Курс 'Скоростная добыча' — +15% к скорости ломания",
                "Курс 'Эффективное земледелие' — +10% к урожаю",
                "Курс 'Боевые тактики' — +5% к урону на 1 час",
                "Сертификат получен: 'Мастер редстоуна'"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ListFeedAppScreen.java" << 'FILEEOF'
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
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/MuTubeScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Видео-лента: туториалы и лор-ролики, дают подсказки по крафту/квестам. */
public class MuTubeScreen extends ListFeedAppScreen {

    public MuTubeScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Видео и туториалы";
    }

    @Override
    protected String entryPrefix() {
        return "▶";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Как построить ферму голема за 10 минут",
                "ТОП-5 схем редстоуна для новичков",
                "Разбор нового обновления сервера",
                "Прохождение данжа 'Заброшенный шахтёр'"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/PinBoardScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Доски идей: схемы построек и рецептов. */
public class PinBoardScreen extends ListFeedAppScreen {

    public PinBoardScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Схемы построек и рецептов";
    }

    @Override
    protected String entryPrefix() {
        return "📌";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Доска 'Средневековый замок'",
                "Доска 'Компактные фермы'",
                "Доска 'Редстоун-механизмы'",
                "Сохранённая схема: автоматическая сортировка"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/RabotInScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Доска вакансий/контрактов на зарплату (SIM-коины). */
public class RabotInScreen extends ListFeedAppScreen {

    public RabotInScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Контракты на SIM-коины";
    }

    @Override
    protected String entryPrefix() {
        return "💼";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Контракт: построить мост (20 монет)",
                "Контракт: добыть 64 железа (15 монет)",
                "Контракт: расчистить территорию (10 монет)",
                "Вакансия: охранник каравана (30 монет)"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/SigNullScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Зашифрованные подсказки тайных обществ — нужно "расшифровать" текст. */
public class SigNullScreen extends ListFeedAppScreen {

    public SigNullScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Зашифрованные сообщения тайного общества";
    }

    @Override
    protected String entryPrefix() {
        return "🔐";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "⣏⠃⠗⠁⠞⠀ ⠺⠁⠊⠞⠎ ⠁⠞ ⠍⠊⠙⠝⠊⠛⠓⠞ (нажмите, чтобы расшифровать)",
                "Пароль дня: 'изумрудный закат'",
                "Встреча общества — заброшенная башня, полночь",
                "Новый участник одобрен: @strannik99"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/SnapGhostScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Одноразовые подсказки к тайникам (исчезают после прочтения). */
public class SnapGhostScreen extends ListFeedAppScreen {

    public SnapGhostScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Исчезающие подсказки к тайникам";
    }

    @Override
    protected String entryPrefix() {
        return "👻";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Тайник у старого дуба — просмотр исчезнет через 10 сек",
                "Клад в заброшенной шахте, сектор 7",
                "Сундук под водопадом на севере",
                "Секретный проход за водопадом"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/SredaReadScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Длинные гайды и лор-статьи от NPC-авторов. */
public class SredaReadScreen extends ListFeedAppScreen {

    public SredaReadScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Гайды и лор-статьи";
    }

    @Override
    protected String entryPrefix() {
        return "📖";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "'История древних цивилизаций пустыни' — 12 мин",
                "'Полный гайд по зачарованиям' — 8 мин",
                "'Как выжить в первую ночь: взгляд ветерана' — 5 мин",
                "'Забытые руины: что они скрывают' — 15 мин"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/StreamItScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Live-трансляции боссов; донаты = валюта (пассивный доход при просмотре). */
public class StreamItScreen extends ListFeedAppScreen {

    public StreamItScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Стримы боссов — донаты в SIM-коины";
    }

    @Override
    protected String entryPrefix() {
        return "🔴";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "LIVE: Эндер-дракон — 340 зрителей",
                "LIVE: Иссушитель в арене — 212 зрителей",
                "Запись: рейд на крепость незера",
                "Расписание: PvP-турнир в субботу"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/TelegaScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: чат с NPC и каналы с квестами. */
public class TelegaScreen extends ListFeedAppScreen {

    public TelegaScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Чаты и каналы с квестами";
    }

    @Override
    protected String entryPrefix() {
        return "✉";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Канал 'Новости сервера' — 3 непрочитанных",
                "Торговец Фёдор: 'Нужна помощь с грузом'",
                "Клан 'Северный форпост' — сбор в 20:00",
                "Бот-помощник: подсказка к текущему квесту"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ThreaditScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Форум: гайды игроков, голосования сообщества. */
public class ThreaditScreen extends ListFeedAppScreen {

    public ThreaditScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Гайды и голосования";
    }

    @Override
    protected String entryPrefix() {
        return "🗒";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Гайд: 'Полное прохождение данжа за 20 минут'",
                "Голосование: что строить дальше на спавне?",
                "Тред: лучшие комбинации зачарований",
                "AMA с лидером топ-клана сервера"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/TopTokScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Короткие видео с мини-испытаниями на награду. */
public class TopTokScreen extends ListFeedAppScreen {

    public TopTokScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Испытания на скорость и награду";
    }

    @Override
    protected String entryPrefix() {
        return "🎬";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Испытание: сруби дерево за 15 сек",
                "Испытание: паркур через 10 блоков лавы",
                "Испытание: найди 5 алмазов за 3 минуты",
                "Тренд недели: 'Самый странный дом'"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/VatsAppScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: переписка с торговцами, групповые чаты кланов. */
public class VatsAppScreen extends ListFeedAppScreen {

    public VatsAppScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Торговцы и групповые чаты";
    }

    @Override
    protected String entryPrefix() {
        return "💬";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Группа 'Союзники' — 12 сообщений",
                "Торговец Мария: 'Есть алмазы на обмен'",
                "Кузнец Олег: заказ готов",
                "Групповой звонок начался"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ViborOkScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Мессенджер: голосовые NPC-сообщения, звонки-квесты. */
public class ViborOkScreen extends ListFeedAppScreen {

    public ViborOkScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Голосовые сообщения и звонки-квесты";
    }

    @Override
    protected String entryPrefix() {
        return "🎙";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Голосовое от старосты деревни (0:42)",
                "Пропущенный звонок: Кузнец Олег",
                "Голосовое: координаты засады мобов",
                "Позвонить торговцу-страннику"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ZvonOkScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Свободное приложение: созвоны-контракты с NPC-работодателями. */
public class ZvonOkScreen extends ListFeedAppScreen {

    public ZvonOkScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Видеозвонки с работодателями (всегда доступно)";
    }

    @Override
    protected String entryPrefix() {
        return "📹";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Созвон: собеседование на контракт 'Строитель'",
                "Созвон: инструктаж по добыче на шахте",
                "Запланированный звонок с главой гильдии",
                "Групповой созвон клана — через 10 мин"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/apps"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/apps/ZvukifyScreen.java" << 'FILEEOF'
package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Музыка: плейлисты, баффы от музыки у костра. */
public class ZvukifyScreen extends ListFeedAppScreen {

    public ZvukifyScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Плейлисты — баффы у костра";
    }

    @Override
    protected String entryPrefix() {
        return "🎵";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Плейлист 'Шахтёрский бит' — +5% скорости добычи",
                "Плейлист 'Спокойная ночь' — ускоренная регенерация",
                "Плейлист 'Бой с боссом' — +10% к урону",
                "Радио 'Деревенское FM' — звук жителей"
        };
    }
}
FILEEOF

mkdir -p "vpncraft/src/client/java/com/vpncraft/client/gui/widget"
cat > "vpncraft/src/client/java/com/vpncraft/client/gui/widget/AppIconButton.java" << 'FILEEOF'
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
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft"
cat > "vpncraft/src/main/java/com/vpncraft/VPNCraftMod.java" << 'FILEEOF'
package com.vpncraft;

import com.vpncraft.item.ModItems;
import com.vpncraft.network.VpnPackets;
import net.fabricmc.api.ModInitializer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class VPNCraftMod implements ModInitializer {

    public static final String MOD_ID = "vpncraft";
    public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitialize() {
        LOGGER.info("VPNCraft: инициализация (18 приложений, VPN на 1 слот)");

        ModItems.initialize();
        VpnPackets.registerCommon();
        VpnPackets.registerServerHandlers();
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/AppCategory.java" << 'FILEEOF'
package com.vpncraft.data;

/**
 * 9 категорий, на которые делятся 23 приложения телефона.
 * Используется и для группировки VPN-карт (см. VpnTier.scope / Flex-карты
 * в дизайн-документе): одна Flex-карта открывает любое приложение СВОЕЙ
 * категории.
 */
public enum AppCategory {
    VIDEO,
    MESSENGER,
    CLOUD,
    PHOTO,
    SHORT_VIDEO,
    MICROBLOG_FORUM,
    SOCIAL_PORTFOLIO,
    MUSIC,
    WORK_LEARNING,
    IDEAS,
    STREAMING,
    CALLS,
    CODE
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/AppDefinition.java" << 'FILEEOF'
package com.vpncraft.data;

/**
 * Описание одного из 18 вымышленных приложений. Все названия и сервисы
 * придуманы для игры и не являются настоящими продуктами.
 */
public record AppDefinition(
        String id,            // "mutube"
        String displayName,   // "MuTube"
        AppCategory category,
        boolean blockedByDefault
) {
    public static AppDefinition blocked(String id, String name, AppCategory category) {
        return new AppDefinition(id, name, category, true);
    }

    public static AppDefinition free(String id, String name, AppCategory category) {
        return new AppDefinition(id, name, category, false);
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/AppRegistry.java" << 'FILEEOF'
package com.vpncraft.data;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Collection;

/**
 * Единый реестр всех 23 приложений телефона.
 * 21 заблокировано по умолчанию (нужен VPN-слот), 2 свободны.
 */
public final class AppRegistry {

    private static final Map<String, AppDefinition> APPS = new LinkedHashMap<>();

    static {
        register(AppDefinition.blocked("mutube", "MuTube", AppCategory.VIDEO));
        register(AppDefinition.blocked("telega", "Telega", AppCategory.MESSENGER));
        register(AppDefinition.blocked("cloudbox", "OblakoBox", AppCategory.CLOUD));
        register(AppDefinition.blocked("instagrust", "InstaGrust", AppCategory.PHOTO));
        register(AppDefinition.blocked("vatsapp", "VatsApp", AppCategory.MESSENGER));
        register(AppDefinition.blocked("toptok", "TopTok", AppCategory.SHORT_VIDEO));
        register(AppDefinition.blocked("chirper", "Chirper", AppCategory.MICROBLOG_FORUM));
        register(AppDefinition.blocked("facebloc", "FaceBlok", AppCategory.SOCIAL_PORTFOLIO));
        register(AppDefinition.blocked("zvukify", "Zvukify", AppCategory.MUSIC));
        register(AppDefinition.blocked("flicknet", "FlickNet", AppCategory.VIDEO));
        register(AppDefinition.blocked("threadit", "Threadit", AppCategory.MICROBLOG_FORUM));
        register(AppDefinition.blocked("rabotin", "RabotIn", AppCategory.WORK_LEARNING));
        register(AppDefinition.blocked("pinboard", "PinBoard", AppCategory.IDEAS));
        register(AppDefinition.blocked("snapghost", "SnapGhost", AppCategory.PHOTO));
        register(AppDefinition.blocked("streamit", "StreamIt", AppCategory.STREAMING));
        register(AppDefinition.blocked("drivebox", "DriveBox", AppCategory.CLOUD));

        // Новые 5 приложений (добавлены, чтобы довести список до 23).
        register(AppDefinition.blocked("viborok", "ViborOk", AppCategory.MESSENGER));
        register(AppDefinition.blocked("signull", "SigNull", AppCategory.MESSENGER));
        register(AppDefinition.blocked("behansbox", "BehansBox", AppCategory.SOCIAL_PORTFOLIO));
        register(AppDefinition.blocked("sredaread", "SredaRead", AppCategory.MICROBLOG_FORUM));
        register(AppDefinition.blocked("kursogo", "KursoGo", AppCategory.WORK_LEARNING));

        // Свободные приложения — доступны без VPN с самого начала игры.
        register(AppDefinition.free("zvonok", "ZvonOk", AppCategory.CALLS));
        register(AppDefinition.free("hubgit", "HubGit", AppCategory.CODE));
    }

    private AppRegistry() {}

    private static void register(AppDefinition def) {
        APPS.put(def.id(), def);
    }

    public static AppDefinition get(String id) {
        return APPS.get(id);
    }

    public static Collection<AppDefinition> all() {
        return APPS.values();
    }

    public static boolean isBlocked(String id) {
        AppDefinition def = APPS.get(id);
        return def != null && def.blockedByDefault();
    }

    /** Сколько приложений заблокировано/свободно — для статистики UI и балансировки. */
    public static long blockedCount() {
        return APPS.values().stream().filter(AppDefinition::blockedByDefault).count();
    }

    public static long freeCount() {
        return APPS.size() - blockedCount();
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/PhoneDataState.java" << 'FILEEOF'
package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;
import net.minecraft.nbt.NbtList;
import net.minecraft.server.world.ServerWorld;
import net.minecraft.world.PersistentState;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * Хранилище PhoneState для всех игроков мира, сохраняется в level.dat-поддиректории.
 *
 * ВНИМАНИЕ: точная сигнатура PersistentState (Type<T>, Codec и т.д.) менялась
 * между версиями Minecraft. Этот файл написан по API модели "старого стиля"
 * (ручная сериализация в NbtCompound через getPersistentStateManager().getOrCreate(...)).
 * Для MC 26.3 (версия вышла после среза моих знаний, январь 2026) сверьтесь
 * с актуальным API PersistentState в маппингах Yarn и поправьте регистрацию
 * при необходимости — сама логика (Map<UUID, PhoneState>) не изменится.
 */
public class PhoneDataState extends PersistentState {

    private static final String KEY = "vpncraft_phone_data";

    private final Map<UUID, PhoneState> playerStates = new HashMap<>();

    public static PhoneDataState get(ServerWorld world) {
        return world.getPersistentStateManager().getOrCreate(
                new Type<>(PhoneDataState::new, PhoneDataState::createFromNbt, null),
                KEY
        );
    }

    public PhoneState getOrCreate(UUID playerId) {
        return playerStates.computeIfAbsent(playerId, id -> new PhoneState());
    }

    public void markDirtyFor(UUID playerId) {
        markDirty();
    }

    private static PhoneDataState createFromNbt(NbtCompound tag) {
        PhoneDataState state = new PhoneDataState();
        NbtList players = tag.getList("players", NbtCompound.COMPOUND_TYPE);
        for (int i = 0; i < players.size(); i++) {
            NbtCompound entry = players.getCompound(i);
            UUID id = entry.getUuid("id");
            state.playerStates.put(id, PhoneState.fromNbt(entry.getCompound("state")));
        }
        return state;
    }

    @Override
    public NbtCompound writeNbt(NbtCompound tag) {
        NbtList players = new NbtList();
        for (Map.Entry<UUID, PhoneState> entry : playerStates.entrySet()) {
            NbtCompound wrapper = new NbtCompound();
            wrapper.putUuid("id", entry.getKey());
            wrapper.put("state", entry.getValue().toNbt());
            players.add(wrapper);
        }
        tag.put("players", players);
        return tag;
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/PhoneState.java" << 'FILEEOF'
package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;
import net.minecraft.nbt.NbtList;

import java.util.ArrayList;
import java.util.List;

/**
 * Данные телефона одного игрока: баланс SIM-коинов, активные VPN-слоты
 * и уровень телефона (сколько слотов максимум можно держать активными).
 */
public final class PhoneState {

    public int simCoins = 0;
    public int phoneLevel = 1; // 1 = один слот, 2 = два независимых слота
    public final List<VpnSlot> activeSlots = new ArrayList<>();

    public int maxSlots() {
        return phoneLevel >= 2 ? 2 : 1;
    }

    public boolean hasFreeSlot(long currentTick) {
        purgeExpired(currentTick);
        return activeSlots.size() < maxSlots();
    }

    public void purgeExpired(long currentTick) {
        activeSlots.removeIf(slot -> !slot.isActive(currentTick));
    }

    public boolean isAppUnlocked(String appId, long currentTick) {
        if (!AppRegistry.isBlocked(appId)) {
            return true; // свободное приложение, VPN не нужен
        }
        purgeExpired(currentTick);
        return activeSlots.stream().anyMatch(s -> s.appId.equals(appId));
    }

    /** Пытается открыть VPN-слот на указанное приложение. */
    public boolean tryActivateVpn(String appId, VpnTier tier, long currentTick) {
        if (simCoins < tier.price) return false;
        if (!hasFreeSlot(currentTick)) return false;

        simCoins -= tier.price;
        activeSlots.add(new VpnSlot(appId, tier, currentTick + tier.durationTicks));
        return true;
    }

    public NbtCompound toNbt() {
        NbtCompound nbt = new NbtCompound();
        nbt.putInt("simCoins", simCoins);
        nbt.putInt("phoneLevel", phoneLevel);
        NbtList slots = new NbtList();
        for (VpnSlot slot : activeSlots) {
            slots.add(slot.toNbt());
        }
        nbt.put("slots", slots);
        return nbt;
    }

    public static PhoneState fromNbt(NbtCompound nbt) {
        PhoneState state = new PhoneState();
        state.simCoins = nbt.getInt("simCoins");
        state.phoneLevel = Math.max(1, nbt.getInt("phoneLevel"));
        NbtList slots = nbt.getList("slots", NbtCompound.COMPOUND_TYPE);
        for (int i = 0; i < slots.size(); i++) {
            state.activeSlots.add(VpnSlot.fromNbt(slots.getCompound(i)));
        }
        return state;
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/VpnSlot.java" << 'FILEEOF'
package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;

/** Один активный VPN-слот: какое приложение открыто и когда это закончится. */
public final class VpnSlot {
    public String appId;
    public VpnTier tier;
    public long expiresAtTick;

    public VpnSlot(String appId, VpnTier tier, long expiresAtTick) {
        this.appId = appId;
        this.tier = tier;
        this.expiresAtTick = expiresAtTick;
    }

    public boolean isActive(long currentTick) {
        return currentTick < expiresAtTick;
    }

    public NbtCompound toNbt() {
        NbtCompound nbt = new NbtCompound();
        nbt.putString("appId", appId);
        nbt.putString("tier", tier.name());
        nbt.putLong("expiresAtTick", expiresAtTick);
        return nbt;
    }

    public static VpnSlot fromNbt(NbtCompound nbt) {
        return new VpnSlot(
                nbt.getString("appId"),
                VpnTier.valueOf(nbt.getString("tier")),
                nbt.getLong("expiresAtTick")
        );
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/data"
cat > "vpncraft/src/main/java/com/vpncraft/data/VpnTier.java" << 'FILEEOF'
package com.vpncraft.data;

/**
 * Типы VPN-подписок. Каждая даёт доступ ровно к ОДНОМУ приложению из слота
 * на ограниченное время (в игровых тиках), затем слот автоматически гаснет.
 */
public enum VpnTier {
    TRIAL("Пробный", 20 * 60 * 5, 10),      // 5 игровых минут, 10 монет
    STANDARD("Стандартный", 20 * 60 * 20, 30), // 20 минут, 30 монет
    PREMIUM("Премиум", 20 * 60 * 60, 80),      // 60 минут, 80 монет
    GROUP("Групповой", 20 * 60 * 20, 50);      // 20 минут на группу, 50 монет

    public final String displayName;
    public final int durationTicks;
    public final int price;

    VpnTier(String displayName, int durationTicks, int price) {
        this.displayName = displayName;
        this.durationTicks = durationTicks;
        this.price = price;
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/item"
cat > "vpncraft/src/main/java/com/vpncraft/item/ModItems.java" << 'FILEEOF'
package com.vpncraft.item;

import net.fabricmc.fabric.api.item.v1.FabricItemSettings;
import net.minecraft.item.Item;
import net.minecraft.item.ItemGroup;
import net.minecraft.item.ItemGroups;
import net.minecraft.registry.Registries;
import net.minecraft.registry.Registry;
import net.minecraft.util.Identifier;

/**
 * Регистрация предметов мода. Как и везде в проекте: точные имена классов
 * реестра (Registries.ITEM, ItemGroups...) стоит сверить с версией 26.3 —
 * здесь использована модель регистрации, актуальная на январь 2026.
 */
public final class ModItems {

    public static final Item PHONE = register(
            "smartphone",
            new PhoneItem(new FabricItemSettings().maxCount(1))
    );

    public static final Item VPN_CARD = register(
            "vpn_card",
            new VpnCardItem(new FabricItemSettings().maxCount(16))
    );

    private ModItems() {}

    private static Item register(String path, Item item) {
        Identifier id = Identifier.of("vpncraft", path);
        return Registry.register(Registries.ITEM, id, item);
    }

    public static void initialize() {
        // Триггерит статическую инициализацию полей выше.
        net.fabricmc.fabric.api.itemgroup.v1.ItemGroupEvents
                .modifyEntriesEvent(ItemGroups.TOOLS)
                .register(entries -> {
                    entries.add(PHONE);
                    entries.add(VPN_CARD);
                });
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/item"
cat > "vpncraft/src/main/java/com/vpncraft/item/PhoneItem.java" << 'FILEEOF'
package com.vpncraft.item;

import net.minecraft.entity.player.PlayerEntity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.item.Items;
import net.minecraft.util.Hand;
import net.minecraft.util.TypedActionResult;
import net.minecraft.world.World;

/**
 * Предмет "смартфон". По ПКМ открывает кастомный GUI (PhoneScreen) —
 * открытие происходит только на клиенте, см. com.vpncraft.client.VPNCraftClient.
 */
public class PhoneItem extends Item {

    public PhoneItem(Settings settings) {
        super(settings);
    }

    @Override
    public TypedActionResult<ItemStack> use(World world, PlayerEntity user, Hand hand) {
        ItemStack stack = user.getStackInHand(hand);

        if (world.isClient) {
            com.vpncraft.client.PhoneClientHandler.openPhoneScreen();
        }

        return TypedActionResult.success(stack, world.isClient());
    }

    /** Рецепт крафта: железный слиток + стекло + редстоун (см. data/recipe/smartphone.json). */
    public static Item.Settings craftingMaterialsHint() {
        // Заглушка-документация: сам рецепт лежит в src/main/resources/data/vpncraft/recipe/smartphone.json
        return new Item.Settings();
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/item"
cat > "vpncraft/src/main/java/com/vpncraft/item/VpnCardItem.java" << 'FILEEOF'
package com.vpncraft.item;

import com.vpncraft.data.VpnTier;
import net.minecraft.component.ComponentType;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.text.Text;

import java.util.List;

/**
 * Предмет "VPN-карта". Хранит в себе тип подписки (VpnTier) через
 * компонент предмета. Используется через UI телефона (PhoneScreen),
 * а не напрямую по ПКМ: игрок открывает телефон -> выбирает заблокированное
 * приложение -> подтверждает списание карты из инвентаря.
 */
public class VpnCardItem extends Item {

    public VpnCardItem(Settings settings) {
        super(settings);
    }

    public static ItemStack create(VpnTier tier) {
        ItemStack stack = new ItemStack(com.vpncraft.item.ModItems.VPN_CARD);
        // В зависимости от версии компонентного API (DataComponentTypes/NBT)
        // замените на актуальный способ хранения enum в ItemStack для 26.3.
        stack.getOrCreateNbt().putString("vpncraft_tier", tier.name());
        return stack;
    }

    public static VpnTier tierOf(ItemStack stack) {
        if (!stack.hasNbt()) return VpnTier.TRIAL;
        String name = stack.getNbt().getString("vpncraft_tier");
        try {
            return VpnTier.valueOf(name);
        } catch (IllegalArgumentException e) {
            return VpnTier.TRIAL;
        }
    }

    @Override
    public void appendTooltip(ItemStack stack, TooltipContext context, List<Text> tooltip, net.minecraft.item.tooltip.TooltipType type) {
        VpnTier tier = tierOf(stack);
        tooltip.add(Text.literal(tier.displayName + " VPN"));
        tooltip.add(Text.literal("Длительность: " + (tier.durationTicks / 20) + " сек. игрового времени"));
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/java/com/vpncraft/network"
cat > "vpncraft/src/main/java/com/vpncraft/network/VpnPackets.java" << 'FILEEOF'
package com.vpncraft.network;

import com.vpncraft.data.AppRegistry;
import com.vpncraft.data.PhoneDataState;
import com.vpncraft.data.PhoneState;
import com.vpncraft.data.VpnSlot;
import com.vpncraft.data.VpnTier;
import com.vpncraft.item.ModItems;
import com.vpncraft.item.VpnCardItem;
import net.fabricmc.fabric.api.networking.v1.PayloadTypeRegistry;
import net.fabricmc.fabric.api.networking.v1.ServerPlayNetworking;
import net.minecraft.item.ItemStack;
import net.minecraft.network.RegistryByteBuf;
import net.minecraft.network.codec.PacketCodec;
import net.minecraft.network.packet.CustomPayload;
import net.minecraft.server.network.ServerPlayerEntity;
import net.minecraft.util.Identifier;

import java.util.List;

/**
 * Сетевые пакеты мода (стиль CustomPayload из современного Fabric Networking API,
 * актуального на январь 2026 — для 26.3 сверьте точные имена классов).
 *
 * C2S RequestStatePayload   — клиент просит текущее состояние телефона
 * S2C SyncStatePayload      — сервер шлёт баланс + список активных слотов
 * C2S ActivateVpnPayload    — клиент просит активировать VPN-карту на приложение
 * S2C VpnResultPayload      — сервер отвечает, получилось ли
 */
public final class VpnPackets {

    private VpnPackets() {}

    // ---------- Payload records ----------

    public record RequestStatePayload() implements CustomPayload {
        public static final Id<RequestStatePayload> ID =
                new Id<>(Identifier.of("vpncraft", "request_state"));
        public static final PacketCodec<RegistryByteBuf, RequestStatePayload> CODEC =
                PacketCodec.unit(new RequestStatePayload());

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record SlotData(String appId, String tier, long expiresAtTick) {}

    public record SyncStatePayload(int simCoins, int phoneLevel, List<SlotData> slots) implements CustomPayload {
        public static final Id<SyncStatePayload> ID =
                new Id<>(Identifier.of("vpncraft", "sync_state"));
        public static final PacketCodec<RegistryByteBuf, SyncStatePayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), SyncStatePayload::simCoins,
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), SyncStatePayload::phoneLevel,
                PacketCodec.of(VpnPackets::writeSlots, VpnPackets::readSlots), SyncStatePayload::slots,
                SyncStatePayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record ActivateVpnPayload(String appId, int cardSlotIndex) implements CustomPayload {
        public static final Id<ActivateVpnPayload> ID =
                new Id<>(Identifier.of("vpncraft", "activate_vpn"));
        public static final PacketCodec<RegistryByteBuf, ActivateVpnPayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeString(v), RegistryByteBuf::readString), ActivateVpnPayload::appId,
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), ActivateVpnPayload::cardSlotIndex,
                ActivateVpnPayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record VpnResultPayload(boolean success, String message) implements CustomPayload {
        public static final Id<VpnResultPayload> ID =
                new Id<>(Identifier.of("vpncraft", "vpn_result"));
        public static final PacketCodec<RegistryByteBuf, VpnResultPayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeBoolean(v), RegistryByteBuf::readBoolean), VpnResultPayload::success,
                PacketCodec.of((v, buf) -> buf.writeString(v), RegistryByteBuf::readString), VpnResultPayload::message,
                VpnResultPayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    // ---------- helpers for the slot list codec ----------

    private static void writeSlots(List<SlotData> slots, RegistryByteBuf buf) {
        buf.writeInt(slots.size());
        for (SlotData s : slots) {
            buf.writeString(s.appId());
            buf.writeString(s.tier());
            buf.writeLong(s.expiresAtTick());
        }
    }

    private static List<SlotData> readSlots(RegistryByteBuf buf) {
        int n = buf.readInt();
        List<SlotData> list = new java.util.ArrayList<>(n);
        for (int i = 0; i < n; i++) {
            list.add(new SlotData(buf.readString(), buf.readString(), buf.readLong()));
        }
        return list;
    }

    // ---------- registration ----------

    public static void registerCommon() {
        PayloadTypeRegistry.playC2S().register(RequestStatePayload.ID, RequestStatePayload.CODEC);
        PayloadTypeRegistry.playS2C().register(SyncStatePayload.ID, SyncStatePayload.CODEC);
        PayloadTypeRegistry.playC2S().register(ActivateVpnPayload.ID, ActivateVpnPayload.CODEC);
        PayloadTypeRegistry.playS2C().register(VpnResultPayload.ID, VpnResultPayload.CODEC);
    }

    public static void registerServerHandlers() {
        ServerPlayNetworking.registerGlobalReceiver(RequestStatePayload.ID, (payload, context) -> {
            ServerPlayerEntity player = context.player();
            context.server().execute(() -> sendStateTo(player));
        });

        ServerPlayNetworking.registerGlobalReceiver(ActivateVpnPayload.ID, (payload, context) -> {
            ServerPlayerEntity player = context.player();
            context.server().execute(() -> handleActivate(player, payload));
        });
    }

    private static void sendStateTo(ServerPlayerEntity player) {
        PhoneDataState dataState = PhoneDataState.get((net.minecraft.server.world.ServerWorld) player.getWorld());
        PhoneState state = dataState.getOrCreate(player.getUuid());
        long tick = player.getWorld().getTime();
        state.purgeExpired(tick);

        List<SlotData> slots = state.activeSlots.stream()
                .map(s -> new SlotData(s.appId, s.tier.name(), s.expiresAtTick))
                .toList();

        ServerPlayNetworking.send(player, new SyncStatePayload(state.simCoins, state.phoneLevel, slots));
    }

    private static void handleActivate(ServerPlayerEntity player, ActivateVpnPayload payload) {
        ItemStack cardStack = player.getInventory().getStack(payload.cardSlotIndex());
        boolean validCard = cardStack.getItem() == ModItems.VPN_CARD && !cardStack.isEmpty();

        if (!validCard || AppRegistry.get(payload.appId()) == null) {
            ServerPlayNetworking.send(player, new VpnResultPayload(false, "Некорректный запрос"));
            return;
        }

        VpnTier tier = VpnCardItem.tierOf(cardStack);
        PhoneDataState dataState = PhoneDataState.get((net.minecraft.server.world.ServerWorld) player.getWorld());
        PhoneState state = dataState.getOrCreate(player.getUuid());
        long tick = player.getWorld().getTime();

        boolean ok = state.tryActivateVpn(payload.appId(), tier, tick);
        if (ok) {
            cardStack.decrement(1);
            dataState.markDirtyFor(player.getUuid());
            ServerPlayNetworking.send(player, new VpnResultPayload(true, "VPN подключён: " + payload.appId()));
        } else {
            ServerPlayNetworking.send(player, new VpnResultPayload(false, "Нет свободного слота или не хватает карты"));
        }

        sendStateTo(player);
    }
}
FILEEOF

mkdir -p "vpncraft/src/main/resources"
cat > "vpncraft/src/main/resources/fabric.mod.json" << 'FILEEOF'
{
  "schemaVersion": 1,
  "id": "vpncraft",
  "version": "${version}",
  "name": "VPNCraft",
  "description": "Телефон с 18 вымышленными приложениями, часть из которых заблокирована и открывается только по одному через VPN-слот.",
  "authors": ["you"],
  "contact": {},
  "license": "MIT",
  "icon": "assets/vpncraft/icon.png",
  "environment": "*",
  "entrypoints": {
    "main": ["com.vpncraft.VPNCraftMod"],
    "client": ["com.vpncraft.client.VPNCraftClient"]
  },
  "mixins": [],
  "depends": {
    "fabricloader": ">=0.16.10",
    "minecraft": "~26.3",
    "java": ">=21",
    "fabric-api": "*"
  }
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/icon.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAABcElEQVR4Xu3UsQ2DQBAAwceiBMcf
UxMRpTlydfQAkmsw0ewUcNKdVrfMuV0jrBe7eX4KAFcAuALAFQCuAHAFgCsAXAHgCgC3PrH/e/88
MTZjjPN7/PUOfQBcAeAKAFcAuALAFQCuAHAFgCsAXAHgCgBXALgCwBUArgBwBYArAFwB4AoAVwC4
AsAVAK4AcAWAKwBcAeAKAFcAuALAFQCuAHAFgCsAXAHgCgBXALgCwBUArgBwBYArAFwB4AoAVwC4
AsAVAK4AcAWAKwBcAeAKAFcAuALAFQCuAHAFgCsAXAHgCgBXALgCwBUArgBwBYArAFwB4AoAVwC4
AsAVAK4AcAWAKwBcAeAKAFcAuALAFQCuAHAFgCsAXAHgCgBXALgCwBUArgBwBYArAFwB4AoAVwC4
AsAVAK4AcAWAKwBcAeAKAFcAuALAFQCuAHAFgCsAXAHgljm3C78BrQ+AKwBcAeAKAFcAuALAFQCu
AHAFgLsBckwGx/yee58AAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/lang"
cat > "vpncraft/src/main/resources/assets/vpncraft/lang/en_us.json" << 'FILEEOF'
{
  "item.vpncraft.smartphone": "Smartphone",
  "item.vpncraft.vpn_card": "VPN Card",
  "itemGroup.vpncraft": "VPNCraft",

  "vpncraft.gui.locked_title": "Access Restricted",
  "vpncraft.gui.connect_vpn": "Connect VPN",
  "vpncraft.gui.no_card": "No VPN Card"
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/lang"
cat > "vpncraft/src/main/resources/assets/vpncraft/lang/ru_ru.json" << 'FILEEOF'
{
  "item.vpncraft.smartphone": "Смартфон",
  "item.vpncraft.vpn_card": "VPN-карта",
  "itemGroup.vpncraft": "VPNCraft",

  "vpncraft.app.mutube": "MuTube",
  "vpncraft.app.telega": "Telega",
  "vpncraft.app.cloudbox": "OblakoBox",
  "vpncraft.app.instagrust": "InstaGrust",
  "vpncraft.app.vatsapp": "VatsApp",
  "vpncraft.app.toptok": "TopTok",
  "vpncraft.app.chirper": "Chirper",
  "vpncraft.app.facebloc": "FaceBlok",
  "vpncraft.app.zvukify": "Zvukify",
  "vpncraft.app.flicknet": "FlickNet",
  "vpncraft.app.threadit": "Threadit",
  "vpncraft.app.rabotin": "RabotIn",
  "vpncraft.app.pinboard": "PinBoard",
  "vpncraft.app.snapghost": "SnapGhost",
  "vpncraft.app.streamit": "StreamIt",
  "vpncraft.app.drivebox": "DriveBox",
  "vpncraft.app.viborok": "ViborOk",
  "vpncraft.app.signull": "SigNull",
  "vpncraft.app.behansbox": "BehansBox",
  "vpncraft.app.sredaread": "SredaRead",
  "vpncraft.app.kursogo": "KursoGo",
  "vpncraft.app.zvonok": "ZvonOk",
  "vpncraft.app.hubgit": "HubGit",

  "vpncraft.gui.locked_title": "Доступ ограничен",
  "vpncraft.gui.connect_vpn": "Подключить VPN",
  "vpncraft.gui.no_card": "Нет VPN-карты"
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/models/item"
cat > "vpncraft/src/main/resources/assets/vpncraft/models/item/smartphone.json" << 'FILEEOF'
{
  "parent": "minecraft:item/generated",
  "textures": {
    "layer0": "vpncraft:item/smartphone"
  }
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/models/item"
cat > "vpncraft/src/main/resources/assets/vpncraft/models/item/vpn_card.json" << 'FILEEOF'
{
  "parent": "minecraft:item/generated",
  "textures": {
    "layer0": "vpncraft:item/vpn_card"
  }
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_behansbox.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABJElEQVR4Xu2X4QnDIBCFY+kCAW+E
QFZIhuiqHaKQrBDICgEnKBavKKdR05az/sn3M8T3nnfxiE1TGZHx18zZol6xh2jc9z2r/7IsVs/z
DAM487ZtWQMopaIhLsSlmLnBbIhU1bWXBsAXuHdOCUIgNoAubW4hIbAKXgVqUD3A9ZddT9OkUuvG
cfzq+FSvwBnATkI8EsMw7Fqb6/enhN/FPM9uLHstWNfV0+QwN1Cd0MOrgJQSF3Rdx2ZOAQA8Idu2
xStgCVMy8YzpJOeAEOLGZOyQUj5CzfMYJlugtb5ztwAAdpJnC5IVAID3UGAipZdtAVeInM7h/wBX
iBS2AjiSyYgsBh3DxmTXgpIhYto0gLuklAgRaDqv5NWsINmrGeUvl9PqvAAKAFDkZ7AcXAAAAABJ
RU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_chirper.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABQUlEQVR4Xu2XPQ6CQBBG0dhYEGNC
ZSUewcojcAErz2FrYcs5rLyAR7CyplIrKxJjKOzUDMngAPsLu2xifKXZne/t7IS4nueYHi9/vj2+
TbqdNgtmVu1HDJ4GQ5P53jV95vWqIiUBGj4LQ6MC58uFKdHHFJvhABwIu0qvtxAAYIHpk1OoBJIL
gJHtcAQlsAulDrjgL+C8AwPZvceRf5etkbE+ZGPeGmEHTIQDojqFAH4qu4BmlTpwy16lfFHrdKB1
qhm1GYAFE//rZUoCqIYDzCGkEk3mgCXNCucKoO1uOUp1Wo3EkZ+u9o9AZa/z74BQQPUUVXT2ST9E
OsWaIBVQmYM2ksIrUAkHVNex+I0hbHMF0hloU1yF/Arwv3qSJCp7WoEZmFmbAZsSrNqFAH2x2JCg
NWkW92lmC+HTjNLV49Q5H2/2hh6tpuvJAAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_cloudbox.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABT0lEQVR4Xu2XMQ6CQBBFV2NlYmGC
hVbKETyCFRew8hy2Fracw8oLWHkEayq00kISCxMrjWZIhgy7s4CyCxT+xAZm/387syGuEDWrpcuf
rvdvk2yH1YzNUh5i8NjpmswXp+gR+8kgKQAa7k5cowDhMWQh2phiMxwEG8Ku0vEmACAoML1zKgqB
igGAyHY4CiGwC6kO1KE/QMdE231vcKM+y921X9S3FIAcjMLnRUB+PgO6cKoiNQkAfiqrEM1KjeB8
f4pRT51KkZ3oBGvpKCCDShmBXFAmXD4TsjeIPQNYaCKcQERcl1gAkO/FC14Gf2IzHyoQWoCq1FyA
xfbimO4C55nZgTwIeJ9Xg9LV5X6KYSF3eKihbC7XZ0HmAoCyDDh9U9/cQ1iV4g7gf/UgCKznYgZm
KiOwCcF5JwD0xmIDgnrSLO3VzJYyr2ZUVV1Oa9cH5S2hdekdBFEAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_drivebox.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABTUlEQVR4Xu2XMQrCQBBFV7EXQRsb
JeAF7L1DegVPIXgEwVMIsfcO9tYBIWhjY0A8gCizMGGyO5tEs5uk8IFNMpn/MrsEV4iaaZny++vp
26ZbvDmxWdpFDJ4Mxjbzxfl+kf1UkZQADfc8z6pAFEWsRBtTXIYD8EI4Vbq8iQAABbbfnEIlECkA
Rq7DEZTAKaQmUAd/gY6NsQf+9kH7LA6rXtG+pQTUYASvFxH5eQ+YwilFahIB/FRWAc1KLcH1eROj
7lBzKPImJuBZuhSQQdGWQC0oE67uCbU3wO4BLLQRTiRibkqsABD48oGXxZ84LveahFGgKporMNvN
+7anwPXMnECeBNzPq0FMdbmfYniQ2zy0odpcrc+SzBUAshpwfFPf3E1YFXIC+F89DEPnuZiBmdoS
uJTgeicC9MTiQoL2pFnGo5krMo9mlKoOp7XzAXCroHLeolJ3AAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_facebloc.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABWUlEQVR4Xu2XsWrDMBCG3ZC9BPwA
wVDwlKFLpzxJMuQl8hR5iQ7tk3TqkqGToWDapZMhZMqYcILfnOWTdCGSnaHfEpD+3P/r5MhRlo3M
g8s/f349x8zW7DeiV28Qxk/zx5j+2ffP0dSzg3QCcPOiKKIGqOtaDDGBS0pzghaErvLtbQMQJIi9
cg4PAUwASpTaHCAEutDpwBiMHmCqXfXbbnHg2vX2a2Z/V6OxUXXALkzYYxqNRDCAVBhgTqNxEQyQ
mjYAjsoh4F6dDvz+nZL72x69LbAF0tMOMKfRENICxWdAE8I2lULwMVd3zdsQx2JZlr0t+Hh/aVz7
slx95pjT6oiqqswnvZrFDmiKEjD1mXPdVedAqKg2ZEjn7cAQ/Ae43w7wn5iPW3XeDoSKY16rk2j/
lvsOo5jwQ4jq9joAQQqk2m0AfmNJEYLX5F7Oq1kqvFczzlCX09G5ABjWp0r/ARXUAAAAAElFTkSu
QmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_flicknet.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABHklEQVR4XtWXPQ7CMAxGA+IEiIUJ
qVM5BZfiGFynK+foQgcWNlhYEchBrpzWqRLHpuKbK7+Xz/w0zs2cRYx/cu6t6XZ0PGskgOB1XWvy
3b1t/byhSCBA4dW2UhXobh0rsUSKJRwCB8JW6Xp7AQg8oH1yGiqB8QJgZA3HoAS2EDQwR/5P4HBu
HppNiRoACS0RkQBGQ6JIAFLaRi+AP5XS5LRBWUEDz0sn5Se3MWSMVlAqgWvhTsLNZj8DWhJ0LbGZ
q1jnExKvlD01u/0m5Tm2gdKkwiHRBiTJAQf/hhqRwFUakIJVGiiFixvQAIsb0IRDTL6GOfEC+K7e
Xr/v7pZBBjJHDVhKcLN7AXpjsZCgMykrejWzyuTVjOZXl9PZ8wHIlXA8+LHnpgAAAABJRU5ErkJg
gg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_hubgit.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABTUlEQVR4XtWXMQ6DMAxFoeoFKnVh
gZVzcHDOwcIAc6WeoKJKVEc/wSF2lRT1j2D8X35SV6mqk1Uf+G+Z2Vgv7qE17vs+q/80TdTP87wG
Ls68aZqsAEYfCOPhIC7gUtTcLAhSdduLALagxMpJAYQVAWylzRkIm4KXwBn6L4BxHJ+5UxInQOZS
CGmdCACbDcNwS6WggRUBkCTmRliXSsIBwKj0RA2k5hJY9PISmOeZNf9WBI0phB67LaAC7b6nZPqF
5tFBZAqJXht9KPj+tSzLI3xP/0p2LLZt695jcdd199QKY+L6rOtK5XX0V4CmHLlWsUVEAYxiH0lF
4Ed9DgEQQpuCtD4JgJI21ZwfEYD2PFC9ZAtFALgVkqaa8yMG0DTVSAVQQgRgBxIMiGLCIWRMdgmU
hOB6I4C7LJSACHo6r+jVrKA8Tw6A9JPL6el6A/dtl6rHhEeAAAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_instagrust.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABh0lEQVR4Xu2XMU7EMBBFbURJg2Rp
O8TS0VL6DFwAcQc6TkFHwxG4AGdISUsa2BUF0opIUNAhZDSGsSbJ2E6yY9LwJEtR1p7/PeOM1krN
jI7p351cOElvp/fXrFbvJQrvHS4k9dXHeuPjdY20DFDx5dFS1MDqacWa2EGVkuIAbAizSssbDAAw
QXrnFGoC8QbAUWlxBE1gFloZmIN/A7u5tB9cnb3l5uR4vrzdj81JlkBCHEjFiRoYKG6VCiNJLF4o
gW+Vw7sfCCtr7QOqVlV1/Ptc5UqCbRloZeDz5T23NkDFu2ZSdDV6JRhgwqI47BoHMeGzw8HFZs/A
ABNT+OIWpT5DdoHWujbG+FjwjEHpO+ccu3asARbn3KvWWhtjHAw6qWkaDb+PSc/kVgxiXfExwkiq
BFFwl5AJnDR251sZ2FaUEi3B4/nNz0kTIhYveQakTKTiZM+AlIkYk78CKbwB/K9e16GvFAM1ULOX
gZImuNjBAL2xlDBBY1Kt6NWsFMmrGeWvLqez8w2naaReS9h90wAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_kursogo.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABNElEQVR4Xu2XvQ3CMBSEHUSPkFgg
rpKGRZAQ2YABGIcBsgEVE9BAS5UqVNSIigoZmdiO/56loGfc5CuRuTu/MxYmJDEZ6F/UDDVbs/V6
uR8K44LOcP3bZ6dnBTEDaOY0p6gB2ltLfCEmyiWiOYdvSE1Vq7cPQMh3AfbOdYwQgi5AUbPY5hIV
QkzBmEAKkgeY/rLr4375gL632l3nQzSTT2AMoM4Av6Vo7rYX6tuHb719LtSNSIhZQXt/GZpDzSF0
HdvDOQNyAZa5hOvZ5s4EJL6FCLx9GuA9kGXZGsHUoNicT7bm+DMEK2CMHbArKKuLIzlWAE6grC4L
zAogvWAFWCFCOuAhlGCFgOgmIP6rN00DLsRCeQhPp4KYIXzafQDtxRIjhKGpeYFPs2gEn2Y6f3qc
JucDb3puCoIuXPAAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_mutube.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABF0lEQVR4XtWXPQ7CMAxGA2Jl4wQd
UHshDsnek7B0yhUYmBgQyBGOnNapEsem4psrv5fP/DTObZxdjn917q3pdnE8ayGA4GPfa/LdY5rC
vLlIIkDhXdepCnjvWYk9UizhEDgQtkrXGwUg8ID2yWmoBCYIgJE1HIMS2ELSwBb5P4HzON41mxI1
ABJaIiIBjIZEkwCktY0ogD+V0tS0QVlJA0/vpfziNuaMxQpaJXAt3Em42exnQEuCriU385DrfEXi
VbKn2zCcSp5jG2hNKRySbUCSGnDyb6gRCVylASlYpYFWuLgBDbC4AU04xORrWJMggO/q0/fd3TLI
QOaiAUsJbnYUoDcWCwk6k7KyVzOrrF7NaH51Od08H3A8b/QOkmT9AAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_pinboard.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABK0lEQVR4Xu2XPwrCMBTGo7hLoSco
CHZxdeoJvIKDR3PwCp7AqauLASHgXhAnRyWFV17TJM2rSf+A35im7/vlfU1oGBtYM5P/kcUfn2wH
Vmi9GoNgvFyvfPqzF7+X9VSQGgA2T5LEK4AQQgsxB5eQ5lJyQdBVHG8FICUn+F45FoYAlQCSKLQ5
CCCgC4uuQW/Op6f67nW3j6j1ahG4SmcuZRq3iQzQZtL2XBUJwLW46zwpEkAIjQcAjso+hL1qHXiL
R3B/1aMRgQ3CdZ+b5ulqa7+BXyAo5lLGk9AGkadZtL1dCjWvPM1iaobj2QVDabodUPPukv//KJ5+
ByD3rvlXHYB/dc558N0IHuDZ2IZUCMrqdbUrAHxjoUK4CNfEXsarWShZr2ZYfV1OB9cXdPt0tcJv
r/sAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_rabotin.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABNElEQVR4Xu2XLw7CMBTGO8IFIFjM
1HYK3AwJR2EGxQFQuwuGGRzhElU1KAwYLCkZa7v+e0tGXqnZTy5v3/f1va5ZCYlMAvoXFUfNdt55
vdyHwjhbzlH96e3R6llBzACaeZqmqAEYY94QE+US0LyhWZDqqjbeLgAh3wLslesYIQRtgKLioc0l
KoTogtGBGEQPMP1l1fV+9YTeWx8usyGa0TswBlB7oDkqfWdA37x9+OrtfaGOZULMEbD7y9Acag6h
69gezh6QBVjmkkbPNnc6IPEVIvD2aYDnQJIkGwRTg2x7utqa42cIjoBzfsQeQV7WjuQ4ArADeVkv
MEcA6fWOACtEnw64CSVYISDaDoh/dUopWIiF8hCezghChvBpdwG0G0uIEIam5gVezYLRezXT+dPl
NDofQC1uSfXU8woAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_signull.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABQ0lEQVR4Xu2XsQrCMBCGowiC4CAI
ToJ0KN19B19A8DXcfQAfRvAFfA2X0qEITk4OguAgygUuXNNLbWLSIviNbXL/n7tL0wjRMh2T/mCx
e/n0dj+sWK3SQxSOp0Of+iI732Q83UjBABWPosirgTzPWRNdVAkpDsCCMKu0vMoAAAN8r5xCTSDS
ADgKLY6gCcxC75tC7zfxFecvt9nIJZaTASqM4DNbI4UeqAMnTvn0XscpA1zabYULTViXqprT1NuY
sS6Bb5QB/FQ2AdWSn2Lck0mSiNmkH9TD6fIQaZpKDTgXSk0IAzgTNnXlmhSA2DpsD+gDXcQBOo8T
B4zbUJvwdK2LSdhpG4aALUGT/A38M/AbGZivj2OXnVFnnvotp+dBSOg5ADqlEuCAEHCxlQF6Ywlh
gsakWsarWSgqr2aUpi6nrfMGzDiF+2ojCiUAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_snapghost.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABfUlEQVR4Xu2XsU7DMBCGbcTEgpDM
C2SiCw/gkbUvwaPxEqwdI3VlIVNWhkZCLLAUGZ3LWZfkzk5Smyx8kqWote//feecYqVWRkv6uyfl
cnp7eOS1RgZQ+Or6Lqe++vxofLyhkZ4BKl5VVVYDbduyJi5QpaQ4ABvCrNLyBgMATMi9cwo1gXgD
4Ki0OIImMAu9DKzBv4HLVNpv75/fU3NSHF62N9KcaAlyiAOxOKKBieJWqTCiSPFCCU6tcnL3A2Fl
rX1F1bquN7/Pdaok2JaBXgaOX21qbYCKD83EGGqMSjDBhEVx2DUOYsJnh4OLzZ6BCSaW8M0tir2G
7AKtdWOM8bHgGYPS35xz7Nq5BliccwettTbGOBh0Utd1Gv6fk57FrRjEhuJzhJFYCURwl5AJnDR3
52cZOFeUIpbgbb85nbRMSPGiZyCXiVic5BnIZUJi8VuQC28Av9WbJvSVYqAGao4yUNIEFzsYoDeW
EiZoTKolXs1KEb2aUf7qcro6P+dZm0v8WX/dAAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_sredaread.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABK0lEQVR4Xu2XYQqDMAyF3dgFBD1C
wTN4fzyD4BEUegRHuyWkXUxbbVcY+36J1LzX1xBp01TmJujvmb2xWtxLKzwMQ1b9eZ6hnqPpG0Dx
tm2zGtBasybuRKWYuMFsiKSKx0sN2AW5d07xTFjAwF5aHCAmbApOAjX4G6iewCN07tM06dCaEOM4
Hg4VMYEc4gapDhogo7I4VMtJYFkWR1yKLgVax9eAf4EdCl3X2bpKqZT60YD4tm34Y2Kb0CwEE2f6
gEvO3zk6eD84CQDruqLVVPq+f8XJQBOoPgdEA9IuJFK+Cw6ilGJnCBqI6YMrJsUjiBE3xK7j+I0m
vHIEwR64UjwGOAI7kMiAKAYdQkbkowdKmuBqUwN4SSlhwquJWodXs4KIVzPKVy6n1XkCxWBi6X61
xiMAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_streamit.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAB6klEQVR4XsVXoU5DQRAsBIkhQSGa
0Jr+SQ1fgK6pxSGqKnDYmmq+ANM/qWlJHgmmTTA4QiD70rnM29u9O8iRjnl5172dudm917te78g4
8fhv+8/fNbU9NTcmVzQI4qvheU3+3tvmo82nhXQEMPlgcF1VwHb7Yoo4Bct/kgtkQXCVyxsECCSg
9soZLAJoSyCKfkM+XfYfvfosJs1drnYoh/TDWS6YAeIUSUkMo1iAJC5ZHWJK44sEWMmmy/67dm8x
aS4wJkJKRHSa0IJOIsQWuUD/BhFm4gOSDljktMKwWgDC5Ak3ck5kHdDJBWw1g8c9lzSCAHwqidBs
Ok1i2B45o0vBXB0H9q+fkULUVq9cr5DfIdJyQXNEJfBEqO9BtANYqAcrt9kDJSL+gJ01J7ULdiTk
SybrdwuJOSZMB3KYjzeXVow3nkKRACSerYZ7JNNk/I64EkGugPl48zBbDe+1ei1CSCxyhuSRfJYT
RQ4IciSClEMewnlAAkajURSn1TOJByU2Wv16vW6nynkg64AuhbacYZTDtR4o+juGCK5jrsFSdWcU
CTj0QGhKr6EOfdA2biqGEY7lOKlafWDshGh3ADlirr/MiQR4zVgDIEcDyjM0Id9YOLAWLPKOA0Dt
O6FG8mrGqC3Eu5weHT8Vg0C5M63TVwAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_telega.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABOUlEQVR4Xs2XTwqCQBSHLVq2CVy0
CjI6hjfoCG2CbtA5vEHQpiN0gy4hhEatWkht2kUUT3ry1Pmj4zztB27Eed83b4bBcZyO05Px3fXh
Y9Mt2S6ErNJLBM/HQ5t853R7pvWKIjkBCve8qVWBOD4LJfpI4YRDYELYVbq8mQAEPrA9cxoqgUkF
wIgbjkEJ7EKuA11kUBW6X00eVb/FLHfXkW6MVsAEjMGxKpHOl0Ap0GT2NKo6/9MBPCrbCGXlOnC5
v9j5RUZpCTglRLWFe4BDQlZTuglhgB9EcJC8mz6/OsJIBdqK9iT0g8gFmeNmltSVwrGqaAVUqQLQ
xXgJbMAhRgK24EYCNuG1BWzDawlwwDMB/FcPw1C3aRsHGcgsbUJOCVHtTIDeWDgkaE3Kkl7NuKK8
mtG0dTntPF+MzIwI4z6pngAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_threadit.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABPElEQVR4Xu2XPQ6CQBBGV0NlZyIx
FjZUeg0LGw9jzwHsPQyNhdeQisbCGEnsrEw0gxkcYH9hl02Mr17me8xOFpYxzwxE+cc1e9l0Wx34
WQ0BDB7NFzbz2eOcFvXqIhUBGh5FkVWBLMu4EkNMcRkOwAthV+n2lgIALLD95hQqgRQCYOQ6HEEJ
7EKlAz74C3jvQKDa9zBO7qo1Km67zVi0RtoBG+GArE4pgEdlH9CsSgee16ySL2udCbROPaMxA7Ag
mH6/A7YkgHo4wB1CKtFmDnjSvHChANrO9qfcpNVIGCf5Zbuc6Dzr/RyQCui+RR2T55QHkUmxNigF
dOagi6R0C3TCAd11PH5jCLtsgXIGuhTXodgC/FdP08+/u0swAzMbM+BSgle7FKA3FhcStCbNEl7N
XCG9mlH6upx65w02IXsutqiitwAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_toptok.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABNElEQVR4XsWXMQ6DMAxFadULVOrC
AivXgIPDNVgywFypJ6ioEjWRE2Lixk55Y0X8vk0IpapO5nLg34SzRV2xH4246zpR/zzPtp7nvAUW
J6/rWjSA5htCO1yIK7AUleuGwFTd7YUBzAUlOrcEIQw2wFZaHglhpuBNIJdxHF+5a9kBOHKxCXBg
TYDbPWsCEnJWACnsiWQeib7vSXWp3Q/DcI8VnKbJHcveHlBKkQJQwOShY7cJUyEo3VPl6B7AQlDk
GFjN8G3oQBa8U+Nv2/aRugZCPgeWZXmmCv8q16ATCIkVh6Fy5KxzgDIRCuRbcERu96wJWDhydgCu
PDuA1P3PDqCR6F4D/6ObF1LTNJTNm826rnatce+eAnCBOLHaMICbRokQQU3nQj/NCuI5YwEsf/k4
PZ0Pd8llNf9blT8AAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_vatsapp.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABN0lEQVR4Xs2XPQ6CQBBG0XgATWy1
wENY28hFrGzoPYC9jZUX0YbaG9BIIZWJiVZ2RjPEIQPsDyw7rF9CQ9h5b2c3G9bzHKcn40/3y49N
t+v6JGRVXiJ4NpzY5HuXZ5rVK4sUBCjc932rAkmSCCX6SOGEQ2BC2FW6vLkABD6wPXMaKoHJBMCI
G45BCexCoQMuMqgLPcw3j7rfYlbn7Ug3RitgAsbgWJWI8yVQCrSZPY2qzv90AI/KLkJZhQ6krxs7
v8yoLAGnhKi2cA9wSMhqSjchDAiiEA6Sd9vnV0cYqUBX0Z6EQRSOQea42N2bSuFYVbQCqtQB6GK8
BDbgECMBW3AjAZvwxgK24Y0EOOC5AP6rx3Gs27StgwxkVjYhp4Sodi5AbywcErQmZUmvZlxRXs1o
urqcOs8Xo+eKrhJBt6AAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_viborok.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABN0lEQVR4Xs2XPQ6CQBBG0XgATWy1
wENY28hFrGzoPYC9jZUX0YbaG9BIIZWJiVZ2RjPEIQPsDyw7rF9CQ9h5b2c3G9bzHKcn4y+n+49N
t9N1LWRVXiJ4Mhva5Hvp5ZnVK4sUBCjc932rAkmSCCX6SOGEQ2BC2FW6vLkABD6wPXMaKoHJBMCI
G45BCexCoQMuMqgL3Rzmj7rfYrar80g3RitgAsbgWJWI8yVQCrSZPY2qzv90AI/KLkJZhQ7c0hc7
v8yoLAGnhKi2cA9wSMhqSjchDAiDCA6Sd9vnV0cYqUBX0Z6EYRCNQWZ3XNybSuFYVbQCqtQB6GK8
BDbgECMBW3AjAZvwxgK24Y0EOOC5AP6rx3Gs27StgwxkVjYhp4Sodi5AbywcErQmZUmvZlxRXs1o
urqcOs8Xos2KrjZMx/wAAAAASUVORK5CYII=
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_zvonok.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABbElEQVR4XsWXUWrCQBCGo/SxL0J8
LTQi5BLewIceQOg1eoReo9AD+OANvERAjOhrAyL0rZSWCUyYbHZ3ZjYb8z2JrPv9OzMsbpKMzMTl
T992fzGzVe9rq6vzJYqX88eY/uTw9V3vZwZpBaDyLHuOGqAsT9YQU7QMKQfgQFhV2t4mAAALYp+c
QkMgdQsgkUb++fJ0dfVns73MuN5hO2AeHrjFFJ8YwTWSIECrBT4kckQqFwfQyLWwFdDKNadnK6CV
h8BWQIP29K0K4FVpTrMUjZy6WhU4336kvmBMR6cFISGkp7ftbZ2BkBAcrj19N+EvtymZlwo+rz6O
qfQ3iOoq5ti/LuogmjBRA1CkYZz3QEg5XdAwJs4A98IbIFYVfPuwFegbgvs9G0Az0SacHBAFCAkh
kQPN33L8p5rnOTt/vqnmxEVR1Pvj+6BzD8ACLgQncYFyStMC+mKxLewL3ZO6nE+zofA+zSj3epyO
zj/izJzY7G8ytAAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/app_zvukify.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABTklEQVR4XsWXIQ7CMBSGB0GhICFB
YabGCdCYGW6CwXMAPGY3wWDQnICqGRQJCSgcGSlbu9etb30rLfvk0vX7+69b1iDomB7qT+LMabb1
UeuqXyzE0Wjm1M+e13y+ShA1AJCHYeg0QJqm2hB9afEo5/AFyVbB4y0DBMF3gOuVQ5QQBXmAJM58
ywUyRNGC0kAXDHxKD4vtQ8y/Ou/GOpezAFDWBqsAmKy6SkooqwAQrFoqnW9CGUB+Kv8AdCkNpK+b
d33VUXsEPkPo5tZuQj4wHE6t2sB2PrYw9C0wNPEW6eC4y3J/b5va2VtgI+eQvwO2AhOkBn6Vz0+b
CRbEGIAqxyRNco4xQBuqMpO81R7QoRNQpBBjA7bVUjEG4NhUS6X8LRd/xVFEvdcKxlh+X3E+qDUg
B3hAN3cZAJxYfIRQ5gQu9GjmjcajGeRPh9PO+QBNWoApwz05NgAAAABJRU5ErkJggg==
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/smartphone.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABoUlEQVR4Xu2Xv0rEQBDGE/FsE0IQ
BB9BPNDCRjgUO+urrH0IEavDp7C2utpOkAObKxROfAdBwpm0pohMwoRJMjs75A8I+oODvdnd+b6d
m2w4x/nruKYCZFl2AHOTyclLlyItFk+HsN913VcuzwYX7EucHgBz1mlUgBP3/aBVEeJ4Xe4zVaJi
gBM/vpm3EkeeZ1PRRPkTcCXqKg5wOagW2wMct2fhO3zonDYmoTJAhXGsjdlQGRgSlYHrx2gPTeBY
G7OxaVtQF6ZQE9K6zj0AaBuOW6cyYLoqURyT9NGEVKvSA5KJvqhrNJqQM6FtOG4dhcvNvg09L8jG
4/1ebkIAruPV6s1JknVDz/gUwIbdr7Q8wP10ZwlfLuYfRxjUxiCXCdU9gEIAjrUxGyoDQ6IyQMuO
Y23MhrEJYeP5XeXl15qHy+Im55pQVYEh+d0GllennQ9vyyH2QBhuiwaSJM7nPc8X10XRZ7sewI0c
KF40V2GEQ8oBsD1Au9WWQILu5Z4AwPjPqChtkD+OJkajrXwqTb8tP1XzHYCIBjQmbJhO/g/yA68g
6zQBZ8TCAAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/assets/vpncraft/textures/item"
base64 -d > "vpncraft/src/main/resources/assets/vpncraft/textures/item/vpn_card.png" << 'B64EOF'
iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABm0lEQVR4XsWXrU4DQRDHD4IskiZN
E8KHwfAGNdU4XgCJRWAwFSgEAovkBXDomj5EDR8haZoU2QZHIHPJXOZuZ+dj2fZ+SZPe3d7+fzPX
vXSLomW2YvmdwfFvTrfV5JXNCk5i8GF/P2d+8T77LOdritQEaHjnqJtVYPW2YCW2MWWd4QAUhF2l
j7cSAGBA7sopVAIpBcAoNfz66tL1qFACu7DjuptAg/H7/cOjezq3gFRxiohJQArloOO1rogC3mBJ
JiZSWwVtkF3gvDt01VE9AnhVnv7j7YfBz4uxKoCvZaDWgY+vmXozh6fqZkbwI4QBB3t9k0gzWKue
K5BdBZoEV3FKOBBdhiCx/PlmO/E0fykuemfVNThORVwFN6O71HlrSPOIAkDsZqxaq14rQhWwSMTQ
woNlKGGZjGIdb+oAYp2UjhveDspPDJeAFxock3ALaF3A61wgd84tIP0oNTmOUgD/qy+nc3OXm2HN
4/FoEswF5zADM4MOpEjEKqcSNJzCbkyA3ZOeuRsWaGF0dxTdmq0LcWtG2dTmtHX+AAuWq0c+f01/
AAAAAElFTkSuQmCC
B64EOF

mkdir -p "vpncraft/src/main/resources/data/vpncraft/recipe"
cat > "vpncraft/src/main/resources/data/vpncraft/recipe/smartphone.json" << 'FILEEOF'
{
  "type": "minecraft:crafting_shaped",
  "pattern": [
    "IGI",
    "GRG",
    "III"
  ],
  "key": {
    "I": { "item": "minecraft:iron_ingot" },
    "G": { "item": "minecraft:glass_pane" },
    "R": { "item": "minecraft:redstone" }
  },
  "result": {
    "id": "vpncraft:smartphone",
    "count": 1
  }
}
FILEEOF

mkdir -p "vpncraft/src/main/resources/data/vpncraft/recipe"
cat > "vpncraft/src/main/resources/data/vpncraft/recipe/vpn_card_standard.json" << 'FILEEOF'
{
  "type": "minecraft:crafting_shapeless",
  "ingredients": [
    { "item": "minecraft:paper" },
    { "item": "minecraft:redstone" },
    { "item": "minecraft:emerald" }
  ],
  "result": {
    "id": "vpncraft:vpn_card",
    "count": 1
  }
}
FILEEOF

echo "==> Готово: создано 80 файлов в $(pwd)/vpncraft"
