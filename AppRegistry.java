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
