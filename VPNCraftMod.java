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
