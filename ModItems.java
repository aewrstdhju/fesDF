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
