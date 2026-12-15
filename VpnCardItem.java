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
