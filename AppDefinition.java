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
