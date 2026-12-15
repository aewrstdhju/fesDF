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
