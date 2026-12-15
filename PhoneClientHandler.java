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
