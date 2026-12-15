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
