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
